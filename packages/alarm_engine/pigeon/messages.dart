import 'package:pigeon/pigeon.dart';

// Interface between the shared Dart app and the native alarm engines.
// After editing this file, regenerate with:
//   dart run pigeon --input pigeon/messages.dart
//
// Covers device capabilities, the reliability checklist, and alarm
// scheduling, ringing, snooze, dismissal and backup alarms.

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'alarm_engine',
    dartOut: 'lib/src/messages.g.dart',
    kotlinOut:
        'android/src/main/kotlin/xyz/cornerdigital/alarm_engine/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'xyz.cornerdigital.alarm_engine'),
    swiftOut: ['ios/alarm_engine/Sources/alarm_engine/Messages.g.swift'],
  ),
)
/// How a single reliability item currently stands.
enum CheckState {
  /// Configured correctly.
  ok,

  /// Alarms still ring, but something reduces reliability or intensity.
  warning,

  /// Alarms may not ring at all until this is fixed.
  blocked,

  /// Not relevant on this device or OS version.
  notApplicable,

  /// The OS does not let the app find out.
  unknown,
}

/// One row of the alarm reliability screen.
class ReliabilityCheck {
  ReliabilityCheck({
    required this.id,
    required this.state,
    required this.canOpenSettings,
    this.detail,
  });

  /// Stable identifier, for example `exact_alarm` or `alarmkit_authorization`.
  String id;
  CheckState state;

  /// Optional technical detail from the platform (never shown as the only text).
  String? detail;

  /// Whether [AlarmEngineHostApi.openSettingsFor] can open a relevant screen.
  bool canOpenSettings;
}

/// Hardware and OS features the app adapts to.
class DeviceCapabilities {
  DeviceCapabilities({
    required this.platform,
    required this.osVersion,
    required this.manufacturer,
    required this.model,
    required this.hasFlash,
    required this.hasVibrator,
    required this.hasAmplitudeControl,
    required this.hasAccelerometer,
    required this.hasGyroscope,
    required this.hasProximity,
    required this.hasLightSensor,
    required this.hasStepCounter,
    required this.hasMicrophone,
    required this.alarmKitAvailable,
    this.sdkInt,
  });

  /// `android` or `ios`.
  String platform;
  String osVersion;

  /// Android API level. Null on iOS.
  int? sdkInt;
  String manufacturer;
  String model;
  bool hasFlash;
  bool hasVibrator;

  /// Android: vibration strength can be varied. iOS: Core Haptics supported.
  bool hasAmplitudeControl;
  bool hasAccelerometer;
  bool hasGyroscope;
  bool hasProximity;

  /// iOS has no public ambient light sensor API, so this is false there.
  bool hasLightSensor;
  bool hasStepCounter;
  bool hasMicrophone;

  /// True on iOS 26+ where AlarmKit can be used. Always false on Android.
  bool alarmKitAvailable;
}

/// One escalation stage, as the native engine needs it.
class NativeStage {
  NativeStage({
    required this.name,
    required this.startAfterSeconds,
    required this.soundId,
    required this.startVolume,
    required this.endVolume,
    required this.rampSeconds,
    required this.vibrationLevel,
    required this.torch,
    required this.screenFlash,
    required this.requiresChallenge,
    this.spokenMessage,
  });

  String name;
  int startAfterSeconds;
  String soundId;
  double startVolume;
  double endVolume;
  int rampSeconds;

  /// 0 off, 1 gentle, 2 strong, 3 maximum.
  int vibrationLevel;
  bool torch;
  bool screenFlash;
  String? spokenMessage;
  bool requiresChallenge;
}

/// Everything the native side needs to ring an alarm without Flutter running.
///
/// The native side computes ring times from [hour], [minute] and [weekdays]
/// in the device's current time zone, so it can reschedule repeating alarms,
/// and recover after reboots and time-zone changes, on its own.
class AlarmSpec {
  AlarmSpec({
    required this.alarmId,
    required this.label,
    required this.hour,
    required this.minute,
    required this.weekdays,
    required this.stages,
    required this.challengeType,
    required this.challengeDifficulty,
    required this.snoozeMinutes,
    required this.maxSnoozes,
    required this.backupIntervalMinutes,
    required this.backupCount,
  });

  int alarmId;
  String label;
  int hour;
  int minute;

  /// ISO weekdays, 1 = Monday. Empty = one-off.
  List<int> weekdays;
  List<NativeStage> stages;

  /// none, math, memory
  String challengeType;

  /// 1 easy, 2 medium, 3 hard.
  int challengeDifficulty;
  int snoozeMinutes;

  /// 0 disables snooze.
  int maxSnoozes;

  /// Backup alarms after the ring time, cancelled only when dismissed in app.
  int backupIntervalMinutes;
  int backupCount;
}

/// An alarm that is ringing, or (iOS) waiting for its wake-up challenge.
class RingingAlarm {
  RingingAlarm({
    required this.alarmId,
    required this.label,
    required this.ringAtEpochMs,
    required this.currentStage,
    required this.stageCount,
    required this.screenFlash,
    required this.challengeType,
    required this.challengeDifficulty,
    required this.snoozesLeft,
    required this.snoozeMinutes,
  });

  int alarmId;
  String label;
  int ringAtEpochMs;
  int currentStage;
  int stageCount;
  bool screenFlash;
  String challengeType;
  int challengeDifficulty;
  int snoozesLeft;
  int snoozeMinutes;
}

@HostApi()
abstract class AlarmEngineHostApi {
  /// Schedules or replaces an alarm. Returns the next ring time (epoch ms).
  @async
  int schedule(AlarmSpec spec);

  @async
  void cancel(int alarmId);

  /// Ids of alarms the native side currently has scheduled.
  @async
  List<int> scheduledAlarmIds();

  /// The alarm that is ringing or awaiting its challenge, if any.
  RingingAlarm? getRingingAlarm();

  /// Called after the wake-up challenge is passed. Stops sound and backups,
  /// and schedules the next occurrence of a repeating alarm.
  @async
  void dismiss(int alarmId);

  /// Returns false if no snoozes are left.
  @async
  bool snooze(int alarmId);

  /// Rings [alarmId]'s escalation in [seconds] seconds, for the "test my
  /// alarm" button. Uses the same path as a real alarm.
  @async
  void scheduleTest(AlarmSpec spec, int seconds);

  DeviceCapabilities getCapabilities();

  /// Current state of every reliability item for this platform.
  @async
  List<ReliabilityCheck> getReliabilityChecks();

  /// Opens the system screen that fixes [checkId]. Returns false if none exists.
  bool openSettingsFor(String checkId);

  /// iOS 26+: asks for AlarmKit permission. Returns the resulting state.
  /// Android: returns the exact-alarm state without prompting.
  @async
  CheckState requestAlarmAuthorization();
}

@FlutterApi()
abstract class AlarmEngineFlutterApi {
  /// The native side started ringing, or moved to a new stage.
  void onRingingChanged(RingingAlarm? alarm);
}
