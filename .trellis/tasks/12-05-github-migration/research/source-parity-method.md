# Source preservation and final parity method

The preservation inventory passes at commit
`e09a574e73bcb2819a4e44317e58a6cf21ac9212`. Old/new/GitHub parity passed at
`33b78f96e7c1ecedaeecf8cf74b6b56a0c6b70e6`: tree
`c2d7491c727e57c4385f481ce5dd58444c591943`, all 927 tracked files,
clean indexes/workfiles, original 14 ancestors and independent Git stores.
After the last evidence commit, repeat the same gate at that revision.
This document grants no permission to delete the old directory.

## Immutable source evidence

`source-inventory.json` schema `zentick-source-inventory/2` records:

- Every one of the 879 tracked paths at original commit
  `04476485b06aafa1afeca589d8a9ed382f90ce2f`, including Git blob ID, mode and
  canonical byte size. Its tree is `002fddc47e2aa78fc5d49c84e249140635ad7ff7`.
- All 14 original commit IDs, each confirmed to be an ancestor of the
  preservation commit.
- The exact pre-existing change set: 30 modified tracked paths, one deleted
  tracked path and 16 expanded new paths. The original 41 status entries
  represented 31 tracked changes plus ten untracked file/directory entries.
- All 47 path-level changes with before/after tree metadata and disposition.
  Git rename detection renders 46 diff entries because the deleted profile
  `buildinfo.json5` and added rawfile `buildinfo.json5` are one R100 relocation.
  Both use blob `3a9faed980cf56b3f9e3039b75bb60a32aede2d8`, mode `100644`,
  and 89 canonical bytes.
- The remaining 848 original paths retain their original modes and blobs at
  the preservation commit. Twelve separately listed migration records explain
  the remainder of its 906 tracked paths: `879 - 1 + 16 + 12 = 906`.
- Eight initial raw-file SHA-256 anchors from
  `topology-deletion-safety.md:43`, observed at 08:46 UTC on December 5, 2026.
  Their current raw hashes still match; their Git-normalized blob IDs also
  equal the preserved blobs.

The explicit tracked-path list in `source-preservation.md:31` supplies 29
modified paths; its following paragraph adds the sanitized OHOS build profile
and the deleted metadata path. Its new-source list plus the seven picker-task
records and rawfile metadata supplies all 16 new paths. The set of path/status
pairs matches the preservation commit exactly, without rename detection.

The OHOS build profile is an intentional sanitization exception to raw
working-file preservation. The inventory contains only its original committed
and sanitized public blob metadata. The non-signing SDK target change is
preserved; secret-bearing private configuration is outside this inventory.

## Final three-way gate

1. Select revision `R` only after the last durable evidence commit is pushed.
   Read GitHub `commits/main` for both `.sha` and `.commit.tree.sha`; compare
   these with `git rev-parse HEAD` and `git rev-parse HEAD^{tree}` in both
   checkouts. All three commit IDs and all three tree IDs must agree.
2. In both clones, compare `git ls-files --stage` against the selected committed
   tree's path/mode/blob entries and require an empty
   `git status --porcelain=v1 --untracked-files=all`. Hash each tracked working
   file with `git hash-object --path=<path> -- <path>` without `-w` and compare
   it with its index blob. This checks the actual working content after Git's
   clean/EOL rules; equal HEADs alone are insufficient. The current
   `.gitattributes` adds a journal merge driver and explicit LF checkout for
   workflow YAML and CI shell scripts; it defines no custom content filter.
3. Confirm all 14 recorded original commits remain ancestors of `R`. Compare
   the 879 original entries and all 47 preserved changes with `R`. Account for
   any later intentional difference using its reviewed migration/CI commit;
   final policy changes must not be mistaken for unexplained source loss.
   Confirm every essential new source file remains tracked and the metadata
   relocation is retained.
4. Compare all tracked paths in both checkouts, including the final inventory,
   Trellis identity/version/tasks/specs/journals and Claude/Codex/Pi integration
   files. Require no unexplained missing path, untracked source or ignored
   durable record. Raw SHA-256 differences caused solely by approved checkout
   line-ending conversion are resolved using canonical Git blob equality;
   binary/source-asset byte differences require explicit explanation.
5. Record hosted PR/main workflow results for the exact revision being claimed.
   No build, test, analyzer, dependency/SDK installation or artifact download
   belongs in either local checkout.
6. Separately verify independent Git object stores, GitHub-only remotes,
   main-only branches, no open PR, and registered/residual worktrees. Account
   for unique ignored/private data and complete the Herdr ownership handoff.
   These checks are outside canonical source equality and remain required
   before reporting deletion readiness.

## Inspection scope

This inventory was assembled through read-only Git trees/history, existing
research text and file hashes. It performed no Git mutations or executable
project validation. Only this method document and `source-inventory.json`
were written. No private backup or credential values were read or copied.

The historical credential-pattern report remains a separate bounded audit of
its pinned snapshot. The source inventory does not extend that audit's scope
or certify later content, generated artifacts or arbitrary binary secrets.
