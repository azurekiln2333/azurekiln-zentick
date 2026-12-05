# Execution plan

## Phase gate

- [x] User consented to task creation and planning.
- [x] Initial Git, source, tracking, signing and topology research persisted.
- [x] PRD, design and ordered execution plan prepared.
- [x] User approved execution ("做啊。。。"); central owner accepted and completed the registration through PR #8.
- [x] Curated context manifests contain real spec/research entries.
- [x] Task started after approval; migration branch is feat/github-migration.

## Ordered implementation

1. Capture original revision/history and required source inventory. Inspect reachable history and staged content for secrets/artifacts without printing values. Preserve required ignored private data outside the checkout. Assign separate worker ownership.
2. Track .developer and durable progress, adopt portable cloud-only rules, sanitize local OHOS signing fields and preserve the SDK target change. Commit audited pre-existing source in explicit coherent groups; inspect git status before each commit.
3. Bootstrap documentation-only GitHub main in the allowed Temp directory. Configure old checkout's sole origin, preserve original history on a migration branch, connect bootstrap history and push completed changes.
4. Delegate hosted CI and artifact-contract implementation plus review. All analyzer/tests/builds/install commands execute only in Actions. Preserve existing platform and product behavior.
5. Open PR and inspect gh run list, gh run view --log-failed and gh pr checks. Fix migration CI failures and follow each push. Obtain user scope approval if a required fix changes shared product behavior beyond this plan.
6. After shared scope approval, coordinate with qflistudio-release owner and register Zentick through its reviewed PR. Credential owner provisions central secrets/profile. After source artifacts exist, verify signing with publish=none and record fingerprints/run IDs. Keep this acceptance item open while credentials are absent.
7. Merge migration PR only when all jobs succeed, with merge semantics. Follow all workflows at exact main SHA. Update old checkout to tracking main.
8. Clone/pull GitHub main into destination. Compare old/new/GitHub SHA, local tree and normalized tracked content, original ancestry, essential newly tracked files, Trellis integrations and clean states.
9. Commit/push durable final evidence. Require cloud success at that revision and resynchronize both clones. Verify main-only branches and zero open PRs.
10. Send full Herdr handoff to w8T:p1 and obtain ownership acknowledgment. Verify requested models, activate new watchdog and quiesce old workers. Inventory worktrees and recycle verified task-owned temporary repositories without deleting files.
11. Report per-criterion completion, immutable SHA/run IDs, parity, residual worktrees, credential blockers and whether old directory deletion is safe. Do not delete the directory.

## Verification and recovery

Local verification is restricted to source/text/metadata/hash/Git inspection: status, diff, ls-files, check-ignore, log, rev-list, show, hash-object, branch and worktree list. Task scripts manage planning metadata only. Read cloud runs/logs via gh without downloading artifacts. An older green run never satisfies a newer SHA.

Before first source push require no prohibited material in the staged tree or reachable history. Before merge require green PR checks and preserved source inventory. Before deletion readiness require necessary ignored data preservation and no dependent worktrees/agents.

Watchdogs recover actual stopped errors only. Planning/approval waits are intentional. Renew Pi at 95 user turns with complete assignment/progress. Three concurrency-limited restarts permit the user-requested deepseek fallback; distinguish HTTP500 service errors from concurrency limits.
