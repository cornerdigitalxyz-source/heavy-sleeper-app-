import 'package:flutter_test/flutter_test.dart';
import 'package:heavy_sleeper/core/db/database.dart';
import 'package:heavy_sleeper/features/alarm/data/alarm_spec_builder.dart';
import 'package:heavy_sleeper/features/alarm/domain/challenges.dart';

void main() {
  Alarm alarm({String weekdays = '1,2,3,4,5', String challenge = '{}'}) =>
      Alarm(
        id: 7,
        label: 'Work',
        hour: 6,
        minute: 45,
        weekdays: weekdays,
        timeZone: 'Europe/London',
        wakeWindowMinutes: 0,
        enabled: true,
        challenge: challenge,
        createdAt: DateTime(2026),
      );

  test('options round-trip through JSON', () {
    const o = AlarmOptions(
      challenge: ChallengeType.memory,
      difficulty: 3,
      snoozeMinutes: 5,
      maxSnoozes: 1,
    );
    final back = AlarmOptions.fromJson(o.toJson());
    expect(back.challenge, ChallengeType.memory);
    expect(back.difficulty, 3);
    expect(back.snoozeMinutes, 5);
    expect(back.maxSnoozes, 1);
  });

  test('bad JSON falls back to defaults', () {
    expect(AlarmOptions.fromJson('not json').challenge, ChallengeType.math);
  });

  test('weekday encoding', () {
    expect(parseWeekdays('5,1, 3,,9'), {1, 3, 5});
    expect(encodeWeekdays({5, 1, 3}), '1,3,5');
    expect(parseWeekdays(''), isEmpty);
  });

  test('spec carries the rule, five stages and backups', () {
    final spec = buildSpec(
      alarm(challenge: const AlarmOptions(maxSnoozes: 0).toJson()),
    );
    expect(spec.alarmId, 7);
    expect(spec.hour, 6);
    expect(spec.minute, 45);
    expect(spec.weekdays, [1, 2, 3, 4, 5]);
    expect(spec.stages, hasLength(5));
    expect(spec.stages.first.startAfterSeconds, 0);
    expect(spec.stages.last.spokenMessage, isNotNull);
    expect(spec.maxSnoozes, 0);
    expect(spec.backupCount, backupCount);
    expect(spec.challengeType, 'math');
  });
}
