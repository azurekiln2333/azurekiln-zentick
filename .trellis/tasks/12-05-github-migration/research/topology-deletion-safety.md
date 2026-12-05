# Assignment D — migration topology and deletion safety

## Conclusion

**Do not delete or recycle `D:\MyOtherNewProj\qfliclock`.** It is the sole observed populated checkout and Git object store. The destination is empty, GitHub is empty, source changes are uncommitted, ignored-file disposition and hosted validation are unresolved, and both coordinator/research agent still run from the old directory. This assignment performed read-only research; no source/task edits, Git mutations, builds, tests, analysis tools, installs or build artifacts.

Observed 2026-12-05 08:43–08:49 UTC. Runtime verified `PI_PROVIDER=newapi`, `PI_MODEL=gpt-6.1-sol`, `PI_REASONING_LEVEL=max`. Report is temporary and outside both checkouts. After the Temp snapshot, this researcher created only the authorized report directory `E:\MyNewProjects\Temp\azurekiln-zentick-migration-20261205`; it contains this report, not a repository/worktree.

## Topology evidence

| Item | Observed result | Read-only command / evidence |
| --- | --- | --- |
| Old directory | Ordinary directory, not junction/symlink; Git primary worktree with local `.git` directory | `Get-Item -Force -LiteralPath 'D:\MyOtherNewProj\qfliclock'`; `git -C $old rev-parse --show-toplevel --absolute-git-dir --git-common-dir` |
| Old branch / commit | `master`; `04476485b06aafa1afeca589d8a9ed382f90ce2f` | `.git/HEAD:1`; `.git/refs/heads/master:1`; `git -C $old show -s --format='%H %T' HEAD` |
| Old HEAD tree | `002fddc47e2aa78fc5d49c84e249140635ad7ff7` | `git -C $old rev-parse 'HEAD^{tree}'` |
| Git history / index | 14 reachable commits; 879 tracked paths; sole ref `refs/heads/master`; 0 reflog-only commits observed | `git -C $old rev-list --count --all`; `git -C $old ls-files`; `git -C $old for-each-ref`; compare `reflog --all --format='%H'` with `rev-list --all` |
| Old remotes | None (no fetch/push URLs) | `git -C $old remote`; `git -C $old config --get-regexp '^remote\..*\.(url\|pushurl)$'` (no matches) |
| Registered worktrees | Only `D:/MyOtherNewProj/qfliclock`, HEAD above, `refs/heads/master` | `git -C $old worktree list --porcelain` |
| Git dependencies | Not shallow; no `.git/worktrees`, `commondir`, object alternates, submodules, stash ref or index lock found | `rev-parse --is-shallow-repository`; `Test-Path` for these exact metadata paths |
| Destination | `E:\MyNewProjects\AppProjects\azurekiln-zentick` exists, ordinary directory, **0 entries including hidden**; not a Git repository | `@(Get-ChildItem -LiteralPath $new -Force).Count`; `git -C $new rev-parse --show-toplevel --absolute-git-dir` => exit 128, `fatal: not a git repository (or any of the parent directories): .git` |
| GitHub | `azurekiln2333/azurekiln-zentick`: REST default branch setting `main`, size 0; GraphQL `isEmpty:true`, `defaultBranchRef:null`; branches `[]`; no advertised refs | `gh api repos/azurekiln2333/azurekiln-zentick --jq '{full_name,default_branch,size}'`; GraphQL below; `gh api 'repos/azurekiln2333/azurekiln-zentick/branches?per_page=100'`; `git ls-remote --symref https://github.com/azurekiln2333/azurekiln-zentick.git HEAD 'refs/heads/*' 'refs/tags/*'` (exit 0, no output) |
| Relevant residual Temp worktrees | No immediate child directory names matching `qfliclock` or `zentick` under `E:\MyNewProjects\Temp` or its `ARecyclerBin`; no registered linked worktrees | `Get-ChildItem -LiteralPath $root -Force -Directory \| Where-Object Name -Match '(?i)(qfliclock\|zentick)'` for those two roots; no unrelated repository contents inspected |

Empty remote detail: `main` is only the configured default name, not an existing branch/commit. GraphQL command used:

```powershell
gh api graphql -f 'query=query { repository(owner:"azurekiln2333", name:"azurekiln-zentick") { nameWithOwner isEmpty defaultBranchRef { name target { oid } } } }'
```

## Unique source and ignored-file preservation

