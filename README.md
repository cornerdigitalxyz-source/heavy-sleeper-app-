# Heavy Sleeper

A sleep and wake-up app for Android and iOS, built for people who sleep through ordinary alarms.

Plan, platform research and feature spec: see the Phase 1 document linked in the project thread.

## Status

This is the **foundation build** (phases 4 and 5). What works today:

- App shell with the five tabs (Home, Sleep, Alarm, Insights, Profile), night and day themes.
- Alarm reliability screen: reads the real permission and settings state on Android and iOS and opens the right system screen to fix each item.
- Device capability detection (torch, vibration, motion, step counter, microphone, proximity, light sensor, AlarmKit).
- Local database (Drift / SQLite) with the full schema from the plan; settings are stored there.
- Tested shared logic: DST-safe alarm times, the 5-stage escalation planner, the iOS backup-alarm chain, sleep debt and consistency.

**Not built yet** (the app labels these as "Not built yet"): creating and ringing alarms, wake-up challenges, sleep sounds, sleep monitoring, health integrations, insights screens, personalisation, accounts, subscriptions.

## Layout

```
app/                      Flutter app (shared UI, state, logic, database)
  lib/core/               database, providers, router, theme, time maths
  lib/features/<tab>/     screens and domain logic per feature
  test/                   unit and widget tests
packages/alarm_engine/    Flutter plugin: native Kotlin (Android) and Swift (iOS)
  pigeon/messages.dart    typed Dart <-> native interface (source of truth)
.github/workflows/ci.yml  analyze, test, Android APK, iOS build (unsigned)
```

## Getting started (Windows)

1. Install [Flutter](https://docs.flutter.dev/get-started/install/windows/mobile) (stable channel) and Android Studio.
2. `cd app && flutter pub get`
3. Plug in an Android phone with USB debugging on, then `flutter run`.

iOS builds need macOS. The CI workflow builds iOS on a GitHub-hosted Mac; installing on an iPhone needs an Apple Developer account and TestFlight (set up in a later phase).

## Common tasks

| Task | Command (run in `app/` unless noted) |
| --- | --- |
| Run tests | `flutter test` |
| Regenerate database code after editing `database.dart` | `dart run build_runner build --delete-conflicting-outputs` |
| Regenerate the native bridge after editing `pigeon/messages.dart` | in `packages/alarm_engine/`: `dart run pigeon --input pigeon/messages.dart` |

## Principles

- Essential alarm reliability is never behind a paywall.
- On-device processing first; raw bedroom audio never leaves the phone.
- No medical claims; estimates are always labelled as estimates.
- The app never claims an alarm is guaranteed where the OS does not allow it.
