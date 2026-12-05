# Design

## Behavior Gap

`file_picker` does not register an OHOS implementation. `AppController` catches `MissingPluginException` and delegates to `LocalJsonStore`, which places exports in app-private storage and reads imports from that hidden location. The UI then reports success without exposing a user-selected file.

## Change Boundary

- Add an OHOS Flutter plugin backed by `picker.DocumentViewPicker` for save/select and `fs` URI read/write.
- Route Dart config transport through a dedicated MethodChannel first; use `file_picker` only when that channel is unimplemented, preserving supported platforms.
- Remove config import/export methods from local stores but keep normal app-state persistence unchanged.
- Preserve codec validation and state mutation ordering; canceled or failed picker operations must not mutate state.
- Add focused tests for transport routing, cancellation, and failure handling where practical.

## Data Flow

Export: snapshot -> `AppDataCodec.encode` -> Dart MethodChannel -> OHOS `DocumentViewPicker.save` -> write selected URI -> return saved result.

Import: OHOS `DocumentViewPicker.select` -> read selected URI -> return JSON over MethodChannel -> codec validation -> replace/merge and persist.

## Explicitly Out Of Scope

- Changing local app persistence, config schema, settings layout, or non-OHOS picker behavior.
- Adding direct access to arbitrary user directories; the system picker grants access to the selected URI.

## Risks

- HarmonyOS returns a document URI, not necessarily a filesystem path; use SDK file APIs and close descriptors on all outcomes.
- Picker APIs require a UIAbility context, so the plugin must implement `AbilityAware` and handle a missing ability.
