# Research: Source preservation and publication hazards

- Query: Preserve all existing ZenTick source while excluding build artifacts, machine configuration and signing material before migration to public GitHub.
- Scope: Internal source, text and filesystem metadata, plus authoritative Git evidence supplied by the coordinator; this research role does not execute Git operations.
- Date: 2026-12-05

## Findings

### Publication blocker: signing material

`ohos/build-profile.json5:3-30` contains debug and release signing configurations. Password-bearing fields occur at lines 10, 14, 22 and 24. Certificate, profile and keystore paths point to this Windows machine at lines 8, 11, 13, 21, 26 and 27. Secret values were not reproduced in this report or tool output.

The coordinator subsequently inspected this path in all 14 historical commits and found no nonempty `keyPassword`, `storePassword`, `certpath`, `storeFile` or `profile` fields. The current signing material is therefore an uncommitted working-tree publication blocker; this targeted check does not establish a need to rewrite those historical commits. Remove the local signing material before staging the file. The public tree must use the shared cloud signing contract, with credentials held by the private release service.

### Coordinator-supplied Git history and tracking evidence

The following checks were performed by the root coordinator and supplied to this researcher on 2026-12-05:

- `git ls-files` contains 879 paths. The filename inventory found no tracked build-artifact or private-key candidates.
- `git rev-list --objects --all` identified two `ohos/build-profile.json5` blobs as the relevant signing-configuration candidates. Inspection of this path in all 14 historical commits found zero nonempty values for the five signing fields listed above.
- A full author, committer and commit-message check for `Claude`, `Co-Authored-By` and `Generated with` returned zero flags across the 14 commits.
- `.trellis/.developer` is ignored by `.trellis/.gitignore:2`. Trellis version/config/common helpers and Codex configuration are already tracked.
- `git diff -- .gitignore ohos/.gitignore` is empty. The OHOS generated-output exclusions predate this audit. The six backslash-separated paths following the first root `.gitignore` output were a separate `rg --files` listing, not ignore rules; there is no evidence of concurrent ignore-file edits.

These results cover filename candidates, the identified signing fields and commit attribution. They are not a claim that every possible credential format in every historical blob was exhaustively scanned.

### Source completeness: initial dirty inventory

The coordinator's initial `git status --short` snapshot contained 41 status entries: 31 modified/deleted tracked paths and 10 untracked file/directory entries. Directory entries contain multiple files and must be expanded when staging.

Preserve these pre-existing modified source/config/documentation paths:

- `.trellis/spec/frontend/index.md`
- `README.md`
- `android/app/src/main/AndroidManifest.xml`
- `ios/Runner/Info.plist`
- `lib/data/app_data_codec.dart`
- `lib/main.dart`
- `lib/models/app_models.dart`
- `lib/pages/home_page.dart`
- `lib/pages/settings_page.dart`
- `lib/services/app_controller.dart`
- `linux/runner/my_application.cc`
- `macos/Flutter/GeneratedPluginRegistrant.swift`
- `macos/Runner/Configs/AppInfo.xcconfig`
- `ohos/AppScope/app.json5`
- `ohos/AppScope/resources/base/element/string.json`
- `ohos/AppScope/resources/base/media/app_icon.png`
- `ohos/entry/src/main/ets/entryability/EntryAbility.ets`
- `ohos/entry/src/main/module.json5`
- `ohos/entry/src/main/resources/base/element/string.json`
- `ohos/entry/src/main/resources/base/media/icon.png`
- `ohos/entry/src/main/resources/en_US/element/string.json`
- `ohos/entry/src/main/resources/zh_CN/element/string.json`
- `pubspec.lock`
- `pubspec.yaml`
- `test/widget_test.dart`
- `web/index.html`
- `web/manifest.json`
- `windows/runner/Runner.rc`
- `windows/runner/main.cpp`

Preserve the product-independent fields in `ohos/build-profile.json5` while replacing its signing material through the approved migration design. Account for the pre-existing deletion of `ohos/entry/src/main/resources/base/profile/buildinfo.json5` together with the current rawfile metadata described below.

Preserve these newly created source and durable task files:

