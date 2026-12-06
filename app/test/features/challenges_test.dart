import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:heavy_sleeper/features/alarm/domain/challenges.dart';

void main() {
  test('math answers match their questions at every difficulty', () {
    for (var d = 1; d <= 3; d++) {
      final c = MathChallenge(difficulty: d, random: Random(d));
      expect(c.problemCount, d + 1);
      for (var i = 0; i < 50; i++) {
        final p = c.next();
        final parts = p.question.split(' ');
        final a = int.parse(parts[0]);
        final b = int.parse(parts[2]);
        final expected = switch (d) {
          1 => a + b,
          2 => a * b + int.parse(parts[4]),
          _ => a * b - int.parse(parts[4]),
        };
        expect(p.answer, expected, reason: p.question);
      }
    }
  });

  test('difficulty is clamped to 1..3', () {
    expect(MathChallenge(difficulty: 0).difficulty, 1);
    expect(MemoryChallenge(difficulty: 9).difficulty, 3);
  });

  test('memory grid sizes and solving', () {
    final easy = MemoryChallenge(difficulty: 1, random: Random(1));
    expect(easy.gridSize, 3);
    expect(easy.target, hasLength(4));
    expect(easy.isSolvedBy(easy.target), isTrue);
    expect(easy.isSolvedBy(easy.target.take(3).toSet()), isFalse);

    final hard = MemoryChallenge(difficulty: 3, random: Random(2));
    expect(hard.gridSize, 4);
    expect(hard.target, hasLength(7));
    final wrong = List.generate(
      16,
      (i) => i,
    ).firstWhere((i) => !hard.target.contains(i));
    expect(hard.isWrongTap(wrong), isTrue);
  });

  test('unknown challenge names fall back to maths', () {
    expect(ChallengeType.parse('qr'), ChallengeType.math);
    expect(ChallengeType.parse('none'), ChallengeType.none);
  });
}
