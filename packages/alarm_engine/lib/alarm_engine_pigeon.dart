import 'package:flutter/foundation.dart';

import 'alarm_engine_platform_interface.dart';
import 'src/messages.g.dart';

/// [AlarmEnginePlatform] backed by the generated Pigeon host API.
class PigeonAlarmEngine extends AlarmEnginePlatform {
  PigeonAlarmEngine({@visibleForTesting AlarmEngineHostApi? api})
    : _hostApi = api ?? AlarmEngineHostApi();

  final AlarmEngineHostApi _hostApi;

  @override
  Future<DeviceCapabilities> getCapabilities() => _hostApi.getCapabilities();

  @override
  Future<List<ReliabilityCheck>> getReliabilityChecks() =>
      _hostApi.getReliabilityChecks();

  @override
  Future<bool> openSettingsFor(String checkId) =>
      _hostApi.openSettingsFor(checkId);

  @override
  Future<CheckState> requestAlarmAuthorization() =>
      _hostApi.requestAlarmAuthorization();
}
