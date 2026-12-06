import 'dart:async';

import 'package:flutter/foundation.dart';

import 'alarm_engine_platform_interface.dart';
import 'src/messages.g.dart';

/// [AlarmEnginePlatform] backed by the generated Pigeon host API.
class PigeonAlarmEngine extends AlarmEnginePlatform
    implements AlarmEngineFlutterApi {
  PigeonAlarmEngine({@visibleForTesting AlarmEngineHostApi? api})
    : _hostApi = api ?? AlarmEngineHostApi();

  final AlarmEngineHostApi _hostApi;
  final _ringing = StreamController<RingingAlarm?>.broadcast();
  bool _listening = false;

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

  @override
  Future<int> schedule(AlarmSpec spec) => _hostApi.schedule(spec);

  @override
  Future<void> cancel(int alarmId) => _hostApi.cancel(alarmId);

  @override
  Future<List<int>> scheduledAlarmIds() => _hostApi.scheduledAlarmIds();

  @override
  Future<RingingAlarm?> getRingingAlarm() => _hostApi.getRingingAlarm();

  @override
  Future<void> dismiss(int alarmId) => _hostApi.dismiss(alarmId);

  @override
  Future<bool> snooze(int alarmId) => _hostApi.snooze(alarmId);

  @override
  Future<void> scheduleTest(AlarmSpec spec, int seconds) =>
      _hostApi.scheduleTest(spec, seconds);

  @override
  Stream<RingingAlarm?> get ringingChanges {
    if (!_listening) {
      AlarmEngineFlutterApi.setUp(this);
      _listening = true;
    }
    return _ringing.stream;
  }

  @override
  void onRingingChanged(RingingAlarm? alarm) => _ringing.add(alarm);
}
