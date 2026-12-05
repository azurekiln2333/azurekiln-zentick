<!-- TRELLIS:START -->
# Trellis Instructions

These instructions are for AI assistants working in this project.

This project is managed by Trellis. The working knowledge you need lives under `.trellis/`:

- `.trellis/workflow.md` — development phases, when to create tasks, skill routing
- `.trellis/spec/` — package- and layer-scoped coding guidelines (read before writing code in a given layer)
- `.trellis/workspace/` — per-developer journals and session traces
- `.trellis/tasks/` — active and archived tasks (PRDs, research, jsonl context)

If a Trellis command is available on your platform (e.g. `/trellis:finish-work`, `/trellis:continue`), prefer it over manual steps. Not every platform exposes every command.

If you're using Codex or another agent-capable tool, additional project-scoped helpers may live in:
- `.agents/skills/` — reusable Trellis skills
- `.codex/agents/` — optional custom subagents

Managed by Trellis. Edits outside this block are preserved; edits inside may be overwritten by a future `trellis update`.

<!-- TRELLIS:END -->

# Zentick repository rules

These rules apply to every agent and every contributor working in this
repository. They are committed here so that a fresh clone on any machine
carries them; the user's workspace copy under `E:/MyNewProjects/QFLIProjects`
is a convenience duplicate, not a substitute.

## Verification runs on GitHub Actions only

- Do not run local builds, tests, analyzers, benchmarks, emulators or native
  compilation.
- Do not run dependency, SDK or toolchain installation or restore.
- Do not run `flutter`, `dart`, `gradle`, `cmake`, `ninja`, `xcodebuild`,
  `hvigor`, `pub`, `npm`, `ohpm` or package-manager commands that produce
  output.
- Do not download build artifacts, installers, SDKs or build caches into this
  checkout.
- Reading and editing source, and inspecting Git metadata and text, is allowed
  and expected. Validation happens by pushing a branch and reading the GitHub
  Actions results.
- An older green run never covers a newer commit. Always quote the commit SHA
  together with the run ID.

## Repository content

- Commit only source, source-referenced assets, platform project skeletons,
  workflows and Trellis durable records (tasks, specs, research, journals,
  project instructions).
- Never commit build output, dependency trees, caches, logs, downloaded
  packages, machine-local SDK pointers or secrets.
- `.gitignore` and `.trellis/.gitignore` define the boundary. Ignore generated
  output, dependencies, caches, runtime state, machine-local overrides and
  secrets; never hide required source, a user-facing asset or a durable
  Trellis record.
- Temporary files, scratch repositories and worktrees belong outside the
  checkout at `E:/MyNewProjects/Temp/<repository>-<purpose>-<YYYYMMDD>`. Do not
  leave scratch files inside the repository or its parent workspace.

## Signing

- No signing keys, keystores, certificates or profiles live in this
  repository.
- Public CI produces unsigned or throwaway debug-signed artefacts for smoke
  testing only.
- Formal production signing is performed centrally by the private
  `qflistudio-release` repository. Claiming signer equality requires verified
  fingerprints from real artefacts.
- Platform build profiles committed here must not contain local signing paths,
  passwords or profile names.

## Git and review workflow

- GitHub is the only remote; do not add mirror remotes.
- Code, workflow and configuration changes go to a branch, then a pull request.
  Every applicable check must succeed before merging into `main`.
- Documentation-only and Trellis-record-only changes may be pushed to `main`
  directly.
- Every workflow that builds or tests must trigger on `pull_request`, so pull
  requests actually exercise it.
- Follow each push until CI is green before reporting the change as done.
- Commit coherent changes separately with Conventional Commits in English
  imperative mood. Never add AI attribution (`Co-Authored-By`, "Generated
  with", or similar).
- Keep only `main`. After a branch is merged, delete both the local and remote
  branch and move its worktree into `E:/MyNewProjects/Temp/ARecyclerBin/`.
- Do not delete files, old source workspaces or shared tooling on your own
  initiative; report readiness and let the user decide.
- Preserve another agent's work. Coordinate ownership and handoff through
  Herdr.
- Read CI state with `gh run list`, `gh run view --log-failed` and
  `gh pr checks`.

## Documentation split

- `README.md` is for users: features and quick start, in English.
  Simplified and Traditional Chinese versions live under `docs/`.
- Build, test, CI, signing and acceptance records go into
  `docs/development.md`.
- The signing and hosted-only boundaries are summarized for reviewers in
  `.trellis/spec/guides/cloud-migration.md`.

## Communication

- Lead with the conclusion, then the evidence (file:line, command output, SHA,
  run ID). No hedging.
- User-facing text states facts and data ranges directly, for example
  "statistics start from {date}".
