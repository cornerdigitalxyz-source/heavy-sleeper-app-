/// Native alarm engine for the heavy-sleeper app.
library;

import 'alarm_engine_platform_interface.dart';
import 'src/messages.g.dart';

export 'src/messages.g.dart'
    show
        AlarmSpec,
        CheckState,
        DeviceCapabilities,
        NativeStage,
        ReliabilityCheck,
        RingingAlarm;
export 'alarm_engine_platform_interface.dart' show AlarmEnginePlatform;

class AlarmEngine {
  const AlarmEngine();

  AlarmEnginePlatform get _platform => AlarmEnginePlatform.instance;

  Future<DeviceCapabilities> getCapabilities() => _platform.getCapabilities();

  Future<List<ReliabilityCheck>> getReliabilityChecks() =>
      _platform.getReliabilityChecks();

  Future<bool> openSettingsFor(String checkId) =>
      _platform.openSettingsFor(checkId);

  Future<CheckState> requestAlarmAuthorization() =>
      _platform.requestAlarmAuthorization();

  /// Schedules or replaces an alarm. Returns the next ring time.
  Future<DateTime> schedule(AlarmSpec spec) async =>
      DateTime.fromMillisecondsSinceEpoch(await _platform.schedule(spec));

  Future<void> cancel(int alarmId) => _platform.cancel(alarmId);

  Future<List<int>> scheduledAlarmIds() => _platform.scheduledAlarmIds();

  Future<RingingAlarm?> getRingingAlarm() => _platform.getRingingAlarm();

  Future<void> dismiss(int alarmId) => _platform.dismiss(alarmId);

  Future<bool> snooze(int alarmId) => _platform.snooze(alarmId);

  Future<void> scheduleTest(AlarmSpec spec, {int seconds = 60}) =>
      _platform.scheduleTest(spec, seconds);

  Stream<RingingAlarm?> get ringingChanges => _platform.ringingChanges;
}
