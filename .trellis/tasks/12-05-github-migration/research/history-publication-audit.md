# Historical publication audit

## Publication gate

**PASS for the explicitly reviewed historical text patterns; no matching credential evidence found.**

- Observed UTC: `2026-12-05T09:46:07.893153+00:00`.
- Snapshot HEAD: `2dce9942b1c5e72e346b3701fc42b74888c67313`; `17` commits reachable from all current refs.
- Original baseline: `04476485b06aafa1afeca589d8a9ed382f90ce2f`; **14 original commits** (not current `--all`).
- Read all **382 unique reachable blobs**: 349 text blobs (1780012 bytes), 33 binary blobs, 0 decoding failures.
- Credential-pattern candidates: **0**; recognized placeholder/expression field occurrences: 0.
- All blob contents were consumed to their exact Git-reported byte lengths. Binary classification uses Git-style NUL-in-first-8000-byte detection; no binary secret assurance is claimed.

## Exact candidate evidence (path / blob / field only)

No matching private-key headers, provider token shapes, credential-bearing URLs or nonplaceholder literal credential/signing-password fields in reachable historical text.

## Method and boundaries

- Read-only Git metadata/text commands: `git rev-parse HEAD`, `git rev-list --all`, `git rev-list 04476485b06aafa1afeca589d8a9ed382f90ce2f`, `git rev-list --objects --all`, `git ls-tree -rz -r <commit>`, `git cat-file --batch-check`, `git cat-file --batch`, and exact historical `ohos/build-profile.json5` blob reads. Python standard-library subprocess/regex only assembles this evidence; no external scanner, compiler, analyzer, test, package install or executable project check ran.
- Patterns inspected: PEM private-key headers; GitHub classic/fine-grained, OpenAI/Anthropic-style, Slack, AWS access-key-ID, Google API-key, GitLab and npm token shapes; URL user/password credentials; quoted literal password/API key/access token/client secret assignments. Empty literals, explicit examples and environment-expression placeholders are distinguished from candidates. Generic high-entropy strings and arbitrary encrypted/binary secrets are not certified by this pattern-bounded text review.
- All original `ohos/build-profile.json5` versions were additionally checked for nonempty `keyPassword`, `storePassword`, `certpath`, `storeFile` and `profile` fields; candidate metadata only is emitted.
- This gate covers the pinned reachable history, not uncommitted/staged/new worker changes. The root must inspect all final staged source and repeat the reachable-text gate when source commits or refs change before the first source push. Current local signing additions must be sanitized before staging; their original contents are intentionally not recorded or hashed here.
- No source edits, staging, commits, pushes, build/test/analyzer/dependency/SDK operations or artifact downloads by this worker. Only the two owned durable research files are writable.

## Original 14 commit identities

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
