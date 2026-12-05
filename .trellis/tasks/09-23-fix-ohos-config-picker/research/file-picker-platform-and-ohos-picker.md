# File Picker Platform Research

## Existing Flutter Dependency

The resolved `file_picker` 11.0.3 pubspec declares Android, iOS, web, macOS, Windows, and Linux implementations. It does not declare an OHOS platform implementation. The generated OHOS plugin registrant in this checkout consequently registers `path_provider_ohos` only.

## Local HarmonyOS SDK

The installed SDK declaration at `D:\ProgramFiles\Huawei\DevEco Studio\sdk\default\openharmony\ets\api\@ohos.file.picker.d.ts` provides `picker.DocumentViewPicker`:

- Construct with a `UIAbilityContext`.
- `save({ newFileNames, fileSuffixChoices })` returns an array of selected document URIs.
- `select({ fileSuffixFilters, maxSelectNumber })` returns an array of selected document URIs.
- The API is documented as supported from API version 9; the local declaration marks the capability as cross-platform since API 12.

The same SDK's `@ohos.file.fs.d.ts` provides open/read/write/close APIs for file I/O. Flutter's local OHOS embedding exports `FlutterPlugin`, `AbilityAware`, `MethodChannel`, and the corresponding binding interfaces. Existing plugin examples demonstrate registering a plugin through `flutterEngine.getPlugins()?.add(...)` and obtaining a UIAbility through `AbilityPluginBinding`.

## Contract

- Treat an empty selected-URI array as cancellation; verify behavior on device.
- Picker/file I/O exceptions are channel errors, not successful exports/imports.
- Only a successful user-selected save URI counts as an export.
- Only a selected document's contents are passed to the existing Dart codec; validation remains in `AppDataCodec`.
