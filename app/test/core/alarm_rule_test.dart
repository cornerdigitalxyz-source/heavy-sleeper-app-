import 'package:flutter_test/flutter_test.dart';
import 'package:heavy_sleeper/core/time/alarm_rule.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  late tz.Location london;
  late tz.Location newYork;

  setUpAll(() {
    tzdata.initializeTimeZones();
    london = tz.getLocation('Europe/London');
    newYork = tz.getLocation('America/New_York');
  });

  DateTime utc(int y, int m, int d, int h, [int min = 0]) =>
      DateTime.utc(y, m, d, h, min);

  test('one-off alarm later today rings today', () {
    const rule = AlarmRule(hour: 7, minute: 0);
    final next = rule.nextAfter(utc(2026, 12, 5, 22), london);
    expect(next.toUtc(), utc(2026, 12, 6, 7));
  });

  test('alarm time already passed rolls to tomorrow', () {
    const rule = AlarmRule(hour: 7, minute: 0);
    final next = rule.nextAfter(utc(2026, 12, 6, 7, 0), london);
    expect(next.toUtc(), utc(2026, 12, 7, 7));
  });

  test('weekday-only alarm skips the weekend', () {
    const rule = AlarmRule(
      hour: 6,
      minute: 30,
      weekdays: {
        DateTime.monday,
        DateTime.tuesday,
        DateTime.wednesday,
        DateTime.thursday,
        DateTime.friday,
      },
    );
    // Friday 4 Dec 2026, 08:00 UTC -> next is Monday 7 Dec.
    final next = rule.nextAfter(utc(2026, 12, 4, 8), london);
    expect(next.weekday, DateTime.monday);
    expect(next.toUtc(), utc(2026, 12, 7, 6, 30));
  });

  test('keeps wall-clock time across the spring-forward change', () {
    const rule = AlarmRule(hour: 7, minute: 0);
    // London clocks go forward on Sunday 29 March 2026 at 01:00 UTC.
    final next = rule.nextAfter(utc(2026, 3, 28, 12), london);
    expect(next.hour, 7);
    expect(next.toUtc(), utc(2026, 3, 29, 6)); // 07:00 BST
  });

  test('time inside the spring-forward gap rings the same amount later', () {
    const rule = AlarmRule(hour: 1, minute: 30);
    final next = rule.nextAfter(utc(2026, 3, 28, 12), london);
    // 01:30 does not exist on 29 March; rings at 02:30 BST (01:30 UTC).
    expect(next.toUtc(), utc(2026, 3, 29, 1, 30));
    expect(next.hour, 2);
  });

  test('repeated time on fall-back day rings the first time', () {
    const rule = AlarmRule(hour: 1, minute: 30);
    // London clocks go back on Sunday 25 October 2026 at 01:00 UTC.
    final next = rule.nextAfter(utc(2026, 10, 24, 12), london);
    expect(next.toUtc(), utc(2026, 10, 25, 0, 30)); // 01:30 BST, first pass
  });

  test('travelling: same rule follows the new zone', () {
    const rule = AlarmRule(hour: 7, minute: 0);
    final next = rule.nextAfter(utc(2026, 12, 5, 22), newYork);
    expect(next.hour, 7);
    expect(next.toUtc(), utc(2026, 12, 6, 12));
  });
}
