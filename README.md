# Houra (macOS)

Menu bar-first focus ritual app for macOS.

[Korean README](README.ko.md)

## Why Houra

Houra is designed as a "start focus ritual," not a productivity dashboard.
You set one goal, pick a session mode, and enter a quiet always-on-top flow.

## Features

- Menu bar app (`MenuBarExtra`)
- Session state machine (`idle`, `ready`, `running`, `paused`, `finished`)
- Timer and stopwatch modes
- Always-on-top mini panel (`NSPanel`)
- Mini panel shape:
  - `Square`
  - `Wide` (enabled only when timer display is `Number`)
- Timer display styles:
  - `Number`
  - `Pomodoro` (filled circular progress)
  - `Both` (number + circular progress)
- Mini panel translucency controls:
  - Toggle on/off
  - Opacity slider (content + background)
- One-line session goal
- Editable duration presets (default: 25 / 45 / 60 / 90)
- Persistent settings via `UserDefaults`
- Completion animation with `.lottie`

## Screenshots

### Menu Popover (Session Setup)

![Menu popover settings](docs/images/menu-popover-settings.png)

### Mini Panel - Number Mode (Wide)

![Mini panel number wide](docs/images/mini-panel-number-wide.png)

### Mini Panel - Pomodoro Mode (Filled Circle)

![Mini panel pomodoro solid](docs/images/mini-panel-pomodoro-solid.png)

### Mini Panel - Both Mode (Number + Pomodoro)

![Mini panel pomodoro both](docs/images/mini-panel-pomodoro-both.png)

## Quick Start

### Requirements

- macOS
- Xcode 15+

### Build

```bash
xcodebuild -project houra.xcodeproj -scheme houra -destination 'platform=macOS' build
```

### Run

Open the project in Xcode and run the `houra` scheme.

### Test

```bash
xcodebuild -project houra.xcodeproj -scheme houra -destination 'platform=macOS' test -only-testing:houraTests
```

## Distribution (DMG)

### 1) Build DMG (unsigned / local)

```bash
./scripts/release_dmg.sh
```

Output:

- `dist/houra-Release.dmg`

### 2) Sign + notarize for public distribution

Prepare a keychain profile once:

```bash
./scripts/setup_notary_profile.sh \
  --profile "houra-notary" \
  --apple-id "you@example.com" \
  --team-id "ABCDE12345" \
  --password "app-specific-password"
```

Build, sign, notarize, and staple:

```bash
./scripts/release_dmg.sh \
  --sign-identity "Developer ID Application: Your Name (ABCDE12345)" \
  --notarize \
  --notary-profile "houra-notary"
```

## Usage

1. Open Houra from the menu bar.
2. Enter one goal and select Timer or Stopwatch.
3. Choose duration (or type a custom value for timer mode).
4. Press `Start`.
5. Use mini panel controls for `Pause/Resume` and `End`.

## Settings

| Option | Description |
|---|---|
| Auto show mini panel | Show mini panel automatically on session start |
| Start sound / End sound | Toggle start and end sounds |
| Mini panel shape | `Square`, `Wide` (`Wide` is `Number`-only) |
| Timer display | `Number`, `Pomodoro`, `Both` |
| Mini panel translucency | Toggle and adjust opacity for panel visuals |

## Design Direction

- Warm
- Quiet
- Focused
- Solid

## Tech Stack

- Swift
- SwiftUI
- AppKit (`NSPanel`, menu bar integration)
- Combine
- UserDefaults
- DotLottie (`.lottie` playback)

## Architecture

- MVVM + explicit session state machine
- `SessionViewModel` orchestrates session lifecycle and panel behavior
- Absolute-time timer calculation for stable countdown behavior

## Project Structure

- `houra/AppRoot`: app lifecycle and app delegate
- `houra/Session`: state machine, timer engine, session view model
- `houra/UI`: design tokens, components, menu UI, mini panel UI
- `houra/Persistence`: settings storage
- `houra/Media`: sound handling
- `houra/Resources`: app assets including Lottie files

## Roadmap

- Session history and analytics
- Global shortcuts (start/pause/toggle panel)
- Panel snap/auto-hide behaviors
- Richer end-of-session summary

## Contributing

Issues and PRs are welcome.

- Use `feature/*`, `fix/*`, `chore/*` branch naming.
- Keep commits focused and descriptive.
- Include screenshots for UI changes.
- Include test updates or reproduction notes for behavior changes.

## Known Limitations

- Network media playback is currently removed.
- Some system framework logs may appear at runtime even when app behavior is normal.

## License

Apache-2.0. See [LICENSE](LICENSE).
