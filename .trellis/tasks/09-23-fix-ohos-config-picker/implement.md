# Implementation Plan

1. Add a focused Dart file-transport service using a dedicated MethodChannel, with `file_picker` fallback only when the channel is unimplemented.
2. Implement and register an OHOS plugin that calls `DocumentViewPicker.save/select`, writes/reads selected URIs, and distinguishes cancellation from failure.
3. Remove export/import-to-app-directory methods and controller fallbacks while leaving ordinary local persistence intact.
4. Add focused tests for transport routing and cancellation/failure semantics; inspect Settings result messaging.
5. Run focused Flutter tests, `flutter analyze`, OHOS build/type checks as available, and `git diff --check`.
