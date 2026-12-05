#!/usr/bin/env bash
# Recreate ignored Android bootstrap inputs from pinned upstream sources.
set -euo pipefail

if [[ "${GITHUB_ACTIONS:-}" != true || "${CI:-}" != true || "${RUNNER_ENVIRONMENT:-}" != github-hosted ]]; then
  echo '::error::Android setup is restricted to GitHub-hosted Actions.'
  exit 1
fi
[[ "${RUNNER_OS:-}" == Linux ]] || { echo '::error::Android setup requires the hosted Linux job.'; exit 1; }
: "${FLUTTER_ROOT:?}" "${ANDROID_HOME:?}" "${GITHUB_ENV:?}"
task_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$task_root"

gradle_commit=34c560e3be961658a6fbcd7170ec2443a228b109
mkdir -p android/gradle/wrapper
while read -r relative expected; do
  curl --fail --location --retry 3 --connect-timeout 30 --max-time 180 \
    "https://raw.githubusercontent.com/gradle/gradle/$gradle_commit/$relative" \
    --output "android/$relative"
  [[ "$(git hash-object "android/$relative")" == "$expected" ]] || { echo "::error::Unexpected Gradle bootstrap content: $relative"; exit 1; }
done <<'WRAPPER'
gradlew 0f14772e0e50ffe504fa3be1a869e6281b09ccd1
gradlew.bat 8de1053a1f921b9ac5910187e2f99fdaa774f81a
gradle/wrapper/gradle-wrapper.jar 1b33c55baabb587c669f562ae36f953de2481846
WRAPPER
chmod +x android/gradlew

python - <<'PY'
import os
from pathlib import Path

wrapper = Path("android/gradle/wrapper/gradle-wrapper.properties").read_text()
if "gradle-8.14-all.zip" not in wrapper:
    raise SystemExit("The checked-in Gradle distribution differs from the pinned bootstrap.")
Path("android/local.properties").write_text(
    f"sdk.dir={os.environ['ANDROID_HOME']}\nflutter.sdk={os.environ['FLUTTER_ROOT']}\n",
    encoding="utf-8",
)
PY
echo "ANDROID_SDK_ROOT=$ANDROID_HOME" >> "$GITHUB_ENV"
sdkmanager="$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager"
[[ -x "$sdkmanager" ]] || { echo '::error::The hosted Android command-line tools are missing.'; exit 1; }
# Keep sdkmanager's exit status while allowing yes to finish with SIGPIPE.
(set +o pipefail; yes | "$sdkmanager" --licenses > /dev/null)
# AGP creates the standard debug key in this disposable runner's home. The
# existing release build uses that debug configuration; no private key is used.
