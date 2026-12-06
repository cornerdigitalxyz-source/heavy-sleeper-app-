import 'package:alarm_engine/alarm_engine.dart';

/// Plain-language text for each reliability check.
class CheckCopy {
  const CheckCopy({required this.title, required this.why, required this.fix});

  final String title;

  /// Why this matters for waking up.
  final String why;

  /// What to do when it is not OK.
  final String fix;
}

const _copy = <String, CheckCopy>{
  // Android
  'exact_alarm': CheckCopy(
    title: 'Alarms & reminders permission',
    why: 'Lets Android ring the alarm at the exact minute.',
    fix: 'Turn on "Allow setting alarms and reminders" for this app.',
  ),
  'full_screen_intent': CheckCopy(
    title: 'Full-screen alarm',
    why:
        'Shows the wake-up screen over the lock screen. Without it the alarm '
        'still rings, but as a notification banner.',
    fix: 'Allow full-screen notifications for this app.',
  ),
  'notifications': CheckCopy(
    title: 'Notifications',
    why:
        'Android starts the ringing screen through a notification. On iPhone '
        'they are only used for bedtime reminders.',
    fix: 'Turn notifications on for this app.',
  ),
  'battery_optimisation': CheckCopy(
    title: 'Battery optimisation',
    why: 'Battery optimisation can delay the app overnight.',
    fix: 'Set this app to "Unrestricted" or "Not optimised".',
  ),
  'alarm_volume': CheckCopy(
    title: 'Alarm volume',
    why:
        'Escalation starts from the phone\'s alarm volume. If it is very low, '
        'the first stages may be too quiet.',
    fix: 'Raise the alarm volume in sound settings.',
  ),
  'do_not_disturb': CheckCopy(
    title: 'Do Not Disturb',
    why:
        'Alarms ring through normal Do Not Disturb, but "Total silence" '
        'blocks every sound.',
    fix: 'Switch Do Not Disturb to allow alarms.',
  ),
  'oem_battery': CheckCopy(
    title: 'Phone maker battery settings',
    why:
        'Some phone makers stop apps in the background beyond what Android '
        'does. The app cannot check these settings itself.',
    fix:
        'Allow auto-start and background activity for this app in your '
        'phone\'s battery settings.',
  ),
  // iOS
  'alarmkit_authorization': CheckCopy(
    title: 'Alarm permission',
    why:
        'iPhone only rings alarms from this app through silent mode and Focus '
        'when alarms are allowed.',
    fix: 'Allow alarms for this app.',
  ),
  'ios_version': CheckCopy(
    title: 'iOS version',
    why: 'Reliable alarms from apps need iOS 26 or later.',
    fix: 'Update your iPhone to iOS 26 or later.',
  ),
  'app_not_hidden': CheckCopy(
    title: 'App not hidden or locked',
    why:
        'If this app is hidden or locked with Face ID, iPhone silently skips '
        'its alarms. The app cannot check this.',
    fix: 'Make sure the app is not hidden or locked.',
  ),
};

CheckCopy copyFor(ReliabilityCheck check) =>
    _copy[check.id] ??
    CheckCopy(
      title: check.id,
      why: '',
      fix: 'Open settings to review this item.',
    );

/// Short status text for a check, used for the trailing label.
String stateLabel(CheckState state) => switch (state) {
  CheckState.ok => 'OK',
  CheckState.warning => 'Check',
  CheckState.blocked => 'Fix now',
  CheckState.notApplicable => 'Not needed',
  CheckState.unknown => 'Check manually',
};

/// Known items are listed first so the user sees blockers before advice.
int severity(CheckState state) => switch (state) {
  CheckState.blocked => 0,
  CheckState.warning => 1,
  CheckState.unknown => 2,
  CheckState.ok => 3,
  CheckState.notApplicable => 4,
};
