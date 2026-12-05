# Design: GitHub migration and signing

## Boundaries

The old checkout owns audited source until GitHub main passes cloud checks. GitHub then becomes the integration source and the destination is populated from it. Old Codex coordinates until new Codex acknowledges a durable handoff. A single task owns the final revision because source, CI, Trellis and migration evidence must converge on one SHA.

Expected edits: `.trellis/.gitignore` for requested identity tracking, portable rules in `AGENTS.md`, removal of local OHOS signing fields, `.github/workflows/`, `.github/release-artifacts.json`, development documentation and durable task/journal evidence. Existing user source edits are preserved. Ignore rules change only for established gaps. Shared signing registration requires the user's separate scope approval.

## Import and history

Create a standalone bootstrap repository at `E:/MyNewProjects/Temp/azurekiln-zentick-bootstrap-20261205`. Its main root contains only a unique migration document. Push this documentation-only main to establish a PR base.

After the publication audit, attach the requested GitHub origin to the old checkout and rename master to the migration branch. Commit audited existing changes in coherent groups. Merge bootstrap main with unrelated-history support, push and open the PR. Use a merge commit after green checks so all 14 original commit IDs remain ancestors. Do not squash/rebase the imported history.

## Preservation and verification

Record initial source hashes and explicitly account for essential untracked persistence/picker files. Preserve rawfile/buildinfo.json5 while excluding flutter_assets and native output. Keep required private machine data outside the public source and omit secret values from records. The current signing additions are uncommitted; no history rewrite is planned. Further prepublication inspection covers tracked text and historical path candidates.

## Hosted CI and centralized signing

Use pinned reference toolchains/actions after checking their dependencies. Hosted PR/main/manual workflows cover analyzer, existing tests and Android, web, Linux, Windows, macOS, unsigned iOS and unsigned OHOS. OHOS uses its own Flutter fork and regenerates the ignored plugin registrant. Artifacts carry stable names, checksums and source revision. All compilation/dependency setup stays on hosted runners.

Public packages are unsigned or ephemeral debug-signed. The release manifest specifies current Android identity com.example.qfliclock and OHOS identity com.azurekiln.zentick. Central OHOS signing requires both HAP and APP. The proposed private apps.json entry selects OHOS_PROFILE_ZENTICK while sharing the central certificate/key. Credential owner provisioning and a publish=none verification run establish formal signer equality. No secrets are copied into source.

## Final parity and rollback

After all main jobs succeed, old checkout tracks main and the new directory clones GitHub main. Compare GitHub API SHA, both HEAD/tree IDs, normalized tracked-file hashes, required previously untracked source, dirty status and original commit ancestry. Audit unique ignored data separately.

Preserve the old directory until source/data and ownership are secured. Before merge, rollback retains the unmerged branch and original source. After merge, use reviewed corrective commits rather than forced history replacement. A final evidence commit requires cloud checks and resynchronizing both clones again. Remove merged branches and recycle only task-owned temporary repositories after verification.
