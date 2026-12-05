# Cloud validation record

Every command below ran in GitHub Actions, not on the workstation.

| Source revision | Run | Outcome |
| --- | --- | --- |
| dfe64c5d1dce98ef708d3b5472f943c9808c3846 | 47510975484 | Analyzer failed on six informational Material deprecations under Flutter 3.50.0; tests/builds skipped |
| e60c8c62f9d505139ccd448835f64c61a42aeb00 | 47512087267 | Superseded/cancelled by following documentation commit |
| 81872b4f9a1c3007b5249b9a24f5cb434f5918b7 | 47512481740 | Analyzer passed; 10 tests passed, one existing ListTile test hit a new Flutter 3.50 assertion; builds skipped |
| 6d7bfe1336b77f50c771aaae22f0578476776aee | 47513444379 | Upstream verification and six platform builds passed; OHOS HAP built, APP rejected the nonstandard pack.info basename |
| 72ab83285bc710b56b70efc8aaf86c25378f43bd | 47516579886 | PR #1, attempt 1: all eight jobs successful, seven platform artifacts |
| 33b78f96e7c1ecedaeecf8cf74b6b56a0c6b70e6 | 47521262787 | Merged main, push, attempt 1: all eight jobs successful; completed 2026-12-05T13:46:57Z |

The analyzer retains fatal warnings/errors and displays informational notices.
The migration keeps application source and tests intact. Upstream CI selects
official Flutter 3.41.9, commit 00b0c91f06209d9e4a41f71b7a512d6eb3b9c694,
with Dart 3.11.5 satisfying pubspec ^3.11.5. Official release metadata and tag
were checked by the CI worker. The upstream tag 3.41.10 does not exist; the
separately pinned OHOS fork remains 3.41.10-ohos-1.0.1.

The OHOS APP correction supplies the packing tool's required basename
`pack.info` in a dedicated runner temporary directory. Application source and
tests were preserved. PR #1 merged only after its complete successful run.
The main run waited for macOS/iOS hosted capacity; both eventually succeeded.

## Successful main artifact metadata

The GitHub API returned these seven nonexpired artifacts for run 47521262787
at the exact main SHA above. Names have prefix `zentick-1.0.0-`.
Digests identify uploaded artifact archives, not separately inspected package
members. No artifacts were downloaded to either workstation checkout.

| Platform suffix | Artifact ID | Bytes | Archive SHA-256 |
| --- | --- | --- | --- |
| android | 15933398786 | 50172797 | 2b36cf20bf2101d85103ee75271539fed226c22356f52cd6494dd6e58e79a639 |
| ohos-arm64 | 15933667159 | 34051141 | 9d71a5f80d51b5f842be94984e477a4a4e172034fd8211a3958c689ea9b88a19 |
| windows | 15933142244 | 12349580 | 1ec3f07379bdb07238ce7f44cc2119c95486f5e550f022114843eb23a4e461fa |
| linux | 15933206635 | 18894202 | 712b36485f0ec65887e5bc60e3228e7900396141b0a6ab8b09f02976fa8c22e6 |
| web | 15933164875 | 12373075 | c7c523aea50f1676c18a7aa0d5c01e702e45ed7526a8ce1edf0b34c0682310d4 |
| macos | 15934104440 | 17477192 | 4feb00daad1486b5c9703d57a5d6245a5ca2428c2d91aea364178ae625821ab0 |
| ios | 15935064771 | 7967247 | 51ed7187103c17fab7d69a0c8148d207b088fbac26ec7acfeec16e32f91ec791 |

These are public debug/unsigned outputs. The schema-1 manifest is present at
this SHA as blob `441d3059495e8554732e38dda5718e524de2f3d8`; Android APK and
both OHOS HAP/APP selectors match staging and central registration. Production
certificate/profile acceptance remains open in central-registration.md.

This record describes the validated implementation snapshot. The subsequent
documentation commit also requires its own successful main run and a fresh
three-way parity report. The final handoff records that last SHA/run externally,
avoiding an endless sequence of commits that update their own commit ID.
