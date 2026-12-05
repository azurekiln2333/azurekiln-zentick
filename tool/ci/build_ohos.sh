#!/usr/bin/env bash
# Produce genuine unsigned HAP and APP inputs for the private signing service.
set -euo pipefail

if [[ "${GITHUB_ACTIONS:-}" != true || "${CI:-}" != true || "${RUNNER_ENVIRONMENT:-}" != github-hosted ]]; then
  echo '::error::OHOS compilation is restricted to GitHub-hosted Actions.'
  exit 1
fi
if [[ "${RUNNER_OS:-}" != Linux || "${RUNNER_ARCH:-}" != X64 ]]; then
  echo '::error::The pinned OHOS toolchain requires Linux X64.'
  exit 1
fi
: "${RUNNER_TEMP:?}" "${APP_VERSION:?}" "${OHOS_FLUTTER_ROOT:?}" "${FLUTTER_OHOS_COMMIT:?}"
: "${NODE_HOME:?}" "${OHOS_TOOLS_HOME:?}" "${OHOS_APP_PACKER:?}" "${HOS_SDK_HOME:?}"
task_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$task_root"
export PATH="$OHOS_FLUTTER_ROOT/bin:$NODE_HOME/bin:$OHOS_TOOLS_HOME/bin:$PATH"
[[ "$(git -C "$OHOS_FLUTTER_ROOT" rev-parse HEAD)" == "$FLUTTER_OHOS_COMMIT" ]] || { echo '::error::Unexpected OHOS Flutter revision.'; exit 1; }

python3 - <<'PY'
import os
import re
from pathlib import Path

profile = Path("ohos/build-profile.json5").read_text(encoding="utf-8-sig")
if re.search(r'"(?:signingConfigs?|keyPassword|storePassword|certpath|storeFile|profile)"\s*:', profile):
    raise SystemExit("The public OHOS profile must not contain local signing bindings or credentials.")
pubspec = Path("pubspec.yaml").read_text(encoding="utf-8")
version = re.search(r"(?m)^version:\s*([^+\s]+)", pubspec)
if not version or version.group(1) != os.environ["APP_VERSION"]:
    raise SystemExit("APP_VERSION must match the existing pubspec version.")
PY

flutter config --no-analytics
flutter config --enable-ohos
flutter --version
# Flutter's OHOS setup regenerates local.properties, native registrants and the
# runner-local flutter-hvigor-plugin file dependency; none are copied from a PC.
flutter pub get
flutter build hap --release --target-platform ohos-arm64 --no-codesign

output="$task_root/artifacts/ohos"
mkdir -p "$output"
hap="$output/ZenTick-$APP_VERSION-ohos-arm64.hap"
app="$output/ZenTick-$APP_VERSION-ohos-arm64.app"
# The APP packer requires the literal basename pack.info.
pack_info="$RUNNER_TEMP/zentick-ohos-packing/pack.info"
mkdir -p "$(dirname "$pack_info")"
python3 - "$hap" "$pack_info" <<'PY'
import hashlib
import json
import shutil
import sys
import zipfile
from pathlib import Path

def digest(path):
    value = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            value.update(block)
    return value.digest()

roots = [Path("build/ohos"), Path("ohos/entry/build")]
signed = sorted({p.resolve() for root in roots if root.exists() for p in root.rglob("*-signed.hap")})
if signed:
    raise SystemExit("Unexpected signed HAP on the unsigned build runner.")
candidates = sorted({p.resolve() for root in roots if root.exists() for p in root.rglob("*-unsigned.hap") if p.stat().st_size})
if not candidates:
    raise SystemExit("Flutter did not produce an unsigned HAP.")
if len({digest(p) for p in candidates}) != 1:
    raise SystemExit("Several different unsigned HAPs were produced; refusing an ambiguous selection.")
source = candidates[0]
with zipfile.ZipFile(source) as archive:
    if archive.testzip():
        raise SystemExit("A HAP entry failed its CRC check.")
    names = set(archive.namelist())
    required = ["module.json", "pack.info", "libs/arm64-v8a/libflutter.so", "libs/arm64-v8a/libapp.so"]
    if any(name not in names or not archive.getinfo(name).file_size for name in required):
        raise SystemExit("HAP lacks required metadata or arm64 Flutter libraries.")
    bundle = json.loads(archive.read("module.json")).get("app", {}).get("bundleName")
    if bundle != "com.azurekiln.zentick":
        raise SystemExit("HAP bundle differs from com.azurekiln.zentick.")
    abis = {name.split("/")[1] for name in names if name.startswith("libs/") and name.count("/") >= 2}
    if abis != {"arm64-v8a"}:
        raise SystemExit("HAP must contain only the requested arm64 ABI.")
    for name in required[-2:]:
        with archive.open(name) as stream:
            header = stream.read(20)
        if (len(header) != 20 or header[:4] != b"\x7fELF" or header[4:6] != b"\x02\x01"
                or int.from_bytes(header[18:20], "little") != 183):
            raise SystemExit("HAP native library is not a 64-bit AArch64 ELF.")
    Path(sys.argv[2]).write_bytes(archive.read("pack.info"))
shutil.copyfile(source, sys.argv[1])
print("Verified unsigned HAP bundle, metadata and arm64 Flutter payload.")
PY

java -jar "$OHOS_APP_PACKER" --mode app --hap-path "$hap" \
  --pack-info-path "$pack_info" --out-path "$app" --force true --replace-pack-info false

python3 - "$hap" "$app" "$pack_info" <<'PY'
import hashlib
import json
import sys
import zipfile
from pathlib import Path

hap, app, pack_info = map(Path, sys.argv[1:])
with zipfile.ZipFile(app) as archive:
    if archive.testzip():
        raise SystemExit("An APP entry failed its CRC check.")
    modules = [name for name in archive.namelist() if name.endswith((".hap", ".hsp"))]
    if len(modules) != 1 or not modules[0].endswith(".hap"):
        raise SystemExit("APP must contain exactly the built HAP.")
    if hashlib.sha256(archive.read(modules[0])).digest() != hashlib.sha256(hap.read_bytes()).digest():
        raise SystemExit("APP packing changed the inner HAP bytes.")
    if archive.read("pack.info") != pack_info.read_bytes():
        raise SystemExit("APP packing changed pack.info.")
    identity = json.loads(archive.read("pack.info")).get("summary", {}).get("app", {}).get("bundleName")
    if identity != "com.azurekiln.zentick":
        raise SystemExit("APP bundle differs from com.azurekiln.zentick.")
print("Verified real APP packing and byte-identical inner HAP; both packages are unsigned.")
PY
