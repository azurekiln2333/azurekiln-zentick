# Research: Shared signing and cloud CI

- Query: Match qflistudio-next signing policy and provide a cloud-only CI plan for Zentick migration.
- Scope: Local source/configuration inspection and read-only GitHub API metadata.
- Date: 2026-12-05

## Findings

### Governing policy and source capabilities

- `E:/MyNewProjects/QFLIProjects/AGENTS.md:6` prohibits local builds, tests, dependency installation, and generated outputs. Source reading/editing, metadata/hash inspection, Git operations, and cloud log inspection remain the applicable workflow.
- The same policy at line 33 requires production signing in private `qflistudio-release`; public source CI produces unsigned or debug-signed packages. Line 35 requires PR triggers. Preserve this policy in the migrated repository's AGENTS.md.
- `pubspec.yaml:19` declares app version `1.0.0+1`; line 22 requires Dart `^3.11.5`. This is independent of Trellis `0.6.17`.
- `.metadata:15` onward records Android, iOS, Linux, macOS, web, Windows, and OHOS project platforms. Do not remove any platform during migration.
- `android/app/build.gradle.kts:24` has Android application ID `com.example.qfliclock`; line 37 uses the debug signing configuration for release builds. Keep the ID unchanged because renaming package identities is outside the migration scope.
- `ohos/AppScope/app.json5:3` has OHOS bundle name `com.azurekiln.zentick`. `ohos/build-profile.json5:35` has compatibility SDK 5.1.0(18), with target SDK 26.0.0 at line 37.
- `ohos/build-profile.json5:3` currently contains uncommitted local signing configuration with absolute key/certificate/profile paths and password fields. Remove that configuration from the public source version before staging. No credential values belong in evidence or logs.
- Root reports a completed check of all 14 reachable commits: no nonempty signing path/password fields in historical versions of this profile. Therefore this file requires sanitizing the working tree, not rewriting history.
- `.trellis/spec/frontend/file-transport.md:17` requires the OHOS channel plus existing file-picker fallback on other supported platforms. Cloud validation must preserve the existing tests and picker behavior.

### What matching qflistudio-next actually means

- Reference workflow: `E:/MyNewProjects/QFLIProjects/qflistudio-next/.github/workflows/app-installers.yml`.
- Lines 8-49 configure push, PR, and manual triggers; lines 60-65 use contents-read permissions and concurrency cancellation.
- Lines 75-79 pin OHOS tools `26.0.0.821`, API 26, Flutter OHOS `3.41.10-ohos-1.0.1` at `adaf911c35c9136a7d18fc424d714c9ec7724e60`, and Node `24.14.1`.
- Line 84 pins upstream Flutter `3.50.0`. These are the reference project's checked-in values; they are not a claim about the latest upstream releases.
- Lines 100-115 enforce GitHub-hosted execution.
- Android job at line 1671 produces debug-signed release APKs; lines 1729-1751 generate a temporary CI debug key. OHOS job at line 2010 produces unsigned HAPs, stripping local signing at line 2228. iOS uses `--no-codesign` at line 1373. Production certificates are not copied into the source repository.
- Reference setup actions have project/core dependencies. Do not copy the 2,600-line application workflow wholesale into this independent app. Reuse only portable toolchain setup after inspecting its dependencies.

### Central signing contract and current remote state

- GitHub API confirms `azurekiln2333/qflistudio-release` is private; current main SHA observed: `16ea5978f7c62515be9dbe528021efb7e7318f77`.
- Remote `apps.json` blob `c414f88439e63b0f70a813a5337df1542254c2b6` contains 12 QFLI products and no Zentick entry. Remote signing workflow blob: `b0a1b7060f14cbdd47c2f744fa3a34c4ebf85e5f`.
- `gh api repos/azurekiln2333/qflistudio-release/actions/secrets --jq .total_count` returned `0`. The environments list returned no environments. `sign-release.yml` run count returned `0`. Production signing is not currently demonstrated.
- The latest observed central Check run `47395108176` passed at the SHA above. That validates central code, not a production signing identity.
- `qflistudio-release/docs/development.md:26` requires each source repository's `.github/release-artifacts.json`. It resolves a branch to one immutable source SHA and accepts only successful non-PR workflow runs at that exact SHA, attempt 1, with verified artifact digests and sizes.
- `qflistudio-release/scripts/release.py:171` defines manifest schema 1, a pinned `branch`, and mandatory `android` fields `workflow`, `artifact`, `files`, `applicationId`.
- Lines 204-227 require `ohos.workflow`, `artifact`, `bundleName`, `hap`, and `app` whenever the product registry has a profile secret. Both HAP and APP are required; a HAP-only workflow is insufficient for this central contract.
- `qflistudio-release/apps.json:5` maps Next to `OHOS_PROFILE_STUDIO`; its profile is application-specific. Zentick must use its own bundle-compatible profile while sharing the central signing certificate/key.
- `qflistudio-release/docs/development.md:32` identifies the credential owner's existing Android JKS, OHOS P12, release certificate, and product profiles under the external keystore directory. They must remain outside source and temporary workspaces.
- Required secret names are `RELEASE_GH_TOKEN`, `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`, `OHOS_P12_BASE64`, `OHOS_CERT_BASE64`, `OHOS_KEYSTORE_PASSWORD`, `OHOS_KEY_ALIAS`, `OHOS_KEY_PASSWORD`, and a product-specific profile secret such as `OHOS_PROFILE_ZENTICK`.
- The credential uploader documented at `qflistudio-release/docs/development.md:48` is for the credential owner, not an agent session. It must not be run by this migration agent. Passwords cannot be recovered from GitHub secret metadata.
- Formal acceptance requires Android current-signer SHA-256 equality with the shared central keystore and successful OHOS signature/profile verification; `docs/development.md:100` and line 129 define those checks. Merely referencing the same certificate path or matching a configuration does not prove acceptance.

