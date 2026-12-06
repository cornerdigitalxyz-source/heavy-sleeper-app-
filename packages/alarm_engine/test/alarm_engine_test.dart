import 'package:alarm_engine/alarm_engine.dart';
import 'package:alarm_engine/alarm_engine_pigeon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class FakeAlarmEnginePlatform extends AlarmEnginePlatform
    with MockPlatformInterfaceMixin {
  final opened = <String>[];

  @override
  Future<DeviceCapabilities> getCapabilities() async => DeviceCapabilities(
    platform: 'android',
    osVersion: '16',
    sdkInt: 36,
    manufacturer: 'Google',
    model: 'Pixel',
    hasFlash: true,
    hasVibrator: true,
    hasAmplitudeControl: true,
    hasAccelerometer: true,
    hasGyroscope: true,
    hasProximity: true,
    hasLightSensor: true,
    hasStepCounter: true,
    hasMicrophone: true,
    alarmKitAvailable: false,
  );

  @override
  Future<List<ReliabilityCheck>> getReliabilityChecks() async => [
    ReliabilityCheck(
      id: 'exact_alarm',
      state: CheckState.blocked,
      canOpenSettings: true,
    ),
  ];

  @override
  Future<bool> openSettingsFor(String checkId) async {
    opened.add(checkId);
    return true;
  }

  @override
  Future<CheckState> requestAlarmAuthorization() async => CheckState.blocked;
}

void main() {
  test('Pigeon implementation is the default instance', () {
    expect(AlarmEnginePlatform.instance, isA<PigeonAlarmEngine>());
  });

  test('AlarmEngine forwards to the platform instance', () async {
    final fake = FakeAlarmEnginePlatform();
    AlarmEnginePlatform.instance = fake;
    const engine = AlarmEngine();

    expect((await engine.getCapabilities()).platform, 'android');
    final checks = await engine.getReliabilityChecks();
    expect(checks.single.state, CheckState.blocked);
    expect(await engine.openSettingsFor('exact_alarm'), isTrue);
    expect(fake.opened, ['exact_alarm']);
  });
}