- At the initial detailed snapshot: **31 tracked changes** (30 modified, 1 deleted), **23 nonignored untracked files**, no staged changes. At 08:49 UTC: still 31 tracked changes and **25** untracked files because the coordinator added migration `design.md` and `implement.md` concurrently. These are observations, not edits by this researcher.
- Inventory commands: `$env:GIT_OPTIONAL_LOCKS='0'`; `git -c core.fsmonitor=false -C $old status --porcelain=v1 --untracked-files=all`; `git -C $old diff --name-status`; `git -C $old diff --cached --name-status`; `git -C $old ls-files --others --exclude-standard`.
- Untracked durable records include `.trellis/spec/frontend/file-transport.md`, all seven picker-task files, and all migration task/research/planning files. Preserve them, not just HEAD. Task remains **planning** (`.trellis/tasks/12-05-github-migration/task.json:6`).
- Required untracked code is already imported by existing tracked modifications: `lib/services/app_controller.dart:9-10`; `lib/services/local_json_store.dart:1-3`; `ohos/entry/src/main/ets/entryability/EntryAbility.ets:4,10`. Copying/cloning current HEAD alone loses required application source.
- Preserve the existing deletion of `ohos/entry/src/main/resources/base/profile/buildinfo.json5` together with the untracked rawfile metadata; do not restore the deleted location accidentally.
- Targeted `git ls-files --others --ignored --exclude-standard` over `lib test web .github .agents .agent .codex .pi .trellis/spec .trellis/tasks .trellis/workspace` found **0 ignored files**. This is a path-scoped result, not a claim that all ignored directories contain nothing valuable.
- Source-like ignored exceptions requiring explicit disposition: Android wrappers/JAR and generated Android/iOS/OHOS registrants; `ohos/package.json`, `ohos/package-lock.json`, both OHOS package lockfiles; `.trellis/.developer`; local properties and runtime/session state. Ignore evidence: `android/.gitignore:1,4-7`; `ios/.gitignore:28`; `ohos/.gitignore:13-15`; `ohos/entry/.gitignore:7`; `.trellis/.gitignore:2,8`.
- `ohos/package.json:3` is a machine-local SDK `file:` dependency, not a portable registry declaration; preserve/reconcile privately or regenerate through hosted setup instead of blindly publishing/copying it. Source-side `ohos/oh-package.json5:1-13` is separate.
- Existing `.dart_tool`, root/platform build outputs, Gradle/Hvigor/module caches, rawfile Flutter assets, ephemeral files, IDE files and runtime state are not source parity. Require approved exclusion/private-preservation/regeneration decisions. OHOS ignored metadata enumeration emitted `Filename too long` and missing generated-target warnings under build/module caches (exit 0); **no complete cache byte inventory is claimed**.
- Signing publication finding is owned by the source/signing researchers: `research/source-preservation.md:11-13` identifies current uncommitted signing configuration requiring sanitization. Do not publish secret-bearing working files to achieve byte parity. No secret values were read into or reproduced by this report.

Byte-level SHA-256 anchors for the eight essential nonignored new source/metadata files (`Get-FileHash -Algorithm SHA256`; snapshot 08:46 UTC):

| Relative path | SHA-256 |
| --- | --- |
| `lib/services/config_file_transport.dart` | `B81892823A9C3E98A0C552C4697B556AE19F21DC610FBAB7A5B494DB2FFDF7EA` |
| `lib/services/local_json_store.dart` | `19BCE8F6ED7A62FF141B3AD52D033A68D097B4F2752452FBFED162075507280C` |
| `lib/services/local_json_store_io.dart` | `58BA07051946A195DB025CA27042626ADC36C8A2756AA3129A1EEABE16103E5E` |
| `lib/services/local_json_store_stub.dart` | `09078155EB0855465B529CE56C1F0F3DD3FF2502D69509C7C01D838391CF0F5F` |
| `lib/services/local_json_store_web.dart` | `268B7CAD4E0F267B298119F67BEB26182BB718EBE1D6AA34A45540057FDD4F1C` |
| `ohos/entry/src/main/ets/plugins/ConfigFilePickerPlugin.ets` | `E7A3BB4C03AE9C4DF17B6F349B756227CAFE7F9D2A829FC031F3739F540B252C` |
| `ohos/entry/src/main/resources/rawfile/buildinfo.json5` | `4BA1579A4DD3DD104ACCBDCE8EF36E158F9417FB88B8EB6493B62BC1AD3DB1E8` |
| `test/config_file_transport_test.dart` | `DD60C1BFB790C128A24274687E0F2B8B073997E971FCAAC025279E78234A3FBF` |