### Concrete source CI plan

1. Add an app workflow on `pull_request` to main, push to main, and manual dispatch. Pin actions and toolchains. Use GitHub-hosted OS runners, contents-read permissions, concurrency cancellation, bounded job timeouts, and artifact upload with missing-files failure.
2. Run Flutter dependency resolution, analyzer, and the existing tests in a Linux verification job. These commands execute only in Actions. Do not regenerate source locally.
3. Build the existing platforms in parallel after verification: Android release APKs on Linux with ephemeral debug signing; web on Linux; Linux desktop on Linux with required system packages installed in the runner; Windows on Windows; macOS and unsigned iOS on macOS. Preserve all product IDs and UI behavior.
4. Build OHOS on a Linux hosted runner with the separately pinned reference OHOS Flutter/toolchain. Keep the checked-in build profile unsigned. Produce an unsigned HAP and APP, retaining the existing native picker plugin.
5. Upload stable artifact names and source/version/toolchain/signing-state metadata plus checksums. Keep every generated package, cache, and SDK in Actions. Do not download artifacts into either old or new work directory.
6. Add a `.github/release-artifacts.json` pointing to the actual workflow/artifact names, Android ID `com.example.qfliclock`, and OHOS bundle `com.azurekiln.zentick`; include both HAP and APP patterns. This prepares the public source contract without inserting production credentials.
7. Verify PR jobs, merge only after all succeed, then require all main jobs at the final source SHA to succeed. Inspect runs/logs with `gh`; do not use local build/test substitutes.

### Cross-repository activation required for formal shared signing

- A small reviewed change in private `qflistudio-release/apps.json` must register `zentick`, source repo `azurekiln2333/azurekiln-zentick`, bundle `com.azurekiln.zentick`, and `OHOS_PROFILE_ZENTICK`. This also changes the central workflow's `repos=all` selection and therefore belongs in an explicit coordinated cross-repository approval/handoff.
- The credential owner must provision the central signing secrets and ensure `RELEASE_GH_TOKEN` can access the new source repository. The GitHub API currently shows zero central repository secrets.
- After source main cloud artifacts are ready, a manual central signing dispatch with `repos=zentick`, matching version, branch main, and `publish=none` can verify the certificate and profile without publishing a release. Root should coordinate that with the central repository owner; this research made no shared-repository changes.
- Until those checks pass, report source CI and migration as separate from production certificate verification. Do not label unsigned/debug artifacts as production signed.

## External References

- Primary evidence: checked-in reference workflow and central source/docs at the file anchors above, plus authenticated GitHub metadata from the repositories named above.
- Official documentation endpoints consulted: `https://docs.github.com/en/actions/writing-workflows/workflow-syntax-for-github-actions` and Flutter deployment documentation search. The web tool returned no content in this child session; no new syntax or latest-version claim is based on those empty results.

## Related Specs

- `.trellis/workflow.md`: planning-before-implementation and durable evidence.
- `.trellis/spec/frontend/file-transport.md`: preserve cross-platform import/export behavior.
- `.trellis/spec/frontend/quality-guidelines.md` is a placeholder and supplies no project-specific validation command.

## Caveats / Not Found

- Target repository has zero workflows before this migration.
- No source workflow was added, no central registry was modified, and no local build, test, analyzer, dependency installation, or Git mutation was performed by this researcher.
- Platform feasibility above is based on checked-in platform projects and the reference toolchain. Actual compatibility is to be established by the required hosted PR jobs.
- The local reference Next checkout had no `.github/release-artifacts.json` at inspection; central documentation explicitly describes its production requirement. Do not infer readiness from historical acquisition fixtures.