- `.trellis/spec/frontend/file-transport.md`
- all durable records in `.trellis/tasks/09-23-fix-ohos-config-picker/`
- `lib/services/config_file_transport.dart`
- `lib/services/local_json_store.dart`
- `lib/services/local_json_store_io.dart`
- `lib/services/local_json_store_stub.dart`
- `lib/services/local_json_store_web.dart`
- `ohos/entry/src/main/ets/plugins/ConfigFilePickerPlugin.ets`
- `test/config_file_transport_test.dart`

These new Dart files are required dependencies: `lib/services/app_controller.dart:9-10` imports the transport and conditional persistence facade; `lib/services/local_json_store.dart:1-3` exports the stub, IO and web implementations. Keeping only tracked files from the old HEAD would omit required application code. `ohos/entry/src/main/ets/entryability/EntryAbility.ets:4,10` imports and registers the new native file-picker plugin. Its channel name is defined at `ConfigFilePickerPlugin.ets:17` and matches `lib/services/config_file_transport.dart:14`.

Preserve existing branding and bundle values rather than renaming product internals during folder migration. Current OHOS bundle identity is `com.azurekiln.zentick` (`ohos/AppScope/app.json5:3`); the Dart package remains `qfliclock` (`pubspec.yaml:1`).

### Generated output exclusions

The current `ohos/entry/src/main/resources/rawfile/` directory contains 11 files totalling 70,589,429 bytes:

| Class | Files | Bytes | Migration treatment |
| --- | ---: | ---: | --- |
| `flutter_assets/` | 10 | 70,589,340 | Generated Flutter output; exclude from Git and regenerate only in cloud CI |
| `buildinfo.json5` | 1 | 89 | Small OHOS runtime metadata; decide together with the old tracked profile metadata deletion |

The generated assets include `kernel_blob.bin` (57,490,568 bytes), `isolate_snapshot_data` (11,031,872 bytes), VM snapshot data, generated manifests, bundled package fonts, notices and shaders. These are not new source assets. The existing `pubspec.yaml:57-62` declares only Material icons; it does not declare a custom assets directory.

At inspection time `ohos/.gitignore:17-20` excludes generated `rawfile/flutter_assets/` and `libapp.so`, `libflutter.so`, and `libvmservice_snapshot.so`. The two `ohos/entry/libs/` ABI directories were empty. Existing build/cache/local output directories include root `build/`, `.dart_tool/`, generated plugin metadata, platform ephemeral directories and machine `local.properties` files. Keep them excluded and do not copy them as source to the canonical clone.

Do not blanket-ignore all `rawfile/`: the current `rawfile/buildinfo.json5:1-8` records `enable_impeller=true`; this is the only non-assets file found there. Preserve or regenerate that metadata deliberately without restoring the obsolete location accidentally.

`ohos/entry/.gitignore:7` excludes `GeneratedPluginRegistrant.ets`; the existing file identifies itself as Flutter-generated at lines 4-8. `EntryAbility.ets:3,9` requires it, so OHOS cloud preparation must regenerate it before compilation. Its absence from a fresh checkout is acceptable only when the cloud workflow performs that regeneration. In contrast, the adjacent hand-written `ConfigFilePickerPlugin.ets` must be tracked.

### Tracked source-like generated files

The macOS plugin registrant is present in the coordinator's initial tracked modifications. Linux and Windows plugin registrants and generated CMake plugin lists are also present in the source tree. Do not remove these established source-side registration files merely because their names contain `generated`; distinguish them from binaries, ephemeral directories and runtime caches.

`.metadata:4` explicitly states that the Flutter project metadata should be version controlled. It records all supported platform scaffolds at lines 14-38. Keep it in the source migration.

### Durable Trellis records

The existing picker task still records `status: in_progress` (`.trellis/tasks/09-23-fix-ohos-config-picker/task.json:6`), while its PRD contains checked acceptance criteria and a historical validation note at lines 18-28. Preserve these records exactly unless the coordinator separately reconciles task status with verifiable evidence. Historical notes are not evidence of this migration's CI outcome.

Related contract: `.trellis/spec/frontend/file-transport.md` describes native picker, cancellation and error behavior. The migration must preserve those existing import/export functions and their tests. No product repairs were performed during this research.

## Sanitization evidence: `ohos/build-profile.json5`

Applied during migration execution on 2026-12-05. This appendix supersedes the working-tree condition described under "Publication blocker: signing material"; that finding remains accurate as the pre-sanitization record and the historical-commit conclusion is unchanged.

