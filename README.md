# Wakara

A sleep and wake-up app for Android and iOS, built for people who sleep through ordinary alarms.

Runs on Android 9 (API 28) and later, and iOS 26 and later. App ID: `xyz.cornerdigital.wakara`.

Plan, platform research and feature spec: see the Phase 1 document linked in the project thread.

## Status

Built so far (phases 4 to 7):

- App shell with the five tabs (Home, Sleep, Alarm, Insights, Profile), night and day themes.
- Alarm reliability screen that reads real permission and settings state and opens the right system screen.
- Device capability detection.
- **Alarms (Android):** create, edit, delete; weekday schedules; exact scheduling with `setAlarmClock`; restore after reboot, app update, clock and time-zone changes; 5-stage escalation (sound, alarm-volume ramp, vibration, torch, spoken message); full-screen ringing over the lock screen; snooze limits; backup alarms; maths and memory challenges before dismissal; "Test my alarm in 1 minute".
- **Alarms (iPhone, iOS 26+):** AlarmKit scheduling that rings through silent mode and Focus; backup alarms every 3 minutes that stop only when the challenge is completed in the app; in-app snooze. iPhone limits: system sound only, no app-controlled volume, torch or vibration while ringing, no snooze button on the lock screen yet.
- **Sleep sounds:** 10 looping sounds (white, pink and brown noise, rain, thunderstorm, ocean waves, wind, forest, fireplace, fan), mixed together with their own volumes and an overall volume; starting-point mixes and saved mixes; sleep timer with a gradual fade-out; stops automatically one minute before the next alarm and the moment an alarm rings; keeps playing with the screen off with lock-screen and notification controls; pauses if headphones are unplugged.
- **Wind down:** paced breathing (slow exhale, 4-7-8, box) with a breathing circle and haptic taps; guided relaxation, meditation and sleep stories read aloud by the phone's built-in voice.
- Tested shared logic: DST-safe alarm times, escalation planner, sleep debt and consistency, challenges.

**Not built yet:** camera, step, shake and voice challenges; wake-up check after dismissal; custom escalation profiles; custom sounds on iPhone; recorded (non-synthesised) sounds and human-narrated sessions; bedtime assistant and wind-down reminders; sleep monitoring; health integrations; insights screens; personalisation; accounts; subscriptions.

**Not yet verified on real phones:** everything native is compiled and unit-tested in CI, but the alarm and sleep sound behaviour still needs the manual checks in `docs/testing.md` on physical Android phones and iPhones.

## Layout

```
app/                      Flutter app (shared UI, state, logic, database)
  lib/core/               database, providers, router, theme, time maths
  lib/features/<tab>/     screens and domain logic per feature
  assets/sounds/          sleep sound loops (made by tools/generate_sleep_sounds.py)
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
| Regenerate the built-in alarm sounds | repo root: `python3 tools/generate_alarm_sounds.py` |

## Principles

- Essential alarm reliability is never behind a paywall.
- On-device processing first; raw bedroom audio never leaves the phone.
- No medical claims; estimates are always labelled as estimates.
- The app never claims an alarm is guaranteed where the OS does not allow it.
