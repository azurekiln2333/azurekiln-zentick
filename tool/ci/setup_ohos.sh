#!/usr/bin/env bash
# Install the pinned third-party redistribution on a GitHub-hosted Linux runner.
set -euo pipefail

if [[ "${GITHUB_ACTIONS:-}" != true || "${CI:-}" != true || "${RUNNER_ENVIRONMENT:-}" != github-hosted ]]; then
  echo '::error::OHOS toolchain setup is restricted to GitHub-hosted Actions.'
  exit 1
fi
if [[ "${RUNNER_OS:-}" != Linux || "${RUNNER_ARCH:-}" != X64 ]]; then
  echo '::error::The pinned OHOS toolchain requires Linux X64.'
  exit 1
fi
: "${RUNNER_TEMP:?}" "${GITHUB_ENV:?}" "${GITHUB_PATH:?}"
: "${FLUTTER_OHOS_VERSION:?}" "${FLUTTER_OHOS_COMMIT:?}" "${OHOS_TOOLS_VERSION:?}" "${OHOS_NODE_VERSION:?}"

task_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
manifest="$task_root/tool/ci/ohos-tools.json"
release="$(jq -er '.release' "$manifest")"
[[ "$release" == "$OHOS_TOOLS_VERSION" ]] || { echo '::error::OHOS tools version differs from the integrity manifest.'; exit 1; }
[[ "$(node --version)" == "v$OHOS_NODE_VERSION" ]] || { echo '::error::Select the pinned Node version before OHOS setup.'; exit 1; }
NODE_HOME="$(dirname "$(dirname "$(readlink -f "$(command -v node)")")")"
[[ -x "$NODE_HOME/bin/node" ]] || { echo '::error::Selected Node has no NODE_HOME/bin/node.'; exit 1; }
java -version

sudo apt-get update
sudo apt-get install --yes libgl1-mesa-dev

tools_root="$RUNNER_TEMP/zentick-ohos-tools"
downloads="$RUNNER_TEMP/zentick-ohos-downloads"
mkdir -p "$tools_root" "$downloads"
repository="$(jq -er '.repository' "$manifest")"
archive_name="$(jq -er '.archive' "$manifest")"
parts=()
while IFS=$'\t' read -r asset_name expected_size expected_hash; do
  asset_path="$downloads/$asset_name"
  curl --fail --location --retry 3 --retry-all-errors --connect-timeout 30 --max-time 1800 \
    "https://github.com/$repository/releases/download/$release/$asset_name" --output "$asset_path"
  [[ "$(stat -c '%s' "$asset_path")" == "$expected_size" ]] || { echo "::error::Unexpected size for $asset_name"; exit 1; }
  printf '%s  %s\n' "$expected_hash" "$asset_path" | sha256sum --check --status
  parts+=("$asset_path")
done < <(jq -r '.assets[] | [.name, (.size | tostring), .sha256] | @tsv' "$manifest")
[[ "${#parts[@]}" -eq 2 ]] || { echo '::error::Expected two pinned OHOS archive parts.'; exit 1; }
archive_path="$downloads/$archive_name"
cat "${parts[@]}" > "$archive_path"
printf '%s  %s\n' "$(jq -er '.archive_sha256' "$manifest")" "$archive_path" | sha256sum --check --status
# Only runner-local downloaded parts are removed, after their combined hash passed.
rm -- "${parts[@]}"
tar -xzf "$archive_path" -C "$tools_root"
rm -- "$archive_path"

OHOS_TOOLS_HOME="$tools_root/command-line-tools"
HOS_SDK_HOME="$OHOS_TOOLS_HOME/sdk"
OHOS_NDK_HOME="$HOS_SDK_HOME/default/openharmony"
python3 - "$HOS_SDK_HOME/default/sdk-pkg.json" "$task_root/ohos/build-profile.json5" <<'PY'
import json
import re
import sys
from pathlib import Path

data = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8-sig"))["data"]
if str(data.get("apiVersion")) != "26":
    raise SystemExit("The pinned command-line tools must provide API 26.")
profile = Path(sys.argv[2]).read_text(encoding="utf-8-sig")
target = re.search(r'"targetSdkVersion"\s*:\s*"([^"]+)"', profile)
if not target:
    raise SystemExit("The project does not declare targetSdkVersion.")
version = target.group(1)
bracketed = re.search(r"\((\d+)\)", version)
project_api = int(bracketed.group(1) if bracketed else version.split(".")[0])
if project_api > 26:
    raise SystemExit("The project target exceeds the pinned SDK API 26.")
print(f"OHOS tools API 26; project target {version}")
PY
for tool in ohpm hvigorw; do
  [[ -x "$OHOS_TOOLS_HOME/bin/$tool" ]] || { echo "::error::Missing executable $tool"; exit 1; }
done
packer_relative="$(jq -er '.tools["app_packing_tool.jar"]' "$manifest")"
[[ -s "$tools_root/$packer_relative" ]] || { echo '::error::The pinned APP packing tool is missing.'; exit 1; }

OHOS_FLUTTER_ROOT="$RUNNER_TEMP/zentick-flutter-ohos"
if [[ -e "$OHOS_FLUTTER_ROOT" ]]; then
  echo '::error::OHOS Flutter target already exists; use a fresh hosted job.'
  exit 1
fi
for attempt in 1 2 3; do
  attempt_root="$RUNNER_TEMP/zentick-flutter-ohos-attempt-$attempt"
  if git clone --depth 1 --branch "$FLUTTER_OHOS_VERSION" \
    https://gitcode.com/openharmony-tpc/flutter_flutter.git "$attempt_root"; then
    mv -- "$attempt_root" "$OHOS_FLUTTER_ROOT"
    break
  fi
  sleep "$((attempt * 10))"
done
[[ -x "$OHOS_FLUTTER_ROOT/bin/flutter" ]] || { echo '::error::The pinned OHOS Flutter clone failed.'; exit 1; }
[[ "$(git -C "$OHOS_FLUTTER_ROOT" rev-parse HEAD)" == "$FLUTTER_OHOS_COMMIT" ]] || { echo '::error::OHOS Flutter tag resolved to an unexpected commit.'; exit 1; }
[[ -f "$OHOS_FLUTTER_ROOT/packages/flutter_tools/hvigor/package.json" ]] || { echo '::error::OHOS Flutter lacks the Hvigor plugin.'; exit 1; }

{
  echo "OHOS_TOOLS_HOME=$OHOS_TOOLS_HOME"
  echo "HOS_SDK_HOME=$HOS_SDK_HOME"
  echo "DEVECO_SDK_HOME=$HOS_SDK_HOME"
  echo "OHOS_NDK_HOME=$OHOS_NDK_HOME"
  echo "OHOS_FLUTTER_ROOT=$OHOS_FLUTTER_ROOT"
  echo "FLUTTER_ROOT=$OHOS_FLUTTER_ROOT"
  echo "NODE_HOME=$NODE_HOME"
  echo "PUB_CACHE=$RUNNER_TEMP/zentick-ohos-pub-cache"
  echo "OHOS_APP_PACKER=$tools_root/$packer_relative"
} >> "$GITHUB_ENV"
printf '%s\n' "$OHOS_TOOLS_HOME/bin" "$NODE_HOME/bin" "$OHOS_FLUTTER_ROOT/bin" >> "$GITHUB_PATH"
echo "Verified OHOS tools $release and Flutter $FLUTTER_OHOS_VERSION ($FLUTTER_OHOS_COMMIT)."
echo 'Tools source: ErBWs/ohos-sdk, a third-party redistribution; archive integrity is pinned in source.'
