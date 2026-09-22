# Design

## Architecture

- `AppController` is the single local application state owner. It extends `ChangeNotifier`, owns the timer, settings, tasks, and session history, and stays alive above the bottom navigation so a running timer is not discarded when changing tabs.
- `AppStorage` wraps `SharedPreferences` for the versioned local snapshot. `AppDataCodec` owns JSON encoding and validation so file transport is separate from state mutation.
- `AppShell` owns the selected bottom-navigation destination and renders Home and Me from the same controller.
- Settings owns user preferences and file actions; About is a focused read-only page/dialog.

## Data Flow

1. App startup loads the versioned local snapshot into `AppController`.
2. User actions mutate controller state, notify listeners, and schedule a local snapshot save.
3. A completed focus phase creates a session record, increments the selected task's completed estimate, and advances the focus cycle.
4. Export serializes the current snapshot to JSON and delegates file creation to the platform file picker.
5. Import reads a JSON file into a temporary validated model. Only after validation succeeds does the controller replace or merge state and persist it.

## Compatibility

- Core UI, timer, JSON codec, and local persistence are platform-neutral.
- File selection/export uses `file_picker`; if a platform does not expose a native save dialog, the app presents a clear failure message without changing stored data.
- No timer behavior depends on a platform notification or background service in this iteration.

## Risks

- A single-file implementation would make the expanded feature set hard to test, so the timer and model logic move into focused files before the new pages are added.
- Imported data can be malformed or from a future schema; validation must be strict and atomic.
