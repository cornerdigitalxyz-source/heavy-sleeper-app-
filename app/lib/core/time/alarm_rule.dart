import 'package:timezone/timezone.dart' as tz;

/// When an alarm should ring, expressed the way the user thinks about it:
/// a wall-clock time in a time zone, on some days of the week.
///
/// The next ring time is always recomputed from this rule, so time zone and
/// daylight saving changes never shift an alarm by an hour.
class AlarmRule {
  const AlarmRule({
    required this.hour,
    required this.minute,
    this.weekdays = const {},
  }) : assert(hour >= 0 && hour < 24),
       assert(minute >= 0 && minute < 60);

  final int hour;
  final int minute;

  /// [DateTime.monday] to [DateTime.sunday]. Empty means "the next time this
  /// clock time comes round" (a one-off alarm).
  final Set<int> weekdays;

  bool get repeats => weekdays.isNotEmpty;

  /// The first ring instant strictly after [from], in [location].
  ///
  /// Daylight saving rules:
  /// * If the clock time does not exist that day (clocks go forward), the
  ///   alarm rings the same amount later, for example 01:30 becomes 02:30 in
  ///   London on the last Sunday of March.
  /// * If the clock time happens twice (clocks go back), it rings the first
  ///   time.
  tz.TZDateTime nextAfter(DateTime from, tz.Location location) {
    final localNow = tz.TZDateTime.from(from, location);
    for (var dayOffset = 0; dayOffset <= 7; dayOffset++) {
      // Calendar arithmetic in a UTC "naive" date avoids DST skew.
      final day = DateTime.utc(
        localNow.year,
        localNow.month,
        localNow.day + dayOffset,
      );
      if (repeats && !weekdays.contains(day.weekday)) continue;
      final candidate = resolveLocalTime(
        location,
        day.year,
        day.month,
        day.day,
        hour,
        minute,
      );
      if (candidate.isAfter(from)) return candidate;
    }
    throw StateError('No occurrence found within 8 days for $this');
  }

  @override
  String toString() =>
      'AlarmRule(${hour.toString().padLeft(2, '0')}:'
      '${minute.toString().padLeft(2, '0')}, days: $weekdays)';
}

/// Converts a wall-clock time in [location] to an instant, applying the
/// daylight saving rules documented on [AlarmRule.nextAfter].
tz.TZDateTime resolveLocalTime(
  tz.Location location,
  int year,
  int month,
  int day,
  int hour,
  int minute,
) {
  final naiveMs = DateTime.utc(
    year,
    month,
    day,
    hour,
    minute,
  ).millisecondsSinceEpoch;
  const probe = 14 * Duration.millisecondsPerHour;
  final offsetBefore = location.timeZone(naiveMs - probe).offset.inMilliseconds;
  final offsetAfter = location.timeZone(naiveMs + probe).offset.inMilliseconds;

  final valid = <int>[];
  for (final offset in {offsetBefore, offsetAfter}) {
    final instant = naiveMs - offset;
    if (location.timeZone(instant).offset.inMilliseconds == offset) {
      valid.add(instant);
    }
  }
  if (valid.isNotEmpty) {
    valid.sort();
    return tz.TZDateTime.fromMillisecondsSinceEpoch(location, valid.first);
  }
  // In the gap: keep the pre-change offset, which lands the same amount later.
  return tz.TZDateTime.fromMillisecondsSinceEpoch(
    location,
    naiveMs - offsetBefore,
  );
}
