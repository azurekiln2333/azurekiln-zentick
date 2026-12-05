# Audit and migrate Zentick to GitHub

## Goal

Preserve complete source and Trellis records, configure cloud CI and shared signing, verify three-way parity, and hand off Herdr agents.

## Initial background (before migration)

- Source: `D:/MyOtherNewProj/qfliclock`; initial HEAD `04476485b06aafa1afeca589d8a9ed382f90ce2f`, branch master, 14 commits, 879 tracked files, no remote, 41 pre-existing dirty entries.
- Destination: `E:/MyNewProjects/AppProjects/azurekiln-zentick`, currently empty. GitHub `azurekiln2333/azurekiln-zentick` is public and empty.
- `.trellis/.version:1` is tracked at 0.6.17. Claude/Codex/Pi integrations are tracked. `.trellis/.developer` is ignored by `.trellis/.gitignore:2`; the existing picker task contains untracked durable progress.
- Complete author/committer/message inspection of 14 commits found no Claude/Co-Authored-By/Generated with marker. Current OHOS passwords and signing paths are uncommitted; no such nonempty fields occur in the 14 historical build profiles.
- `ohos/build-profile.json5:3-30` needs local signing removed before public staging. Preserve the SDK target change and 89-byte rawfile/buildinfo.json5. Exclude the existing ignored 70.6 MB generated asset bundle.
- Registered worktrees currently contain only the original checkout. Initial targeted Temp/recycler inspection found no qfliclock/zentick directory.
- Both Herdr workspaces contain one Codex and four Pi; both Codex panes show gpt-6-astra ultra. All eight Pi were configured to newapi/gpt-6.1-sol, thinking max. Two deepseek-v4.1-flash watchdogs were started. Old workers recovered after provider HTTP 500 failures.

## Requirements

- R1: Preserve existing functionality, all required source/assets, all original history and durable Trellis records. Track the explicitly requested developer identity; keep runtime state ignored.
- R2: Adopt the QFLI rules in portable repository instructions. All tests, analyzers, builds, dependency/SDK installation and package generation run only in GitHub Actions. Never download artifacts into either checkout.
- R3: Publish no signing credentials, local overrides, runtime state, caches or build products. Preserve existing tracked source-side registrants and platform/package identities.
- R4: Use GitHub as sole remote. Source/workflow changes use a PR with all jobs successful before merge. Commit coherent changes separately with Conventional Commits and no AI attribution. Finish with main only and no open PR.
- R5: Match qflistudio-next public unsigned/debug builds and centralized private production signing. Formal certificate equality requires verified signer fingerprints and OHOS profile validation.
- R6: Finish and push old source first, then populate the new checkout from GitHub. Verify all three revisions, local tree/content hashes, original ancestry, essential previously untracked source, clean status and preservation of unique ignored data.
- R7: Hand off through Herdr to new Codex plus four Pi and a watchdog. Recover actual stopped errors and renew Pi sessions before 100 turns without bypassing user questions or interrupting healthy mutations.
- R8: Temporary files/repositories/worktrees stay in E:/MyNewProjects/Temp/<repository>-<purpose>-20261205. Move verified temporary repositories into ARecyclerBin; use git worktree move for linked worktrees. Report deletion readiness but do not delete the old directory.

## Acceptance Criteria

- [x] AC1 (R1/R3): All required existing source and durable progress, including .developer, Trellis 0.6.17 and Claude/Codex/Pi files, are committed without secrets/artifacts.
- [x] AC2 (R2/R4): Implementation PR and main passed all eight jobs (47516579886 / 47521262787). The final documentation revision also requires fresh exact-SHA cloud acceptance before handoff release. No forbidden local execution occurred.
- [ ] AC3 (R5): Artifact manifest and reviewed central product registration agree. Shared Android signer and OHOS certificate/profile verification succeed after owner credential provisioning; missing credentials remain an explicit open requirement.
- [x] AC4 (R6): Old HEAD = new HEAD = GitHub main at 33b78f96; both local trees and all 927 normalized tracked files agree, both workspaces are clean, all original commits remain reachable, and required ignored data is preserved. Repeat this gate after the final evidence commit.
- [ ] AC5 (R7/R8): New Codex acknowledges ownership, models/watchdogs are verified, residual worktrees are listed and deletion readiness is supported by evidence.
- [x] AC6 (R4): Both clones and GitHub retain only main and no PR remains. Final evidence synchronization is required again at the final documentation revision before handoff release.

Validated snapshot evidence and remaining handoff steps are in
`research/migration-handoff.md`. AC3 remains open for owner credentials and
production fingerprint/profile verification; the task is not archived as if
that requirement had passed.

## Scope boundary and decision for final review

No redesign, feature removal, package-ID rename, release publication, old-directory deletion or unrelated cleanup. The proposed shared change registers Zentick in private qflistudio-release/apps.json and expands its repos=all signing selection. The user's shared-component rule requires approval before that change. Central repository secret count is zero; the credential owner must provision shared keys/passwords and a Zentick-specific OHOS profile through the documented owner procedure. Source migration can finish independently; formal certificate parity stays open until verified.
