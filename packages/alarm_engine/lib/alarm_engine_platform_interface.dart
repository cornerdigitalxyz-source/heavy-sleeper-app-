import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'alarm_engine_pigeon.dart';
import 'src/messages.g.dart';

/// Platform interface for the alarm engine. Tests replace [instance] with a fake.
abstract class AlarmEnginePlatform extends PlatformInterface {
  AlarmEnginePlatform() : super(token: _token);

  static final Object _token = Object();

  static AlarmEnginePlatform _instance = PigeonAlarmEngine();

  static AlarmEnginePlatform get instance => _instance;

  static set instance(AlarmEnginePlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Never _missing(String name) =>
      throw UnimplementedError('$name() has not been implemented.');

  Future<DeviceCapabilities> getCapabilities() => _missing('getCapabilities');
  Future<List<ReliabilityCheck>> getReliabilityChecks() =>
      _missing('getReliabilityChecks');
  Future<bool> openSettingsFor(String checkId) => _missing('openSettingsFor');
  Future<CheckState> requestAlarmAuthorization() =>
      _missing('requestAlarmAuthorization');

  Future<int> schedule(AlarmSpec spec) => _missing('schedule');
  Future<void> cancel(int alarmId) => _missing('cancel');
  Future<List<int>> scheduledAlarmIds() => _missing('scheduledAlarmIds');
  Future<RingingAlarm?> getRingingAlarm() => _missing('getRingingAlarm');
  Future<void> dismiss(int alarmId) => _missing('dismiss');
  Future<bool> snooze(int alarmId) => _missing('snooze');
  Future<void> scheduleTest(AlarmSpec spec, int seconds) =>
      _missing('scheduleTest');

  /// Ringing changes pushed from native code (Android only; iOS returns an
  /// empty stream and the app polls [getRingingAlarm] on resume).
  Stream<RingingAlarm?> get ringingChanges => const Stream.empty();
}
