import 'dart:math' as math;

/// One night's sleep window, in local wall-clock time.
class NightRecord {
  const NightRecord({required this.bedtime, required this.wake})
    : assert(bedtime != wake);

  final DateTime bedtime;
  final DateTime wake;

  Duration get duration => wake.difference(bedtime);
}

/// Sleep debt over the last [window] nights.
///
/// Debt is the shortfall against [need]. Longer nights pay debt back but never
/// below zero. This is a behavioural estimate, not a medical measure.
Duration sleepDebt(List<NightRecord> nights, Duration need, {int window = 14}) {
  final recent = _lastNights(nights, window);
  var balance = Duration.zero;
  for (final n in recent) {
    balance += need - n.duration;
    if (balance.isNegative) balance = Duration.zero;
  }
  return balance;
}

/// 0 to 100: how regular bedtimes and wake times are over [window] nights.
///
/// Uses the standard deviation of bedtime and of wake time. An average
/// deviation of 0 minutes scores 100; 90 minutes or more scores 0.
/// Returns null with fewer than 3 nights, because the number would mislead.
int? consistencyScore(List<NightRecord> nights, {int window = 14}) {
  final recent = _lastNights(nights, window);
  if (recent.length < 3) return null;
  // Minutes after noon keep bedtimes either side of midnight together.
  double minutesAfterNoon(DateTime t) =>
      ((t.hour * 60 + t.minute - 720) % 1440).toDouble();
  final bedSd = _stdDev(
    recent.map((n) => minutesAfterNoon(n.bedtime)).toList(),
  );
  final wakeSd = _stdDev(
    recent.map((n) => (n.wake.hour * 60 + n.wake.minute).toDouble()).toList(),
  );
  final avg = (bedSd + wakeSd) / 2;
  return (100 * (1 - math.min(avg, 90) / 90)).round();
}

/// Bedtime that gives [need] of sleep before [wake], plus [fallAsleep] time.
DateTime recommendedBedtime(
  DateTime wake,
  Duration need, {
  Duration fallAsleep = const Duration(minutes: 15),
}) => wake.subtract(need + fallAsleep);

List<NightRecord> _lastNights(List<NightRecord> nights, int window) {
  final sorted = [...nights]..sort((a, b) => a.wake.compareTo(b.wake));
  return sorted.length <= window
      ? sorted
      : sorted.sublist(sorted.length - window);
}

double _stdDev(List<double> values) {
  final mean = values.reduce((a, b) => a + b) / values.length;
  final variance =
      values.map((v) => (v - mean) * (v - mean)).reduce((a, b) => a + b) /
      values.length;
  return math.sqrt(variance);
}
