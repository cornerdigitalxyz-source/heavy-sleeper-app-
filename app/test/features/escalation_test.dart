import 'package:flutter_test/flutter_test.dart';
import 'package:heavy_sleeper/features/alarm/domain/escalation.dart';

void main() {
  final ringAt = DateTime.utc(2026, 12, 7, 6, 30);

  test('default heavy-sleeper profile is valid and has 5 stages', () {
    const p = EscalationProfile.heavySleeper;
    expect(p.validate(), isEmpty);
    expect(p.stages, hasLength(5));
  });

  test('plan places stages at their offsets', () {
    final plan = EscalationProfile.heavySleeper.plan(ringAt);
    expect(plan.first.at, ringAt);
    expect(plan.last.at, ringAt.add(const Duration(minutes: 8)));
    expect(plan.where((p) => p.stage.requiresChallenge), hasLength(2));
  });

  test('validation catches out-of-order and late stages', () {
    const bad = EscalationProfile(
      name: 'bad',
      stages: [
        EscalationStage(
          name: 'a',
          startAfter: Duration(minutes: 1),
          soundId: 's',
        ),
        EscalationStage(
          name: 'b',
          startAfter: Duration(seconds: 30),
          soundId: 's',
        ),
        EscalationStage(
          name: 'c',
          startAfter: Duration(minutes: 90),
          soundId: 's',
          endVolume: 1.5,
        ),
      ],
    );
    final errors = bad.validate();
    expect(errors, contains('The first stage must start at the alarm time.'));
    expect(errors, contains('Stage 2 must start after stage 1.'));
    expect(errors.any((e) => e.contains('within 60 minutes')), isTrue);
    expect(errors.any((e) => e.contains('volume')), isTrue);
    expect(() => bad.plan(ringAt), throwsArgumentError);
  });

  test('iOS adaptation removes torch and flash and fixes volume', () {
    final ios = EscalationProfile.heavySleeper.adaptTo(
      EscalationDeviceSupport.iosAlarmKit,
    );
    expect(ios.stages.any((s) => s.torch || s.screenFlash), isFalse);
    expect(
      ios.stages.every((s) => s.startVolume == 1 && s.endVolume == 1),
      isTrue,
    );
    // Challenges are kept: on iOS they are enforced by the backup chain.
    expect(ios.stages.where((s) => s.requiresChallenge), hasLength(2));
  });

  test('Android adaptation keeps everything', () {
    final a = EscalationProfile.heavySleeper.adaptTo(
      EscalationDeviceSupport.android,
    );
    expect(a.stages.last.torch, isTrue);
    expect(a.stages.first.startVolume, 0.2);
  });

  test('backup chain times', () {
    final times = backupChainTimes(ringAt);
    expect(times, hasLength(5));
    expect(times.first, ringAt.add(const Duration(minutes: 3)));
    expect(times.last, ringAt.add(const Duration(minutes: 15)));
    expect(() => backupChainTimes(ringAt, count: 11), throwsRangeError);
    expect(
      () => backupChainTimes(ringAt, interval: const Duration(seconds: 20)),
      throwsArgumentError,
    );
  });
}
