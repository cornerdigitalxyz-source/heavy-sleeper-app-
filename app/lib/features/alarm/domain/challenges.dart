import 'dart:math';

/// Wake-up challenges that need no camera, sensor or permission, so they can
/// never make an alarm impossible to stop.
enum ChallengeType {
  none,
  math,
  memory;

  static ChallengeType parse(String? v) =>
      values.firstWhere((t) => t.name == v, orElse: () => ChallengeType.math);

  String get label => switch (this) {
    none => 'No challenge',
    math => 'Maths problems',
    memory => 'Memory grid',
  };
}

class MathProblem {
  const MathProblem(this.question, this.answer);
  final String question;
  final int answer;
}

/// Problems get harder with [difficulty] (1 to 3), and there are more of them.
class MathChallenge {
  MathChallenge({required int difficulty, Random? random})
    : difficulty = difficulty.clamp(1, 3),
      _random = random ?? Random();

  final int difficulty;
  final Random _random;

  int get problemCount => difficulty + 1;

  int _between(int lo, int hi) => lo + _random.nextInt(hi - lo + 1);

  MathProblem next() {
    switch (difficulty) {
      case 1:
        final a = _between(12, 49), b = _between(3, 9);
        return MathProblem('$a + $b', a + b);
      case 2:
        final a = _between(3, 9), b = _between(6, 12), c = _between(11, 49);
        return MathProblem('$a × $b + $c', a * b + c);
      default:
        final a = _between(12, 19), b = _between(6, 14), c = _between(11, 99);
        return MathProblem('$a × $b − $c', a * b - c);
    }
  }
}

/// Remember which cells lit up, then tap them all.
class MemoryChallenge {
  MemoryChallenge({required int difficulty, Random? random})
    : difficulty = difficulty.clamp(1, 3) {
    final r = random ?? Random();
    final cells = List.generate(gridSize * gridSize, (i) => i)..shuffle(r);
    target = cells.take(litCount).toSet();
  }

  final int difficulty;
  late final Set<int> target;

  int get gridSize => difficulty == 1 ? 3 : 4;
  int get litCount => switch (difficulty) {
    1 => 4,
    2 => 5,
    _ => 7,
  };
  Duration get showFor => Duration(milliseconds: 3500 - difficulty * 500);

  /// True once every lit cell is selected and nothing else is.
  bool isSolvedBy(Set<int> selected) =>
      selected.length == target.length && selected.containsAll(target);

  /// A wrong tap fails the round immediately.
  bool isWrongTap(int cell) => !target.contains(cell);
}
