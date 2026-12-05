# Hosted builds and central signing inputs

## 1. Scope / Trigger

Apply when changing `.github/workflows/ci.yml`, the release artifact manifest,
`tool/ci/`, SDK pins, platform output names or production-signing acquisition.
Preserve app behavior, Android ID `com.example.qfliclock`, OHOS bundle
`com.azurekiln.zentick` and the separate upstream/OHOS Flutter toolchains.

## 2. Signatures

Runner-only entry points:

```bash
bash tool/ci/setup_flutter.sh
bash tool/ci/setup_android.sh
bash tool/ci/build_upstream.sh <android|web|linux|windows|macos|ios>
bash tool/ci/setup_ohos.sh
bash tool/ci/build_ohos.sh
python tool/ci/stage_artifacts.py --platform <platform>
```

The workflow runs on PRs targeting main, pushes to main and manual dispatch.
No path filter may prevent validation of a final evidence commit.

## 3. Contracts

- Every helper requires `GITHUB_ACTIONS=true`, `CI=true` and
  `RUNNER_ENVIRONMENT=github-hosted`. Local calls must exit before setup/build.
- Workflow pins define `APP_VERSION`, `FLUTTER_VERSION`, `FLUTTER_COMMIT`,
  `FLUTTER_OHOS_VERSION`, `FLUTTER_OHOS_COMMIT`, `OHOS_TOOLS_VERSION` and
  `OHOS_NODE_VERSION`. `APP_VERSION` equals the existing pubspec version before
  its build-number suffix. Setup exports paths through GITHUB_ENV/GITHUB_PATH.
- Upstream uses Flutter 3.41.9 (Dart 3.11.5); OHOS uses 3.41.10-ohos-1.0.1 with API 26 tools
  and Node 24.14.1. Exact revisions/hashes live in workflow and ohos-tools.json.
  The upstream 3.41.10 tag does not exist. Keep the upstream 3.41 line for this
  migration: a 3.50 trial introduced a ListTile assertion in an existing test;
  a framework/UI upgrade is outside the source-preservation scope.
- Android bootstrap provisions the ignored Gradle 8.14 wrappers from a pinned
  commit, verifies Git blob IDs, and writes runner SDK paths to local.properties.
- `ci.yml` analyzes source and runs existing tests before platform builds.
  Informational framework deprecations are nonfatal; warnings/errors remain
  fatal. Do not migrate Material imports merely to suppress informational
  messages: the OHOS fork must retain compatible source.
- Staging writes only selected packages, provenance.json and SHA256SUMS under
  `artifacts/<platform>/`. `/artifacts/` stays ignored; uploads never use the
  whole checkout or a broad build directory.
- Provenance includes actual checked-out SHA, event, run ID/attempt, platform,
  runner, pinned Flutter revision, signing state, package sizes and SHA256.
  SHA256SUMS covers packages and provenance.
- Schema 1 `.github/release-artifacts.json` selects branch main and ci.yml.
  Android selects artifact `zentick-*-android`, member `ZenTick-*-android.apk`.
  OHOS selects `zentick-*-ohos-arm64`, members `ZenTick-*-ohos-arm64.hap` and
  `ZenTick-*-ohos-arm64.app`. Both formats are mandatory.
- OHOS helper produces a genuine APP, verifies bundle and arm64 payload,
  and requires its inner HAP bytes to equal the standalone HAP.
  The packing tool requires the metadata basename `pack.info`; place it in a
  dedicated runner temporary directory rather than adding a product prefix.
- Central acquisition accepts completed-success NON-PR runs at the resolved
  main SHA, attempt 1. A PR artifact or an older SHA is insufficient.
- Production signing happens in private qflistudio-release after owner secret
  provisioning; debug/unsigned public artifacts prove no production identity.

## 4. Validation & Error Matrix

| Condition | Required behavior |
| --- | --- |
| Local/self-hosted invocation | Exit before setup or build |
| SDK tag or archive integrity mismatch | Fail without accepting the toolchain |
| Missing output or unexpected staged filename | Fail before upload |
| Checkout SHA differs from GITHUB_SHA | Reject provenance |
| OHOS signing field appears in public profile | Fail unsigned build |
| Missing APP, wrong bundle/ABI, changed inner HAP | Fail OHOS output acceptance |
| Analyzer warning/error or failed existing test | Fail verification |
| Missing production secrets/fingerprints | Keep signing acceptance open |

## 5. Good / Base / Bad Cases

- Good: final main SHA has a successful attempt-1 run, all seven platform
  artifacts and matching APK/HAP/APP member names; central owner can acquire it.
- Base: a PR has successful build/test jobs; it is eligible to merge, while a
  successful main run is still required for signing acquisition.
- Bad: rerunning an old main job, renaming a HAP to APP, uploading local keys,
  copying local Flutter package paths, or claiming debug-signer equality.

## 6. Tests Required

Use hosted `flutter analyze --no-fatal-infos` and `flutter test --reporter
expanded`, then every platform job. Assert source/toolchain SHA equality and
required nonempty packages in staging. The OHOS build must check zip integrity,
bundle/ABI and byte-identical inner HAP. Inspect exact-head PR/main job results
with gh; do not execute these commands locally or download artifacts locally.

## 7. Wrong vs Correct

Wrong: publish only an unsigned HAP and mark the registered product ready.

Correct: upload the genuine unsigned HAP and APP in one stable artifact,
record their hashes and exact source run, then leave production certificate
acceptance open until the credential owner provisions and verifies signing.
