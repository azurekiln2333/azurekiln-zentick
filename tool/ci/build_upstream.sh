#!/usr/bin/env bash
set -euo pipefail

if [[ "${GITHUB_ACTIONS:-}" != true || "${CI:-}" != true || "${RUNNER_ENVIRONMENT:-}" != github-hosted ]]; then
  echo '::error::Compilation is restricted to GitHub-hosted Actions.'
  exit 1
fi
: "${APP_VERSION:?}" "${FLUTTER_ROOT:?}" "${FLUTTER_COMMIT:?}"
platform="${1:?Pass an upstream platform.}"
task_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$task_root"
[[ "$(git -C "$FLUTTER_ROOT" rev-parse HEAD)" == "$FLUTTER_COMMIT" ]] || { echo '::error::Unexpected upstream Flutter revision.'; exit 1; }

python - <<'PY'
import os
import re
from pathlib import Path

version = re.search(r"(?m)^version:\s*([^+\s]+)", Path("pubspec.yaml").read_text())
if not version or version.group(1) != os.environ["APP_VERSION"]:
    raise SystemExit("APP_VERSION must match the existing pubspec version.")
PY

case "$platform:${RUNNER_OS:-}" in
  android:Linux | web:Linux) ;;
  linux:Linux)
    sudo apt-get update
    sudo apt-get install --yes clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev
    flutter config --enable-linux-desktop
    ;;
  windows:Windows) flutter config --enable-windows-desktop ;;
  macos:macOS) flutter config --enable-macos-desktop ;;
  ios:macOS) ;;
  *) echo "::error::Unsupported platform/runner combination: $platform/${RUNNER_OS:-}"; exit 1 ;;
esac

flutter pub get
case "$platform" in
  android) flutter build apk --release ;;
  web) flutter build web --release ;;
  linux) flutter build linux --release ;;
  windows) flutter build windows --release ;;
  macos) flutter build macos --release ;;
  ios) flutter build ios --release --no-codesign ;;
esac
