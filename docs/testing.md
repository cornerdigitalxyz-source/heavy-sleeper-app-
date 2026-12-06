# Testing

## Automated (run on every push by CI)

- `packages/alarm_engine`: Dart API tests; Kotlin unit tests (`OemBatteryPolicy`).
- `app/test/core/alarm_rule_test.dart`: next ring time, weekday schedules, London spring-forward gap and fall-back overlap, time-zone travel.
- `app/test/features/escalation_test.dart`: profile validation, stage planning, iOS/Android adaptation, backup chain.
- `app/test/features/sleep_stats_test.dart`: sleep debt, consistency score across midnight, recommended bedtime.
- `app/test/features/app_shell_test.dart`: tab navigation, reliability summary, "Open settings" routing, theme setting saved.

## Manual check for the foundation build (real phone)

1. Install the debug APK from the CI run artifacts (`app-debug-apk`).
2. Open the app: the Home banner shows the alarm setup state.
3. Tap it. Each item shows OK / Check / Fix now.
4. Turn notifications off for the app in Android settings, return to the app: "Notifications" should change to "Fix now" without restarting.
5. Set the alarm volume to 0: "Alarm volume" changes to "Check".
6. Profile tab: the device chips match the phone (for example no torch on a phone without a flash).

The full reliability matrix (force close, reboot, Do Not Disturb, battery saver, time-zone and daylight-saving changes, Bluetooth and headphones) applies from the alarm-engine phase onward, when alarms actually ring.