Private preservation:

- The original signing-bearing configuration was copied before editing to `E:/MyNewProjects/Temp/azurekiln-zentick-migration-20261205/private-local-config/ohos-build-profile.original.20261205.json5` (2042 bytes).
- Access to that copy is restricted to the local owner account and `NT AUTHORITY\SYSTEM`; no group/other principals were granted access.
- No keystore, certificate or `.p12`/`.cer`/`.p7b` key material was copied; only the configuration text that references external paths was preserved. The actual key files remain outside the repository and outside this backup.
- No secret value, key, alias or raw diff of the secret-bearing lines was written to the repository, this record, or any tool output.

Field-name and count verification (values never reproduced):

| Field | Original backup | Sanitized working tree |
| --- | ---: | ---: |
| `signingConfigs` | 1 | 0 |
| `signingConfig` (product binding) | 1 | 0 |
| `storePassword` | 2 | 0 |
| `keyPassword` | 2 | 0 |
| `certpath` | 2 | 0 |
| `storeFile` | 2 | 0 |
| `keyAlias` | 2 | 0 |
| `profile` (signing profile reference) | 2 | 0 |
| `certificate` | 0 | 0 |

The two configuration entries in the backup were both populated: each of `storePassword`, `keyPassword`, `certpath`, `storeFile` and `profile` had a nonempty value. Those five fields are now entirely absent from the working tree.

Preserved non-signing content, confirmed by parsing the sanitized file as JSON and by comparison with the backup:

- `app.products[0]`: `name` = `default`, `compatibleSdkVersion` = `5.1.0(18)` (API 18), `runtimeOS` = `HarmonyOS`, `targetSdkVersion` = `26.0.0`.
- `app.buildModeSet`: `debug`, `profile`, `release`.
- `modules[0]`: `name` = `entry`, `srcPath` = `./entry`, one target `default` applying to product `default`.

The sanitized file parses as valid JSON5 and the only remaining `profile` token is the `buildModeSet` entry name, not a signing reference. Working-tree diff against `HEAD` is limited to the removal of `signingConfigs` and the `signingConfig` binding plus the pre-existing addition of `targetSdkVersion`: 1 insertion, 2 deletions. Bundle identity `com.azurekiln.zentick` and all product/UI values are untouched.

The file is therefore safe to stage. Cloud release signing is expected to supply credentials at build time per `signing-ci.md`; no signing material is required in the public tree.

## Files found

- `ohos/build-profile.json5` — local signing secrets and machine certificate paths; public push blocker.
- `ohos/entry/src/main/resources/rawfile/` — generated asset bundle plus 89-byte metadata.
- `ohos/entry/src/main/ets/plugins/ConfigFilePickerPlugin.ets` — essential hand-written native import/export plugin.
- `ohos/entry/src/main/ets/plugins/GeneratedPluginRegistrant.ets` — ignored generated plugin bridge required at cloud build time.
- `lib/services/local_json_store*.dart` — essential conditional persistence implementation.
- `lib/services/config_file_transport.dart` — essential transport implementation.
- `.trellis/tasks/09-23-fix-ohos-config-picker/` — durable existing progress record.
- `.metadata` — portable Flutter platform metadata.

## Related specs

- `.trellis/spec/frontend/file-transport.md` — user-visible import/export transport contracts.
- `.trellis/spec/frontend/quality-guidelines.md` — currently a template, no additional executable project rules.
- `E:/MyNewProjects/QFLIProjects/AGENTS.md` — cloud-only execution and no signing keys in product repositories.

## External references

None; findings are based on repository text and filesystem metadata, not external API assumptions.

## Caveats / Not Found

- No builds, tests, analyzers, dependency installation, artifact downloads, Git mutations or source edits were executed by this researcher.
- Targeted historical signing-field, tracked-filename and commit-attribution checks are recorded above from coordinator-supplied evidence. This report does not certify an exhaustive scan of every credential pattern in all historical content.
- Secret-bearing local configuration must be separated from source parity. A clean Git comparison alone does not establish that all required ignored source is accounted for or that old-directory deletion is safe.
- No keystore/certificate/package/native binary files were found outside excluded cache/build directories in the current source-oriented filename inventory; referenced signing material lives outside the repository. This does not certify historical blobs.
