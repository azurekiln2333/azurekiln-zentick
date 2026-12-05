# Four-Pi audit reconciliation

All four old-workspace workers completed read-only audits on 2026-12-05 after the provider recovered. Their model/session evidence was newapi/gpt-6.1-sol, thinking max. No source edits, Git mutations, local builds/tests/analyzers/installations or artifact downloads were performed by them.

## Tracking and original source

The baseline consists of 30 modified tracked files, one tracked deletion and 16 new files expanded from ten status entries: 47 source/documentation paths altogether. Preserve existing branding, timestamps, persistence, import/export, native plugin, tests, dependency/lock and Trellis changes. The original picker task has seven files; an eight-file phrase in two reports was a counting typo. Migration records were being created during the inventory, so their count is a snapshot rather than a fixed acceptance number.

Tracked integration counts: .trellis 63, .claude 53, .codex 8, .pi 8 and .agents 46. Existing scoped tracked files do not match ignore rules. The default global ignore lists AGENTS.local.md and *.local.md; it does not affect durable project inventory. The user explicitly requested .trellis/.developer tracked, overriding the generic local-only default.

Full author/committer/message inspection of all 14 original commits found no AI attribution. The original identity is the user's existing Git identity; new migration commits retain it. This is independent of preserving Claude integration source files.

## Essential hosted bootstrap inputs

- Android gradlew, gradlew.bat and gradle-wrapper.jar are ignored in the existing project. Hosted setup must provision the wrapper before using it. wrapper.properties pins Gradle 8.14. Runner-local android/local.properties is required by settings.gradle.kts and must be generated from runner SDK paths.
- Ignored ohos/package.json points flutter-hvigor-plugin at a machine-local SDK path. Hosted setup must supply the equivalent runner-local dependency; do not publish the old package.json or lockfiles containing local HAR/Pub-cache paths.
- OHOS GeneratedPluginRegistrant.ets and Android/iOS registrants are generated and ignored. Hosted preparation must regenerate them. The hand-written ConfigFilePickerPlugin.ets is required source and must be tracked.
- Existing tracked Linux/Windows/macOS registrants and CMake lists are source scaffolding. Preserve them and .metadata.
- rawfile/buildinfo.json5 is an intentional relocation of the deleted profile/buildinfo.json5: normalized contents match and enable_impeller remains true. The two changed 397443-byte PNG icons are intentional source assets, both SHA256 2CA1016CC3A1B277AE6610DE3E307DB06DB016A5B7F8251BC7F28565DD5201DA.

## Signing and CI constraints

Remove both local OHOS signing blocks and the product signingConfig binding before publication, preserving non-signing SDK settings. Do not print a raw diff containing removed passwords. Add narrowly scoped secret-file prevention where absent. Android keeps com.example.qfliclock and its current debug signing; OHOS keeps com.azurekiln.zentick.

Private release remote main was verified as 16ea5978f7c62515be9dbe528021efb7e7318f77, with successful Check run 47395108176. Local release HEAD 88d0f7e4c4366cfb3cdcd784142b0422f4c9aa4f belongs to an unrelated unmerged Shellcat registration branch; do not alter or include its work. The reference Next checkout is not proof of current remote-green CI: the Pi observed remote main 972bbf25dcdd32b64abebbfeb48674fac63822d6 with failed Android run 47484700317. Use its source as reference only.

Central profile-mapped OHOS products require genuine HAP and APP artifacts. Merely copying a HAP-only reference workflow cannot satisfy that contract. Shared secrets, profile and signer fingerprints are not configured/verified; registration approval and owner credential provisioning remain necessary.

Detailed Pi B report: E:/MyNewProjects/Temp/azurekiln-zentick-migration-20261205/assignment-b-ci-signing-research.md. Pi D report was promoted into research/topology-deletion-safety.md. Temporary report directory contains no repository or linked worktree and must be recycled only after verified integration.
