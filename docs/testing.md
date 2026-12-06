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

## Alarm engine checks (real phones, before each release)

Use "Test my alarm in 1 minute" for quick runs, and a real alarm 2 minutes ahead for the rest.

| # | Scenario | Android expected | iPhone expected |
| --- | --- | --- | --- |
| 1 | Phone locked, screen off | Wakes screen, ringing screen over lock screen, escalates through stages | System alarm UI on lock screen |
| 2 | App force-closed | Still rings | Still rings |
| 3 | Do Not Disturb on (alarms allowed) | Rings | Rings (AlarmKit breaks through Focus) |
| 4 | Silent / vibrate mode | Rings on alarm stream | Rings |
| 5 | Reboot before ring time | Rings (restored on boot) | Rings |
| 6 | Change time zone before ring time | Rings at the same wall-clock time in the new zone | Same |
| 7 | Battery saver on | Rings | Rings |
| 8 | Headphones or Bluetooth speaker connected | Rings on speaker and headset | System routing |
| 9 | Snooze until none left | Snooze button disappears | Snooze offered in app only |
| 10 | Ignore the alarm | Backup alarms jump to the final stage; stops after 1 hour with a notification | Backup alarms every 3 minutes |
| 11 | Press Stop on iPhone lock screen without the challenge | n/a | Backups keep ringing until the challenge is done in the app |
| 12 | Turn off "Alarms & reminders" (Android) | Reliability screen shows "Fix now"; saving an alarm explains the problem | n/a |
| 13 | Two alarms 1 minute apart | Second takes over the ringing screen | Both ring |
| 14 | Delete an alarm while it rings | Ringing stops | Ringing stops |

Record results per device (brand, model, OS version) in the release notes.
