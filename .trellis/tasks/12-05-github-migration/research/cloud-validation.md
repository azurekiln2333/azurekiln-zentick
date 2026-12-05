# Cloud validation record

Every command below ran in GitHub Actions, not on the workstation.

| Source revision | Run | Outcome |
| --- | --- | --- |
| dfe64c5d1dce98ef708d3b5472f943c9808c3846 | 47510975484 | Analyzer failed on six informational Material deprecations under Flutter 3.50.0; tests/builds skipped |
| e60c8c62f9d505139ccd448835f64c61a42aeb00 | 47512087267 | Superseded/cancelled by following documentation commit |
| 81872b4f9a1c3007b5249b9a24f5cb434f5918b7 | 47512481740 | Analyzer passed; 10 tests passed, one existing ListTile test hit a new Flutter 3.50 assertion; builds skipped |

The analyzer retains fatal warnings/errors and displays informational notices.
The migration keeps application source and tests intact. Upstream CI selects
official Flutter 3.41.9, commit 00b0c91f06209d9e4a41f71b7a512d6eb3b9c694,
with Dart 3.11.5 satisfying pubspec ^3.11.5. Official release metadata and tag
were checked by the CI worker. The upstream tag 3.41.10 does not exist; the
separately pinned OHOS fork remains 3.41.10-ohos-1.0.1.

Final successful PR/main evidence remains pending. Historical failures and
cancelled runs do not satisfy the final exact-source acceptance gate.
