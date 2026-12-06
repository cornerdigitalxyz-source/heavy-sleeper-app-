/// Volume multiplier (0..1) for a fade that ends at [end].
///
/// Full volume until [fade] before [end], then a smooth fall to silence. The
/// curve is squared because hearing is roughly logarithmic: a straight-line
/// fade sounds like it barely changes and then cuts out.
double fadeGain(DateTime now, DateTime? end, Duration fade) {
  if (end == null) return 1;
  final remaining = end.difference(now);
  if (remaining <= Duration.zero) return 0;
  if (fade <= Duration.zero || remaining >= fade) return 1;
  final x = remaining.inMilliseconds / fade.inMilliseconds;
  return x * x;
}

/// When sleep sounds should stop: the earlier of the sleep timer and,
/// if [stopBeforeAlarm] is on, one minute before the next alarm.
///
/// Only an alarm within the next 24 hours counts: one days away has nothing
/// to do with tonight's sounds.
DateTime? effectiveEnd({
  required DateTime now,
  DateTime? timerEnd,
  DateTime? nextAlarm,
  required bool stopBeforeAlarm,
}) {
  DateTime? alarmStop;
  if (stopBeforeAlarm && nextAlarm != null) {
    final until = nextAlarm.difference(now);
    if (until > Duration.zero && until <= const Duration(hours: 24)) {
      alarmStop = nextAlarm.subtract(const Duration(minutes: 1));
    }
  }
  if (timerEnd == null) return alarmStop;
  if (alarmStop == null) return timerEnd;
  return timerEnd.isBefore(alarmStop) ? timerEnd : alarmStop;
}
