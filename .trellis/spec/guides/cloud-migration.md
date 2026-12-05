# Cloud Migration and Signing Boundary

> **Purpose**: Keep source, CI and signing responsibilities in the places this
> project has decided they belong. Read this before touching workflows,
> ignore rules, platform build configs or anything that looks like a key.

The durable agent rules live in the repository root [`AGENTS.md`](../../../AGENTS.md).
Operational commands and current status live in [`docs/development.md`](../../../docs/development.md).
This file only records the boundaries a code reviewer must defend.
Executable CI and artifact contracts live in
[`infra/hosted-builds.md`](../infra/hosted-builds.md).

---

## Where work is allowed to run

| Stage | Where | Never |
|-------|-------|-------|
| Read, edit, diff, Git inspection | Local checkout | — |
| Analyzer, unit/widget tests | GitHub Actions | Local machine |
| Platform builds (Android, web, Linux, Windows, macOS, iOS, HarmonyOS) | GitHub Actions | Local machine |
| Dependency / SDK / toolchain install | GitHub Actions | Local machine or checkout |
| Formal (production) signing | Private `qflistudio-release` repository | This repository |

This is the repository's required verification policy. Hosted runs provide
the shared verification evidence for each reviewed commit.

**Reporting rule**: quote the commit SHA *and* the run ID together. A green run
of an older commit says nothing about the current tree.

---

## What belongs in this repository

Tracked:

- All application source, assets referenced by source, and platform project
  skeletons.
- Trellis durable records: tasks, specs, research, journals, project
  instructions.
- Source-side plugin registrants that upstream Flutter platform templates
  already track.
- `.trellis/.developer` — tracked on explicit user request so journals and
  task ownership survive a fresh clone.

Ignored (see `.gitignore` and `.trellis/.gitignore`):

- Build output: `build/`, `ohos/build/`, `ohos/entry/build/`, `android/.gradle/`.
- Dependency trees: `ohos/oh_modules/`, `ohos/entry/oh_modules/`, `ohos/node_modules/`.
- Generated or machine-local files: `local.properties`, generated registrants,
  lock files produced by a local SDK, `.dart_tool/`, ephemeral Flutter folders.
- Local runtime state: `.trellis/.runtime/`, IDE system state.
- Secrets and signing material: `.env*` (except `.env.example`), `*.keystore`,
  `*.jks`, `*.p12`, `*.pfx`, `*.p7b`, `*.pem`, `*.key`, `*.cer`, `*.p7s`.

**Rule**: ignore entries cover generated output, dependencies, caches, runtime
state, machine-local overrides and secrets. Never add an ignore entry to hide
required source, an asset a user needs, or a durable Trellis record.

---

## Signing boundary

- Public builds from this repository are unsigned, or debug-signed with a
  throwaway key the workflow generates for itself. They are for smoke testing,
  not distribution.
- Production signing keys, Android keystores and HarmonyOS certificates /
  profiles are provisioned centrally by the credential owner in the private
  `qflistudio-release` repository. They are never copied into this checkout.
- A platform build profile in this repository must not contain local signing
  paths, store passwords or profile names. Production signing credentials are
  injected only in private `qflistudio-release` hosted jobs.
- Claiming signer equality requires verified signer fingerprints from real
  artefacts. Without fingerprints and a valid profile check, the item is still
  open.

---

## Repository history rules

- GitHub is the only remote.
- Code, workflow and configuration changes go through a pull request; every
  applicable check must succeed before merging.
- Documentation-only and Trellis-record changes may be pushed to `main`
  directly.
- Commit messages use Conventional Commits, English imperative mood, and carry
  no AI attribution.
- Imported history is preserved: migration merges never squash or rebase away
  original commit ancestry.
- Only `main` remains after completion; merged branches are deleted.

---

## Checklist before publishing a commit that touches this area

- [ ] Does `git status --porcelain --ignored` show anything other than build
      output, dependency trees and machine-local files?
- [ ] Did I grep the staged diff for credential-shaped strings without
      printing their values?
- [ ] Does the change avoid renaming package IDs, product registration or
      user-visible behaviour unless the task explicitly approves it?
- [ ] Are temporary files outside the repository, under
      `E:/MyNewProjects/Temp/<repo>-<purpose>-<YYYYMMDD>`?
- [ ] Does the workflow I edited trigger on `pull_request` as well as `main`?
