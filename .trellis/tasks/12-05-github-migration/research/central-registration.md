# Central Zentick registration

The central owner completed registration through qflistudio-release PR #8.
Only apps.json and the development-document product row changed.

- Product: zentick; repository: azurekiln2333/azurekiln-zentick.
- OHOS bundle: com.azurekiln.zentick; profile secret: OHOS_PROFILE_ZENTICK.
- Work SHA: 83aa5a217830b68927325086e44daa57f8a67f3c.
- Merge SHA: 0c29e26fb968661526cd68c10f851092f51e08eb.
- PR Check 47508141960: three successful jobs, attempt 1.
- Main Check 47508503421: three successful jobs, attempt 1.
- Subsequent main observed by Pi B: 23a725216ba3739e212019a7237368e130e7263e,
  Check 47510627810 successful; Zentick registration remains present.

Source schema-1 manifest uses ci.yml, branch main, Android APK and both OHOS
HAP/APP globs. Source Android ID remains com.example.qfliclock. Central acquisition
requires exact resolved main SHA, completed success, non-PR event and attempt 1.

Owner-reported and names-only API evidence: zero of eleven required signing
secrets configured (Android four, OHOS five, product profile and RELEASE_GH_TOKEN).
No production signing dispatch occurred. Central Check uses fixtures, and does
not verify production fingerprints or product-profile compatibility. These
requirements remain open after source migration; no signing keys are copied.
