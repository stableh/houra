# Houra (macOS)

Houra is a menu bar-first macOS focus ritual app.

## MVP implemented

- Menu bar app with `MenuBarExtra` popover
- Session state machine (`idle`, `ready`, `running`, `paused`, `finished`)
- Countdown timer engine with start/pause/resume/end
- Always-on-top mini panel (`NSPanel`) with pause/resume/end controls
- Goal input, duration presets (25/45/60/90), optional custom stepper
- Settings persistence (`UserDefaults`)
- Unit tests for state machine and session flow

## Build

```bash
xcodebuild -project houra.xcodeproj -scheme houra -destination 'platform=macOS' build
```

## Test

```bash
xcodebuild -project houra.xcodeproj -scheme houra -destination 'platform=macOS' test -only-testing:houraTests
```

## Key folders

- `houra/AppRoot`: app entry and app delegate
- `houra/Session`: state machine, timer engine, session view model
- `houra/UI`: design system tokens, components, menu bar UI, mini panel UI
- `houra/Media`: sound effects
- `houra/Persistence`: settings store

## Known issues

- `houraTests` currently keep some test view-model instances retained intentionally to avoid a runtime deallocation crash in the current test runtime environment.
