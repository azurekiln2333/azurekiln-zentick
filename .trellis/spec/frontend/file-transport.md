# Configuration File Transport

## Scope / Trigger

Configuration import/export crosses Flutter controller, Dart transport, platform picker, and codec boundaries. User-requested file operations must remain visible and addressable by the user; application-private storage is only for ordinary persistence.

## Signatures

- Dart: `ConfigFileTransport.exportConfig(String source) -> Future<String?>`.
- Dart: `ConfigFileTransport.importConfig() -> Future<String?>`.
- OHOS MethodChannel: `qfliclock/config_file` with `exportConfig(String json)` and `importConfig()` methods.
- Native export returns the selected document URI or `null` on cancellation. Native import returns document contents or `null` on cancellation.

## Contracts

- OHOS uses `picker.DocumentViewPicker` from the UIAbility context and `fs` APIs on the returned document URI.
- Other platforms use `file_picker` when the OHOS channel is not implemented.
- `MissingPluginException` may select the platform file-picker fallback only; it must never route user file operations to `LocalJsonStore` or `SharedPreferences`.
- `AppDataCodec.decode` validates imported contents before `AppController` mutates or persists app state.

## Validation & Error Matrix

| Condition | Result |
|---|---|
| Picker returns no URI / user cancels | Return `null`; do not mutate state or report success |
| Picker succeeds and file I/O succeeds | Return selected URI for export or JSON contents for import |
| Native picker/file I/O fails | Propagate a channel error to the Settings error UI; do not retry in private storage |
| Native channel is absent on another platform | Use `file_picker` |
| Imported JSON fails codec validation | Throw before state replacement/merge or persistence |

## Good / Base / Bad Cases

- Good: export opens the system save dialog and writes only to its selected URI.
- Base: import cancellation returns `null` and leaves the current snapshot unchanged.
- Bad: treating a missing picker plugin as permission to save under the app documents directory and showing a success message.

## Tests Required

- Verify native export/import channel results are returned unchanged.
- Verify an absent native channel invokes `file_picker` on supported platforms.
- Verify cancellation returns `null` without invoking fallback.
- Verify picker errors propagate instead of invoking private storage.
- Verify invalid imported JSON is rejected before controller state changes.

## Wrong vs Correct

Wrong: catch `MissingPluginException` and write the export beside the private persistence file.

Correct: use the native system document picker on OHOS, `file_picker` on its supported platforms, and report unsupported transport as an error.
