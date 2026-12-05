# Research: Empty remote import while preserving history

- Query: How can an empty GitHub repository receive the complete historical project through a green pull request while retaining original commits and ending with only main?
- Scope: internal Git migration design; no Git operations, builds, tests, installs, or source edits were executed by this researcher.
- Date: 2026-12-05

## Findings

### Evidence and boundaries

- The coordinator supplied these audited starting facts: the old checkout is `D:/MyOtherNewProj/qfliclock`, on `master`, with no remote and 41 pre-existing dirty entries; the target GitHub repository is empty; the new checkout directory is empty. The four Pi agents own direct verification of those facts and historical content.
- `E:/MyNewProjects/QFLIProjects/AGENTS.md:6` forbids local builds and tests; line 7 forbids dependency installation; line 11 assigns validation to GitHub Actions.
- `E:/MyNewProjects/QFLIProjects/AGENTS.md:34` requires code and workflow changes to go through a successful pull request, while documentation may go directly to main.
- `E:/MyNewProjects/QFLIProjects/AGENTS.md:36` requires main-only final branches, and line 37 requires successful workflows on the final main revision.
- `.trellis/workflow.md:466` requires approval to enter implementation. This research does not activate the task.
- `.trellis/spec/guides/cross-layer-thinking-guide.md` supplies the boundary-contract principle used here: establish the source, transformation, destination, and verification at each migration boundary.

### Recommended sequence

1. Finish the history, ignored-file, signing-material, and source-preservation audits before publishing any old commit. Record the original HEAD and the complete pre-existing dirty source inventory. Treat an approved branch push as publication of every reachable historical blob, not just the current tree.
2. In a new standalone bootstrap repository under `E:/MyNewProjects/Temp/azurekiln-zentick-bootstrap-20261205`, create a `main` root commit containing only a uniquely named migration document, such as `docs/migration-bootstrap.md`. Do not use a new orphan checkout inside the dirty old worktree. Push this documentation-only main to the empty GitHub repository and confirm main is the remote default branch. This establishes a legitimate PR base without publishing source directly to main.
3. In the old checkout, rename the active local branch from master to a migration branch. Keep all original commits and the working files intact. Add the requested GitHub remote after verifying both fetch and push URLs. Fetch the bootstrap main.
4. Apply only approved migration/tracking/CI/signing changes. Commit audited pre-existing source changes and the migration changes in coherent commits with explicit path staging. Inspect status before each commit. Do not stage artifacts, runtime state, machine overrides, or secrets. Use Conventional Commits without AI attribution.
5. Merge `origin/main` into the migration branch with `--allow-unrelated-histories` and an ordinary merge commit. The unique bootstrap document should avoid file conflicts. This connects the old project history to the bootstrap root and makes `origin/main` an ancestor of the PR head. Do not try to create the PR before this connection; unrelated histories do not provide a valid ordinary compare base.
6. Push the migration branch, open a PR to main, and let the new `pull_request` workflows validate the project entirely in GitHub Actions. Correct failures on the branch and push each coherent correction. Record every applicable final PR check and its run ID.
7. Merge the successful PR using a merge commit. Do not squash or rebase: original historical commit IDs must remain reachable from main. Record the GitHub merge revision, then wait for all applicable main workflows at that exact revision to succeed.
8. Fetch main into the old checkout, switch to a local tracking main, and remove the merged migration branch after confirming it is an ancestor of main. Pull/clone GitHub main into the empty new directory using GitHub as the sole remote. If the target becomes nonempty before this step, inspect and preserve it before choosing initialization commands.
9. Compare old HEAD, new HEAD, and the GitHub main SHA, plus both local tree IDs. Verify every old pre-import historical commit remains an ancestor of main. Verify required source and durable Trellis/configuration files are tracked and clean in both checkouts. Audit ignored/untracked unique data separately; equal Git trees do not prove the old directory contains nothing worth preserving.
10. Delete merged local/remote migration branches, verify no open PR remains, and verify only main remains in both clones. Move the standalone bootstrap repository into `E:/MyNewProjects/Temp/ARecyclerBin/` after validation. If actual Git worktrees are created, move them using `git worktree move`; do not delete their directories. The separate bootstrap repository is not a linked worktree.

### Required invariants

- The bootstrap commit has no old project history as a parent, so publishing it cannot publish historical project blobs.
- The migration branch retains the original history as ancestors and gains the bootstrap main as another ancestor.
- The PR merge uses merge semantics that preserve original commit identities.
- No history is pushed until the separate history audit approves every reachable object for publication.
- Old/new/GitHub comparison must use the same final SHA; a later Trellis journal commit changes the target and requires synchronization again.
- Any final report must distinguish tracked source parity from preservation of ignored local data and from runtime agent session state.

## Caveats / Not Found

- Preserving every old commit SHA and removing a secret or build artifact already present inside those commits are incompatible. Removing a historical blob requires rewriting the affected commits or starting a sanitized history. The coordinator must resolve any actual historical finding before the first source push; a deletion commit alone does not remove earlier blobs.
- The requirement not to publish current build products is compatible with preserving old history only if the historical audit finds no prohibited historical products or the user explicitly accepts a history strategy that changes commit identities.
- If historical commits carry Claude attribution, a request to report it is compatible with preserving history. A requirement to erase it from all historical commits would require history rewriting; new clean commit messages cannot change old messages.
- The coordinator's four Pi agents retain ownership of actual history, signing, source, and topology audits. This document does not certify those audits or source completeness.
- Git reference documentation for implementation follow-up: `git merge --allow-unrelated-histories`, `git merge-base --is-ancestor`, and GitHub pull-request merge methods. Web retrieval returned no content in this research session; no current external service behavior is claimed as independently verified here.
