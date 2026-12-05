# Fix HarmonyOS configuration picker

## Goal

Implement system document picker import/export on HarmonyOS and remove private app-directory fallback.

## Requirements

1. HarmonyOS configuration export must open the system document save picker and write the JSON to the user-selected URI.
2. HarmonyOS configuration import must open the system document picker, read the selected JSON document, and pass its contents through the existing codec validation before changing application state.
3. Canceling either picker must leave application state unchanged and be reported as cancellation, not success.
4. No platform may silently substitute an app-private file for an explicitly requested export or import.
5. Android, iOS, desktop, and web must continue using their existing `file_picker` implementations.
6. Picker and file I/O errors must reach the existing settings error UI.

## Acceptance Criteria

- [x] HarmonyOS export invokes the native `DocumentViewPicker` save dialog with a JSON filename/filter and writes the encoded snapshot to the selected URI.
- [x] HarmonyOS import invokes the native document picker with a JSON filter and returns the selected file contents.
- [x] Cancellation is distinguishable from an I/O/plugin failure; neither changes saved app data.
- [x] There is no fallback that writes/reads config under the application documents/preferences directory.
- [x] Existing platform file picker paths remain intact on platforms where `file_picker` is registered.
- [x] Flutter analysis and tests pass; the OHOS module builds if the installed toolchain permits it.

## Verification Note

- `flutter test`, `flutter analyze`, and `flutter build hap` pass.
- Native picker UI interaction was not exercised on the connected device in this task.

## Notes

- Keep `prd.md` focused on requirements, constraints, and acceptance criteria.
- Lightweight tasks can remain PRD-only.
- For complex tasks, add `design.md` for technical design and `implement.md` for execution planning before `task.py start`.
