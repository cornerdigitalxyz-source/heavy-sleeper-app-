import 'package:flutter_test/flutter_test.dart';
import 'package:heavy_sleeper/features/insights/domain/sleep_stats.dart';

NightRecord night(int day, int bedH, int bedM, int wakeH, int wakeM) {
  // Bedtimes before noon belong to the same calendar day as the wake time.
  final bedDay = bedH >= 12 ? day : day + 1;
  return NightRecord(
    bedtime: DateTime(2026, 11, bedDay, bedH, bedM),
    wake: DateTime(2026, 11, day + 1, wakeH, wakeM),
  );
}

void main() {
  const need = Duration(hours: 8);

  test('debt accumulates shortfalls', () {
    final nights = [night(1, 23, 0, 6, 0), night(2, 23, 0, 6, 0)]; // 7 h each
    expect(sleepDebt(nights, need), const Duration(hours: 2));
  });

  test('long nights repay debt but never below zero', () {
    final nights = [
      night(1, 23, 0, 6, 0), // -1 h
      night(2, 21, 0, 7, 0), // +2 h
      night(3, 23, 0, 6, 0), // -1 h
    ];
    expect(sleepDebt(nights, need), const Duration(hours: 1));
  });

  test('only the last window of nights counts', () {
    final nights = [for (var d = 1; d <= 20; d++) night(d, 23, 0, 6, 0)];
    expect(sleepDebt(nights, need, window: 14), const Duration(hours: 14));
  });

  test('consistency needs at least 3 nights', () {
    expect(
      consistencyScore([night(1, 23, 0, 7, 0), night(2, 23, 0, 7, 0)]),
      isNull,
    );
  });

  test('identical nights score 100, even across midnight', () {
    final nights = [for (var d = 1; d <= 5; d++) night(d, 0, 15, 7, 0)];
    expect(consistencyScore(nights), 100);
    final mixed = [
      night(1, 23, 50, 7, 0),
      night(2, 0, 10, 7, 0),
      night(3, 23, 50, 7, 0),
      night(4, 0, 10, 7, 0),
    ];
    // Bedtimes 20 minutes apart either side of midnight -> SD 10 min, wake SD 0.
    expect(consistencyScore(mixed), 94);
  });

  test('very irregular schedule scores 0', () {
    final nights = [
      night(1, 21, 0, 5, 0),
      night(2, 3, 0, 11, 0),
      night(3, 21, 0, 5, 0),
      night(4, 3, 0, 11, 0),
    ];
    expect(consistencyScore(nights), 0);
  });

  test('recommended bedtime', () {
    final wake = DateTime(2026, 12, 7, 6, 30);
    expect(recommendedBedtime(wake, need), DateTime(2026, 12, 6, 22, 15));
  });
}
