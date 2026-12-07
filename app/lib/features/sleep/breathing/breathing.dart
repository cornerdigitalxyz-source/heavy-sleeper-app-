enum BreathPhase { inhale, holdFull, exhale, holdEmpty }

extension BreathPhaseLabel on BreathPhase {
  String get label => switch (this) {
    BreathPhase.inhale => 'Breathe in',
    BreathPhase.holdFull => 'Hold',
    BreathPhase.exhale => 'Breathe out',
    BreathPhase.holdEmpty => 'Rest',
  };
}

class BreathStep {
  const BreathStep(this.phase, this.seconds);
  final BreathPhase phase;
  final int seconds;
}

/// A paced breathing pattern. These are relaxation exercises, not treatment.
class BreathPattern {
  const BreathPattern({
    required this.id,
    required this.name,
    required this.summary,
    required this.steps,
  });

  final String id;
  final String name;
  final String summary;
  final List<BreathStep> steps;

  int get cycleSeconds => steps.fold(0, (sum, s) => sum + s.seconds);
}

const breathPatterns = <BreathPattern>[
  BreathPattern(
    id: 'slow_exhale',
    name: 'Slow exhale',
    summary: 'In for 4, out for 6. Gentle, and easy to start with.',
    steps: [
      BreathStep(BreathPhase.inhale, 4),
      BreathStep(BreathPhase.exhale, 6),
    ],
  ),
  BreathPattern(
    id: '4_7_8',
    name: '4-7-8',
    summary: 'In for 4, hold for 7, out for 8. A popular wind-down pattern.',
    steps: [
      BreathStep(BreathPhase.inhale, 4),
      BreathStep(BreathPhase.holdFull, 7),
      BreathStep(BreathPhase.exhale, 8),
    ],
  ),
  BreathPattern(
    id: 'box',
    name: 'Box breathing',
    summary: 'In, hold, out, rest: 4 seconds each.',
    steps: [
      BreathStep(BreathPhase.inhale, 4),
      BreathStep(BreathPhase.holdFull, 4),
      BreathStep(BreathPhase.exhale, 4),
      BreathStep(BreathPhase.holdEmpty, 4),
    ],
  ),
];

/// Where a session is at a moment in time.
class BreathPosition {
  const BreathPosition({
    required this.cycle,
    required this.stepIndex,
    required this.phase,
    required this.progress,
    required this.secondsLeftInStep,
  });

  final int cycle;
  final int stepIndex;
  final BreathPhase phase;

  /// 0..1 through the current step.
  final double progress;
  final int secondsLeftInStep;

  /// Size of the breathing circle, 0 (empty) to 1 (full).
  double get fullness => switch (phase) {
    BreathPhase.inhale => _ease(progress),
    BreathPhase.holdFull => 1,
    BreathPhase.exhale => 1 - _ease(progress),
    BreathPhase.holdEmpty => 0,
  };

  static double _ease(double x) => x * x * (3 - 2 * x);
}

BreathPosition positionAt(BreathPattern pattern, Duration elapsed) {
  final cycleMs = pattern.cycleSeconds * 1000;
  final ms = elapsed.inMilliseconds < 0 ? 0 : elapsed.inMilliseconds;
  final cycle = ms ~/ cycleMs;
  var within = ms % cycleMs;
  for (var i = 0; i < pattern.steps.length; i++) {
    final stepMs = pattern.steps[i].seconds * 1000;
    if (within < stepMs) {
      return BreathPosition(
        cycle: cycle,
        stepIndex: i,
        phase: pattern.steps[i].phase,
        progress: within / stepMs,
        secondsLeftInStep: ((stepMs - within) / 1000).ceil(),
      );
    }
    within -= stepMs;
  }
  // Unreachable: within < cycleMs.
  throw StateError('position outside cycle');
}

/// Rounds a session up to whole cycles so it never ends mid-breath.
Duration sessionLength(BreathPattern pattern, Duration target) {
  final cycles = (target.inSeconds / pattern.cycleSeconds).ceil();
  return Duration(seconds: (cycles < 1 ? 1 : cycles) * pattern.cycleSeconds);
}
