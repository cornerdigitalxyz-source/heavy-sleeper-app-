/// Native alarm engine for the heavy-sleeper app.
///
/// Implemented: device capabilities and reliability checks.
/// Not implemented yet: scheduling, ringing, escalation and backup alarms.
library;

import 'alarm_engine_platform_interface.dart';
import 'src/messages.g.dart';

export 'src/messages.g.dart'
    show CheckState, DeviceCapabilities, ReliabilityCheck;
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
}
