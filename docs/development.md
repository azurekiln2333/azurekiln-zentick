# Development, CI and signing

This document records how Zentick is built, verified and signed. User-facing
documentation lives in [`../README.md`](../README.md); the rules every
contributor must follow are in [`../AGENTS.md`](../AGENTS.md).

## Hosted-only verification

Every build, test, analyzer run, dependency install and package step runs on
GitHub-hosted runners. Nothing in this repository is validated on a developer
machine.

This is the repository's required verification policy for Android, web,
Linux, Windows, macOS, iOS and HarmonyOS. Hosted runs provide the shared
verification evidence for each reviewed commit.

What is allowed locally:

- Reading and editing source.
- Inspecting Git metadata and text (`git status`, `git diff`, `git log`,
  `git ls-files`, `git check-ignore`, `git rev-list`, `git show`).
- Running Trellis task-script commands that only manage planning metadata.

What is not allowed locally:

- `flutter`, `dart`, `gradle`, `cmake`, `ninja`, `xcodebuild`, `hvigor`,
  `pub`, `npm`, `ohpm`, or any package-manager command that writes output.
- Installing or restoring dependencies, SDKs or toolchains.
- Downloading artifacts, installers or caches into the checkout.
- Running emulators or native compilation.

Read CI state with GitHub tooling instead:

```bash
gh run list --branch main
gh run view <run-id> --log-failed
gh pr checks <pr-number>
```

**Reporting rule**: quote the commit SHA and the run ID together. A green run of
an older commit says nothing about the current tree.

> Status note: this section describes the required process, not a claim that
> every workflow has already completed successfully. Record actual run IDs and
> conclusions in the Trellis task.

## What is committed

Tracked:

- Application source under `lib/`, `test/`, `tool/`.
- Platform project skeletons: `android/`, `ios/`, `linux/`, `macos/`, `web/`,
  `windows/`, `ohos/`, plus `pubspec.yaml`, `pubspec.lock` and `analysis_options.yaml`.
- Source-referenced HarmonyOS assets, including
  `ohos/entry/src/main/resources/rawfile/buildinfo.json5`.
- Trellis durable records: `.trellis/tasks/`, `.trellis/spec/`,
  `.trellis/workspace/`, `.trellis/.developer`, and project instructions.

Ignored (see `../.gitignore` and `../.trellis/.gitignore`):

- Build output such as `build/`, `ohos/build/`, `ohos/entry/build/` and
  `android/.gradle/`.
- Dependency trees such as `ohos/oh_modules/`, `ohos/entry/oh_modules/` and
  `ohos/node_modules/`.
- Machine-local files: `android/local.properties`, `ohos/local.properties`,
  generated plugin registrants and lock files produced by a local SDK,
  `.dart_tool/`, ephemeral Flutter folders.
- Local runtime state such as `.trellis/.runtime/` and IDE system state.
- Secrets and signing material: `.env*` (except `.env.example`), `*.keystore`,
  `*.jks`, `*.p12`, `*.pfx`, `*.p7b`, `*.pem`, `*.key`, `*.cer`, `*.p7s`.

`.trellis/.developer` is deliberately tracked: journals, task ownership and
spec authorship must survive a fresh clone.

Ignore entries cover generated output, dependencies, caches, runtime state,
machine-local overrides and secrets. Never ignore required source, a
user-facing asset or a durable Trellis record.

## CI and the artifact contract

Code, workflow and configuration changes go through a pull request and merge
only after every applicable check succeeds. Documentation-only and
Trellis-record-only changes may go straight to `main`. Every build or test
workflow must trigger on `pull_request` so pull requests actually exercise it.

Public CI produces, for each buildable platform:

- Unmodified source revision (full commit SHA) recorded alongside the artefact.
- Stable artefact names and a checksum file, so a downloaded artefact can be
  tied back to the exact revision that produced it.
- Unsigned or throwaway debug-signed packages. These are for smoke testing,
  not distribution.

Artefacts stay on GitHub. Do not download them into either checkout.

> Status note: the exact workflow names, artefact names and checksum format are
> defined by the committed workflows under `.github/workflows/`. Cite the
> workflow file and run ID when reporting, rather than restating names here
> where they can drift.

## Signing boundary

Two layers, kept strictly apart:

1. **Public builds (this repository)** — unsigned, or debug-signed with a key
   the workflow generates for itself. No production key material is present.
2. **Formal production signing (private `qflistudio-release` repository)** —
   the credential owner provisions Android keystores, HarmonyOS certificates
   and signing profiles centrally and registers this product in the shared
   release manifest.

Rules that follow:

- No keystore, certificate, `.p12`, `.p7b`, password or profile name is
  committed here. Platform build profiles in this repository must not contain
  local signing paths or credentials. Production signing credentials are
  injected only in private `qflistudio-release` hosted jobs.
- Production signing of HarmonyOS artefacts requires both the HAP and the APP
  to be signed.
- Claiming that production artefacts match each other requires verified signer
  fingerprints from real artefacts and a valid profile check. Until those exist,
  the item stays open in the Trellis task rather than being reported as done.

## Temporary files and workspaces

Scratch repositories, worktrees and temporary files live outside the checkout:

```
E:/MyNewProjects/Temp/<repository>-<purpose>-<YYYYMMDD>
```

After a change is verified and merged, move the scratch directory into
`E:/MyNewProjects/Temp/ARecyclerBin/`. Use `git worktree move` for linked
worktrees. Do not delete files on your own initiative; report readiness and let
the owner clear the recycler.

## Branches

Keep only `main`. Work on a branch, open a pull request, wait for green checks,
merge, then delete both the local and remote branch and retire its worktree.
