/// Escalation profiles: how an alarm gets more intense over time.
///
/// This is pure planning logic shared by both platforms. The native alarm
/// engines (added in the alarm-engine phase) turn a plan into OS alarms.
library;

enum VibrationLevel { off, gentle, strong, maximum }

class EscalationStage {
  const EscalationStage({
    required this.name,
    required this.startAfter,
    required this.soundId,
    this.startVolume = 0.3,
    this.endVolume = 1.0,
    this.ramp = const Duration(seconds: 30),
    this.vibration = VibrationLevel.off,
    this.torch = false,
    this.screenFlash = false,
    this.spokenMessage,
    this.requiresChallenge = false,
  });

  final String name;

  /// Time from the alarm's ring time to the start of this stage.
  final Duration startAfter;
  final String soundId;

  /// 0.0 to 1.0 of the alarm stream's maximum.
  final double startVolume;
  final double endVolume;
  final Duration ramp;
  final VibrationLevel vibration;
  final bool torch;
  final bool screenFlash;
  final String? spokenMessage;
  final bool requiresChallenge;

  EscalationStage copyWith({
    double? startVolume,
    double? endVolume,
    bool? torch,
    bool? screenFlash,
  }) => EscalationStage(
    name: name,
    startAfter: startAfter,
    soundId: soundId,
    startVolume: startVolume ?? this.startVolume,
    endVolume: endVolume ?? this.endVolume,
    ramp: ramp,
    vibration: vibration,
    torch: torch ?? this.torch,
    screenFlash: screenFlash ?? this.screenFlash,
    spokenMessage: spokenMessage,
    requiresChallenge: requiresChallenge,
  );
}

class PlannedStage {
  const PlannedStage(this.index, this.at, this.stage);
  final int index;
  final DateTime at;
  final EscalationStage stage;
}

/// What the device can do; filled from the alarm engine's capabilities.
class EscalationDeviceSupport {
  const EscalationDeviceSupport({
    required this.canRampVolume,
    required this.canUseTorchWhileLocked,
    required this.canFlashScreenWhileLocked,
  });

  /// Android: the app controls the alarm stream volume.
  static const android = EscalationDeviceSupport(
    canRampVolume: true,
    canUseTorchWhileLocked: true,
    canFlashScreenWhileLocked: true,
  );

  /// iOS AlarmKit: the system owns volume and the ringing screen.
  static const iosAlarmKit = EscalationDeviceSupport(
    canRampVolume: false,
    canUseTorchWhileLocked: false,
    canFlashScreenWhileLocked: false,
  );

  final bool canRampVolume;
  final bool canUseTorchWhileLocked;
  final bool canFlashScreenWhileLocked;
}

class EscalationProfile {
  const EscalationProfile({required this.name, required this.stages});

  static const maxStages = 5;
  static const maxTotalSpan = Duration(minutes: 60);

  final String name;
  final List<EscalationStage> stages;

  /// The default five-stage profile described in the product spec.
  static const heavySleeper = EscalationProfile(
    name: 'Heavy sleeper',
    stages: [
      EscalationStage(
        name: 'Gentle',
        startAfter: Duration.zero,
        soundId: 'gentle_chimes',
        startVolume: 0.2,
        endVolume: 0.5,
        ramp: Duration(seconds: 60),
      ),
      EscalationStage(
        name: 'Louder',
        startAfter: Duration(minutes: 1),
        soundId: 'rising_bells',
        startVolume: 0.5,
        endVolume: 0.8,
        vibration: VibrationLevel.gentle,
      ),
      EscalationStage(
        name: 'Persistent',
        startAfter: Duration(minutes: 2),
        soundId: 'klaxon',
        startVolume: 0.8,
        endVolume: 1.0,
        vibration: VibrationLevel.strong,
        screenFlash: true,
      ),
      EscalationStage(
        name: 'Challenge',
        startAfter: Duration(minutes: 3),
        soundId: 'klaxon',
        startVolume: 1.0,
        vibration: VibrationLevel.maximum,
        torch: true,
        screenFlash: true,
        requiresChallenge: true,
      ),
      EscalationStage(
        name: 'Final backup',
        startAfter: Duration(minutes: 8),
        soundId: 'emergency_siren',
        startVolume: 1.0,
        vibration: VibrationLevel.maximum,
        torch: true,
        screenFlash: true,
        spokenMessage: 'Time to get up.',
        requiresChallenge: true,
      ),
    ],
  );

  /// Human-readable problems; empty when the profile is valid.
  List<String> validate() {
    final errors = <String>[];
    if (stages.isEmpty) errors.add('Add at least one stage.');
    if (stages.length > maxStages) {
      errors.add('Use at most $maxStages stages.');
    }
    if (stages.isNotEmpty && stages.first.startAfter != Duration.zero) {
      errors.add('The first stage must start at the alarm time.');
    }
    for (var i = 1; i < stages.length; i++) {
      if (stages[i].startAfter <= stages[i - 1].startAfter) {
        errors.add('Stage ${i + 1} must start after stage $i.');
      }
    }
    if (stages.isNotEmpty && stages.last.startAfter > maxTotalSpan) {
      errors.add(
        'All stages must start within ${maxTotalSpan.inMinutes} minutes.',
      );
    }
    for (final (i, s) in stages.indexed) {
      final ok =
          s.startVolume >= 0 &&
          s.startVolume <= 1 &&
          s.endVolume >= 0 &&
          s.endVolume <= 1;
      if (!ok) errors.add('Stage ${i + 1} volume must be between 0 and 100%.');
    }
    return errors;
  }

  /// Concrete start times for each stage of an alarm ringing at [ringAt].
  List<PlannedStage> plan(DateTime ringAt) {
    final errors = validate();
    if (errors.isNotEmpty) throw ArgumentError(errors.join(' '));
    return [
      for (final (i, s) in stages.indexed)
        PlannedStage(i, ringAt.add(s.startAfter), s),
    ];
  }

  /// Removes effects the device cannot perform, so the UI never promises them.
  EscalationProfile adaptTo(EscalationDeviceSupport support) =>
      EscalationProfile(
        name: name,
        stages: [
          for (final s in stages)
            s.copyWith(
              startVolume: support.canRampVolume ? s.startVolume : 1.0,
              endVolume: support.canRampVolume ? s.endVolume : 1.0,
              torch: s.torch && support.canUseTorchWhileLocked,
              screenFlash: s.screenFlash && support.canFlashScreenWhileLocked,
            ),
        ],
      );
}

/// iOS: AlarmKit always shows a Stop button, so the wake-up challenge is
/// enforced with follow-up alarms that are cancelled only once the challenge
/// is completed in the app.
List<DateTime> backupChainTimes(
  DateTime ringAt, {
  Duration interval = const Duration(minutes: 3),
  int count = 5,
}) {
  if (count < 0 || count > 10) {
    throw RangeError.range(count, 0, 10, 'count');
  }
  if (interval < const Duration(minutes: 1)) {
    throw ArgumentError.value(
      interval,
      'interval',
      'must be at least 1 minute',
    );
  }
  return [for (var i = 1; i <= count; i++) ringAt.add(interval * i)];
}
