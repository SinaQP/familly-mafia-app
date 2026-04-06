# Family Mafia (Flutter Migration)

Flutter migration of the original web-based Family Mafia card game.

## What Was Ported

- Home screen with background hero image and primary actions.
- Role info carousel with swipe, arrows, dots, and flip card behavior.
- Game setup flow (player count, city/mafia counts, independent toggle, role selection constraints).
- Card dealing flow with shuffled roles, per-player reveal gate, player-name entry, progress, and save.
- Final narrator/admin list with day/night phase toggle and night audio loop.
- Role catalog and assets ported from source project (`roles.json`, role images, background, rotate icon, night music).

## Tech Stack

- Flutter + Dart (null safety)
- Material 3
- `flutter_riverpod` for state management
- `go_router` for navigation
- `shared_preferences` for local game setup persistence
- `audioplayers` for phase music
- `flutter_svg` for rotate icon rendering

## Project Structure

- `lib/core`: router, theme, shared UI wrappers
- `lib/features/game/domain`: typed models/enums
- `lib/features/game/data`: role catalog + setup repository
- `lib/features/game/state`: Riverpod notifier/state
- `lib/features/game/presentation`: screens + widgets
- `assets`: copied images/audio/icons/data from source
- `android`: Android app configuration and Gradle setup

## Prerequisites

- Flutter SDK (stable) installed and available in `PATH`
- Android SDK + emulator/device

## Run

```bash
flutter pub get
flutter run
```

For Android APK:

```bash
flutter build apk
```

## Notes on Migration Differences

- Web `sessionStorage` behavior is implemented via `shared_preferences` for practical persistence on mobile.
- The web card flip was recreated with a Flutter 3D transform animation; visual details are close but not pixel-identical.
- Role descriptions/names are loaded from `assets/data/roles.json` generated from the original source data.

## Source Mapping

- Original source (read-only): `D:\Coding\family-mafia\familly-mafia`
- Flutter target project: `D:\Coding\family-mafia\familly-mafia-flutter`
