#!/usr/bin/env bash
# Bootstrap only on a disposable GitHub-hosted runner.
set -euo pipefail

if [[ "${GITHUB_ACTIONS:-}" != true || "${CI:-}" != true || "${RUNNER_ENVIRONMENT:-}" != github-hosted ]]; then
  echo '::error::Flutter setup is restricted to GitHub-hosted Actions.'
  exit 1
fi
: "${RUNNER_TEMP:?}" "${GITHUB_ENV:?}" "${GITHUB_PATH:?}" "${FLUTTER_VERSION:?}" "${FLUTTER_COMMIT:?}"

sdk_root="$RUNNER_TEMP/zentick-flutter"
if [[ "${RUNNER_OS:-}" == Windows ]]; then
  sdk_root="$(cygpath -u "$sdk_root")"
fi
if [[ -e "$sdk_root" ]]; then
  echo '::error::Flutter target already exists; use a fresh hosted job.'
  exit 1
fi
git clone --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git "$sdk_root"
[[ "$(git -C "$sdk_root" rev-parse HEAD)" == "$FLUTTER_COMMIT" ]] || { echo '::error::Flutter tag resolved to an unexpected commit.'; exit 1; }

export PATH="$sdk_root/bin:$PATH"
export FLUTTER_ROOT="$sdk_root"
export PUB_CACHE="$RUNNER_TEMP/zentick-pub-cache"
if [[ "${RUNNER_OS:-}" == Windows ]]; then
  export FLUTTER_ROOT="$(cygpath -w "$sdk_root")"
  export PUB_CACHE="$(cygpath -w "$PUB_CACHE")"
  cygpath -w "$sdk_root/bin" >> "$GITHUB_PATH"
else
  printf '%s\n' "$sdk_root/bin" >> "$GITHUB_PATH"
fi
{
  echo "FLUTTER_ROOT=$FLUTTER_ROOT"
  echo "PUB_CACHE=$PUB_CACHE"
} >> "$GITHUB_ENV"
flutter config --no-analytics
flutter --version
echo "Verified Flutter $FLUTTER_VERSION ($FLUTTER_COMMIT)."
