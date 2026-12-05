# Complete Pomodoro productivity app

## Goal

Turn Qfli Clock from a single timer into a local-first productivity app that makes starting a focus session, managing today's work, and reviewing progress equally easy.

## Background

Market review confirms a common baseline across Pomofocus, Forest, Focus To-Do, and TickTick: task-linked sessions, configurable focus cycles, reports, habits or streaks, sounds, reminders, and data portability. Qfli Clock should differentiate through a calm Material 3 workflow, no-account local ownership, and a reliable JSON backup path.

## Requirements

1. Provide a Material 3 bottom navigation with Home and Me destinations.
2. Home must show the active task, timer mode, timer controls, today's progress, and a manageable task list.
3. Me must show today's focus summary, goal progress, current streak, recent sessions, and a Settings entry.
4. Settings must support focus/short-break/long-break durations, daily focus goal, auto-start next phase, sound, vibration, theme mode, and restore defaults.
5. Settings must provide About information and JSON configuration export/import with schema validation and a user-visible result.
6. Persist settings, tasks, and completed session history locally across app restarts.
7. Keep core timer, task, and persistence behavior testable without network access or a user account.

## Constraints

- Use Flutter Material 3 and the existing project SDK/toolchain.
- Prefer local state and platform-neutral Flutter APIs; OHOS must keep the core UI and timer usable even where file plugins differ.
- Keep data owned by the user: exported JSON must contain settings, tasks, and session history in a documented versioned shape.

## Out Of Scope

- Account registration, cloud sync, social/group focus, paid subscriptions, and server APIs.
- System-level application blocking, background execution, push notifications, and external task integrations.
- A separate backend or a new visual design system.

## Acceptance Criteria

- [ ] The app has working Home and Me navigation destinations.
- [ ] Timer state survives navigation changes and completed sessions update task progress and statistics.
- [ ] Settings can be edited, restored, and persisted locally.
- [ ] Export creates a versioned JSON configuration and import rejects malformed or incompatible data without corrupting current state.
- [ ] About information is reachable from Settings.
- [ ] `flutter analyze` passes and Widget tests cover navigation, settings, task creation, timer controls, and import/export validation.

## Notes

- Keep `prd.md` focused on requirements, constraints, and acceptance criteria.
- Lightweight tasks can remain PRD-only.
- For complex tasks, add `design.md` for technical design and `implement.md` for execution planning before `task.py start`.
