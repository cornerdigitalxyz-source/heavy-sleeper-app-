import 'package:pigeon/pigeon.dart';

// Interface between the shared Dart app and the native alarm engines.
// After editing this file, regenerate with:
//   dart run pigeon --input pigeon/messages.dart
//
// Phase 5 (foundation) covers device capabilities and the reliability
// checklist. Alarm scheduling, ringing and backup chains are added in the
// alarm-engine phase and are NOT implemented yet.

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

@HostApi()
abstract class AlarmEngineHostApi {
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
