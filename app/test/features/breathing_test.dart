import 'package:flutter_test/flutter_test.dart';
import 'package:heavy_sleeper/features/sleep/breathing/breathing.dart';
import 'package:heavy_sleeper/features/sleep/guided/guided_scripts.dart';

void main() {
  final p478 = breathPatterns.firstWhere((p) => p.id == '4_7_8');

  test('4-7-8 cycle is 19 seconds', () {
    expect(p478.cycleSeconds, 19);
  });

  test('positions move through inhale, hold, exhale', () {
    var pos = positionAt(p478, Duration.zero);
    expect(pos.phase, BreathPhase.inhale);
    expect(pos.secondsLeftInStep, 4);
    expect(pos.fullness, 0);

    pos = positionAt(p478, const Duration(seconds: 2));
    expect(pos.phase, BreathPhase.inhale);
    expect(pos.fullness, closeTo(0.5, 1e-9));

    pos = positionAt(p478, const Duration(seconds: 5));
    expect(pos.phase, BreathPhase.holdFull);
    expect(pos.fullness, 1);
    expect(pos.secondsLeftInStep, 6);

    pos = positionAt(p478, const Duration(seconds: 11));
    expect(pos.phase, BreathPhase.exhale);
    expect(pos.fullness, 1);

    pos = positionAt(p478, const Duration(milliseconds: 18999));
    expect(pos.phase, BreathPhase.exhale);
    expect(pos.fullness, lessThan(0.001));

    pos = positionAt(p478, const Duration(seconds: 19));
    expect(pos.cycle, 1);
    expect(pos.phase, BreathPhase.inhale);
  });

  test('sessions round up to whole breaths', () {
    expect(
      sessionLength(p478, const Duration(minutes: 2)),
      const Duration(seconds: 133), // 7 cycles of 19 s
    );
    final box = breathPatterns.firstWhere((p) => p.id == 'box');
    expect(
      sessionLength(box, const Duration(minutes: 2)),
      const Duration(seconds: 128), // 8 cycles of 16 s
    );
  });

  test('every guided script has lines and a sensible length', () {
    for (final s in guidedScripts) {
      expect(s.lines, isNotEmpty, reason: s.id);
      expect(
        s.estimatedLength.inMinutes,
        inInclusiveRange(1, 20),
        reason: s.id,
      );
    }
    expect(guidedScripts.map((s) => s.id).toSet().length, guidedScripts.length);
    for (final kind in GuidedKind.values) {
      expect(guidedScripts.any((s) => s.kind == kind), isTrue, reason: '$kind');
    }
  });
}
