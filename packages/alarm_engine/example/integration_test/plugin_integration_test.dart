import 'package:alarm_engine/alarm_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('capabilities and checks come back from the device', (_) async {
    const engine = AlarmEngine();
    final caps = await engine.getCapabilities();
    expect(caps.platform, anyOf('android', 'ios'));
    final checks = await engine.getReliabilityChecks();
    expect(checks, isNotEmpty);
  });
}
