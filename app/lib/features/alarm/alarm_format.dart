import 'package:timezone/timezone.dart' as tz;

import '../../core/db/database.dart';
import '../../core/time/alarm_rule.dart';
import 'data/alarm_spec_builder.dart';

String hhmm(int hour, int minute) =>
    '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

const _dayLetters = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String describeDays(Set<int> days) {
  if (days.isEmpty) return 'Once';
  if (days.length == 7) return 'Every day';
  if (days.length == 5 && !days.contains(6) && !days.contains(7)) {
    return 'Weekdays';
  }
  if (days.length == 2 && days.contains(6) && days.contains(7)) {
    return 'Weekends';
  }
  return (days.toList()..sort()).map((d) => _dayLetters[d - 1]).join(', ');
}

String dayShort(int iso) => _dayLetters[iso - 1];

/// Next ring time shown in the UI, computed the same way the native engines do.
tz.TZDateTime nextRingOf(Alarm alarm, {DateTime? now}) => AlarmRule(
  hour: alarm.hour,
  minute: alarm.minute,
  weekdays: parseWeekdays(alarm.weekdays),
).nextAfter(now ?? DateTime.now(), tz.local);

String describeCountdown(Duration d) {
  if (d.inMinutes < 1) return 'in under a minute';
  final h = d.inHours, m = d.inMinutes % 60;
  if (h == 0) return 'in $m min';
  return 'in ${h}h ${m}m';
}
