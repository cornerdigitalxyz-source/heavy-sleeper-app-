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

  Future<DeviceCapabilities> getCapabilities() =>
      throw UnimplementedError('getCapabilities() has not been implemented.');

  Future<List<ReliabilityCheck>> getReliabilityChecks() =>
      throw UnimplementedError(
        'getReliabilityChecks() has not been implemented.',
      );

  Future<bool> openSettingsFor(String checkId) =>
      throw UnimplementedError('openSettingsFor() has not been implemented.');

  Future<CheckState> requestAlarmAuthorization() => throw UnimplementedError(
    'requestAlarmAuthorization() has not been implemented.',
  );
}