## Required final three-way parity evidence (future gate, not executed)

1. Agree a final GitHub main revision **R** after the last durable Trellis/evidence commit. Read `gh api repos/azurekiln2333/azurekiln-zentick/commits/main --jq '{commit:.sha,tree:.commit.tree.sha}'`. Require `git -C $old rev-parse HEAD` and `git -C $new rev-parse HEAD` both equal R; local `HEAD^{tree}` values must both equal the API tree. Record all three commit/tree IDs.
2. Preserve the original history: `git -C $new merge-base --is-ancestor 04476485b06aafa1afeca589d8a9ed382f90ce2f HEAD` must exit 0. As all 14 current commits are reachable from that sole branch HEAD, this retains their ancestry; retain the baseline `rev-list --all` set below and check every SHA if independently recording each original commit is required. Do not squash/rebase away the imported history.
3. In both checkouts require `git -c core.fsmonitor=false -C $repo status --porcelain=v1 --untracked-files=all` empty after approved source is tracked. Use `git -C $repo ls-files --stage` / tree entries for canonical blob and file-mode parity. Reconcile byte hashes for previously untracked source, explicit intentional migration changes and LF/CRLF normalization; equal HEADs alone do not prove working-file parity.
4. Separately inventory nonignored and ignored files against a per-path disposition (tracked portable source, preserved privately, hosted-regenerated output, approved disposable cache). No unexplained source/Trellis/local data may remain only in old. Exclude secrets from public manifests. No local generators/build tools are permitted.
5. Both clones must be independent Git stores, not linked worktrees borrowing old `.git` or `objects/info/alternates`; only GitHub fetch/push URLs; only final main branches. Read `worktree list --porcelain`, `rev-parse --absolute-git-dir --git-common-dir`, exact dependency metadata paths, `remote -v`, `remote get-url --all origin` and `remote get-url --push --all origin` (redact any credentials).
6. Read hosted PR/main checks at R and record run IDs/conclusions. Hand off all agents/shell cwd and durable task context to the new checkout. Obtain the owning coordinators' preservation decision before any old-workspace disposal. Temporary **linked** worktrees must be recycled using `git worktree move` only after validation/merge; the old directory is the **primary** worktree, not one of those movable linked worktrees.

Exact blockers now: no destination checkout or remote source copy; no final R/tree parity; 31 tracked changes and 25 untracked files not committed elsewhere; ignored/private/generated dispositions incomplete; signing sanitization gate pending; no hosted PR/main success at a final migration revision; active agents still use old cwd; no owning-coordinator old-directory disposal approval. Equal future Git trees will not resolve ignored/private data or ownership automatically.

Policy evidence: `E:\MyNewProjects\QFLIProjects\AGENTS.md:14,16` (GitHub-only URLs and owning-coordinator preservation); `:28-29` (Temp placement and recycle, do not independently delete); `:34,36-37` (PR green, main-only, latest main workflows success). Project `AGENTS.md:6-11` points to durable Trellis records.

Baseline 14 reachable commit IDs (read-only `git -C $old rev-list --all`):

```text
04476485b06aafa1afeca589d8a9ed382f90ce2f
e49dbce64ba63d79370135076317a9822a17c7b1
8c9af8c48d83ce833919c1638ec52870e66b1797
8f16063ad7c7dcf247d4a58a63490e6da1b73ce2
1ab4cdb5183e94278a373504cd520731e5e7b9bc
eb538f3003b3c3bea39938c366804445afd07da3
34c77a7a58774c865d021064260824e3db24f426
eae3a8907baf1c85832422d18080bd1eae97549b
e7bb3d9964f680dec1d9c6339b2f111947c1ad52
aeff7625e9e51ae97614287a0f6998f236e125be
4906524bc85dedd21508a5e7b3c08c273397ba09
0f1d918a9bee1741adee270e74fb2165b064f8ac
00a7e4de3c84e5e3e9ea52dcddcc80a8eb5b0e60
a21be7f99946cd673282c911bbd8f226ca004859
```

Scope limits: no unrelated Temp repository was opened, no arbitrary differently named/nested repository scan, no dangling-object integrity scan, no local static analysis. No new 429/provider disconnect was observed during this resumed research; the earlier 503/upstream-unavailable event is user-reported.
