# Source migration and coordinator handoff

## Validated implementation snapshot

- Old checkout: `D:/MyOtherNewProj/qfliclock`.
- New independent GitHub clone: `E:/MyNewProjects/AppProjects/azurekiln-zentick`.
- Sole fetch/push remote: `https://github.com/azurekiln2333/azurekiln-zentick.git`.
- All three commit IDs: `33b78f96e7c1ecedaeecf8cf74b6b56a0c6b70e6`.
- All three tree IDs: `c2d7491c727e57c4385f481ce5dd58444c591943`.
- All 927 tracked workfiles in both clones matched their normalized Git blobs;
  indexes matched committed modes/blobs; both workspaces were clean.
- All 14 original commits remain ancestors. The original 47 changes are
  preserved; later changes concern migration policy, CI and durable evidence.
- PR #1: run 47516579886, attempt 1, eight successful jobs before merge.
- Main: run 47521262787, push, attempt 1, eight successful jobs and seven
  platform artifacts. See cloud-validation.md for immutable artifact metadata.

The final evidence commit adds documentation to this validated snapshot.
Before release of coordinator ownership it must have its own successful main
run, both clones must fast-forward to it, and the complete metadata/content
parity inspection must pass again. The last SHA/run/parity result is sent in
the final Herdr handoff and user report; this document does not recursively
commit its own SHA.

## Preservation and tracking

Trellis 0.6.17 and `.trellis/.developer` are tracked. At the snapshot there are
93 Trellis files, 53 Claude files, eight Codex files, eight Pi files and 46
`.agents` files. The seven durable picker-task files and the migration's
research/design/implementation/context records are retained. Runtime logs,
session pointers, caches, local overrides and build products stay ignored.

All 25 reachable commits at the snapshot were inspected for author/committer/
message attribution: no Claude/AI/Co-Authored-By/Generated-with attribution.
All 46 retained pre-existing changed paths match their preserved mode/blob;
the obsolete metadata location remains deleted. The new rawfile metadata is
89 canonical bytes; Windows CRLF checkout size is not a source-loss signal.

The four new-workspace Pi agents independently accepted tracking/history,
CI/central contract, source preservation and Git-store/topology evidence.
Their reports are read-only; stale queued-job observations were superseded by
the completed main run recorded above.

## Ownership and agent topology

New workspace `w8T` has one Codex (`p1`, gpt-6-astra ultra), four Pi (`p2`-`p5`,
newapi/gpt-6.1-sol, thinking max), and a dedicated Pi watchdog (`p8`,
newapi/deepseek-v4.1-flash, thinking max). Full handoff and bounded acceptance
assignments were dispatched through Herdr. The old coordinator retains final
evidence-commit ownership until its explicit release message; new agents must
not race those commits. Coordinator receipt/ownership is verified through an
explicit acknowledgment, not inferred from successful prompt submission.

Watchdog scripts/state live only in
`E:/MyNewProjects/Temp/azurekiln-zentick-migration-20261205/watchdog/`.
One supervisor per workspace observes actual stopped errors, preserves the
base task/progress, renews Pi sessions at 95 real user turns, and retains the
requested sol-to-flash concurrency fallback. Manual stops, completed tasks
and approvals are held. Recovery setup and dispatch are persisted separately.
Source and live heartbeat/ledger inspection are permitted; no simulated
failure or local test run was used to claim execution of every recovery path.

## Local data and residual repositories

- Linked worktrees: zero in both clones. Each has its own `.git/objects`,
  without alternates, commondir, shallow or partial-clone dependency.
- Both clones and GitHub have only main; no open PR remains.
- Bootstrap is a separate clean repository, moved to
  `E:/MyNewProjects/Temp/ARecyclerBin/azurekiln-zentick-bootstrap-20261205`.
  Its commit `5963c30a3f288efdadbdc0e32fdeac6c80c7e1f9` is an ancestor of main.
  It is not a linked worktree and is not a dependency of either checkout.
- Keep the restricted `private-local-config` archive outside the old checkout:
  27 hash-matched ignored local-state files plus the original signing config.
  See local-data-disposition.md. No keys were copied into either clone.
- Keep active watchdog runtime in place. Do not move the migration Temp root
  while supervisors use it. Recycle completed scratch reports separately.

## Old-directory deletion gate

The migration does not delete the old checkout. After the final SHA has passed
CI/parity and new Codex acknowledges ownership, its source has no remaining
Git-store dependency on the old directory. Before the user removes it, close
the old workspace's agents/shells and retire its supervisor, retain the private
archive, and verify that no subsequent source/local-state changes appeared.
An active old coordinator is a reason to keep the directory until that session
ends. The independent new checkout and its watchdog must remain available.

## Open production-signing requirement

Zentick is registered in private qflistudio-release through PR #8. Source
manifest schema 1 supplies Android APK and both OHOS HAP/APP. IDs remain
`com.example.qfliclock` and `com.azurekiln.zentick` respectively.

Names-only central secret inspection on December 5 returned zero of eleven
required credentials. No production signing dispatch or fingerprint/profile
verification occurred. The credential owner must provision and validate them;
public unsigned/debug artifacts do not establish equality with qflistudio-next
production certificates. Keep AC3 and this task open for that requirement.
