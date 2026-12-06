import 'dart:convert';

import 'package:alarm_engine/alarm_engine.dart';

import '../../../core/db/database.dart' show Alarm;
import '../domain/challenges.dart';
import '../domain/escalation.dart';

/// Settings kept in the alarm row's `challenge` JSON column.
class AlarmOptions {
  const AlarmOptions({
    this.challenge = ChallengeType.math,
    this.difficulty = 2,
    this.snoozeMinutes = 9,
    this.maxSnoozes = 2,
  });

  final ChallengeType challenge;
  final int difficulty;
  final int snoozeMinutes;
  final int maxSnoozes;

  factory AlarmOptions.fromJson(String raw) {
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return AlarmOptions(
        challenge: ChallengeType.parse(m['type'] as String?),
        difficulty: (m['difficulty'] as int?) ?? 2,
        snoozeMinutes: (m['snoozeMinutes'] as int?) ?? 9,
        maxSnoozes: (m['maxSnoozes'] as int?) ?? 2,
      );
    } catch (_) {
      return const AlarmOptions();
    }
  }

  String toJson() => jsonEncode({
    'type': challenge.name,
    'difficulty': difficulty,
    'snoozeMinutes': snoozeMinutes,
    'maxSnoozes': maxSnoozes,
  });

  AlarmOptions copyWith({
    ChallengeType? challenge,
    int? difficulty,
    int? snoozeMinutes,
    int? maxSnoozes,
  }) => AlarmOptions(
    challenge: challenge ?? this.challenge,
    difficulty: difficulty ?? this.difficulty,
    snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
    maxSnoozes: maxSnoozes ?? this.maxSnoozes,
  );
}

Set<int> parseWeekdays(String raw) => raw
    .split(',')
    .where((s) => s.trim().isNotEmpty)
    .map(int.parse)
    .where((d) => d >= 1 && d <= 7)
    .toSet();

String encodeWeekdays(Set<int> days) => (days.toList()..sort()).join(',');

/// Backup alarms: every 3 minutes, up to 5, as in the product spec.
const backupIntervalMinutes = 3;
const backupCount = 5;

AlarmSpec buildSpec(
  Alarm alarm, {
  EscalationProfile profile = EscalationProfile.heavySleeper,
}) {
  final options = AlarmOptions.fromJson(alarm.challenge);
  return AlarmSpec(
    alarmId: alarm.id,
    label: alarm.label,
    hour: alarm.hour,
    minute: alarm.minute,
    weekdays: parseWeekdays(alarm.weekdays).toList()..sort(),
    stages: [
      for (final s in profile.stages)
        NativeStage(
          name: s.name,
          startAfterSeconds: s.startAfter.inSeconds,
          soundId: s.soundId,
          startVolume: s.startVolume,
          endVolume: s.endVolume,
          rampSeconds: s.ramp.inSeconds,
          vibrationLevel: s.vibration.index,
          torch: s.torch,
          screenFlash: s.screenFlash,
          spokenMessage: s.spokenMessage,
          requiresChallenge: s.requiresChallenge,
        ),
    ],
    challengeType: options.challenge.name,
    challengeDifficulty: options.difficulty,
    snoozeMinutes: options.snoozeMinutes,
    maxSnoozes: options.maxSnoozes,
    backupIntervalMinutes: backupIntervalMinutes,
    backupCount: backupCount,
  );
}
