# CI implementation review

Reviewed on December 5, 2026 against source revision
`dfe64c5d1dce98ef708d3b5472f943c9808c3846`, with the migration coordinator's
concurrent specification edits read for consistency. This review owns only
this report. No implementation file, Git index, commit or remote was changed.

## Conclusion

The text-level integration review passes after correction `e60c8c6`. The one
confirmed blocker was informational Flutter deprecations being fatal in the
first workflow revision; the upstream implementer corrected it to explicit
`--no-fatal-infos --fatal-warnings`. No additional blocking implementation
mismatch was found in the reviewed workflow, bootstrap helpers or artifact
contract.

Cloud acceptance remains open. The first PR run `47510975484`, attempt 1, failed
at Analyze source for this revision; tests and all platform builds were skipped.
A later workflow revision needs its own successful PR run, followed by a
successful non-PR main run at the exact final source SHA.

## Findings fixed by this reviewer

None. The upstream implementer fixed the sole confirmed issue in `e60c8c6`;
this reviewer confirmed the changed command through source inspection.

## Findings not fixed by this reviewer

1. **Resolved by the upstream implementer — informational deprecations.**
   At the initial revision, `.github/workflows/ci.yml:47` used
   `flutter analyze --fatal-infos`. The
   hosted failure log contains six `deprecated_member_use` information messages
   for the existing `package:flutter/material.dart` imports in `lib/main.dart`,
   four page files and `test/widget_test.dart`; no analyzer warning or error was
   reported. Correction `e60c8c6` now uses explicit
   `--no-fatal-infos --fatal-warnings`, retaining fatal warnings/errors.
   Existing imports are preserved so migration does not
   introduce a new Material dependency or break the separately pinned OHOS
   framework. The infrastructure specification records this boundary.

2. **Acceptance gate — actual platform execution remains required.**
   The first run did not reach tests or platform compilation because both build
   jobs depend on verification. Text inspection is not a successful lint,
   type-check, test or build result. The coordinator owns subsequent cloud
   runs and correction of any concrete failures.

3. **Production signer acceptance remains open.**
   Public outputs are debug/unsigned inputs. The central registration and
   source manifest do not prove certificate identity. The credential owner
   must provision the central secrets and obtain real signature/profile
   verification before certificate parity can be reported.

## Inspected contracts

- `.github/workflows/ci.yml:3` includes PR-to-main, main-push and manual
  triggers without path filters. Contents access is read-only; checkout
  credentials are not persisted. All three jobs explicitly require a
  GitHub-hosted runner and have bounded timeouts.
- The six upstream matrix platforms are Android, web, Linux, Windows, macOS
  and iOS. OHOS has a separate Linux job and separate Flutter/SDK pins. The
  existing tests run in the verification job before platform jobs.
- `tool/ci/setup_flutter.sh:5` rejects local/self-hosted execution before
  setup. Its clone is pinned to a tag plus exact commit assertion; Windows
  paths are converted for Git Bash and native tools. `.gitattributes:10`
  keeps workflow YAML and shell scripts in LF on hosted Windows.
- `tool/ci/setup_android.sh` regenerates ignored Gradle wrappers from the
  pinned Gradle commit, compares each Git blob, retains Gradle 8.14, and writes
  runner-local SDK paths to `android/local.properties`. The existing Android
  application ID and debug release signing configuration are preserved.
- `tool/ci/build_upstream.sh` checks the exact Flutter commit, platform/runner
  pairing and application version. Platform commands retain existing app
  behavior; iOS explicitly disables code signing.
- Staging checks the existing Windows/Linux binary names (`qfliclock`), macOS
  product `ZenTick.app`, iOS product `Runner.app`, and standard APK output.
  Linux/Apple tar archives preserve executable permissions and native
  framework symlinks. Uploads are restricted to `artifacts/<platform>/`;
  unexpected top-level staging contents fail before upload.
- `tool/ci/setup_ohos.sh` verifies the split archive sizes and SHA-256 values,
  combined archive digest, SDK API 26, Node version, exact Flutter fork commit
  and required Hvigor plugin. It exports SDK, Node, Flutter and packing-tool
  paths for later workflow steps.
- `tool/ci/build_ohos.sh` rejects public signing fields, builds without
  codesigning, requires a genuine unsigned HAP with the expected bundle and
  AArch64 native libraries, and creates a genuine APP using the packing tool.
  It verifies APP integrity and byte-identical inner HAP and pack metadata.
- `.github/release-artifacts.json` schema 1 selects `main` and `ci.yml`.
  Android artifact `zentick-*-android` selects `ZenTick-*-android.apk` and ID
  `com.example.qfliclock`. OHOS artifact `zentick-*-ohos-arm64` selects both
  `ZenTick-*-ohos-arm64.hap` and `.app`, with bundle `com.azurekiln.zentick`.
  These match workflow uploads and the flat staging output names.
- `tool/ci/stage_artifacts.py:71` records the actual checkout and rejects a
  mismatch with `GITHUB_SHA`. Provenance also records workflow/event/run/attempt,
  runner, pinned toolchain, package sizes and hashes, plus explicit signing
  state and `production_signed: false`. SHA256SUMS covers packages and
  provenance. Main acquisition must use exact-SHA successful non-PR attempt-1
  artifacts; the PR merge checkout's provenance is not production acquisition
  evidence.
- The public workflow has no secret references or production-signing dispatch.
  `/artifacts/`, local SDK pointers, caches, build outputs and credentials stay
  ignored. Handwritten source and durable Trellis records are preserved by
  separate source inventory checks.

## Verification

- Lint/analyzer: cloud run `47510975484` failed on the six information messages
  above. No local analyzer was run.
- Type-check: no standalone local or cloud type-check result is claimed;
  subsequent analyzer and platform compile results are required.
- Tests: skipped in that run after analyzer failure; no local tests were run.
- Builds: skipped in that run; no local builds, installations or artifact
  downloads were performed.
- Review method: source/configuration/specification reading, read-only Git
  metadata, and `gh run view --log-failed` / run metadata only. No CI helper or
  project script was executed on this workstation.

Final old/new/GitHub parity, clean working trees, main-only branches, agent
handoff and old-directory deletion readiness belong to the coordinator's
separate final migration gate.
