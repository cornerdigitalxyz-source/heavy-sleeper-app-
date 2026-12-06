import 'package:alarm_engine/alarm_engine.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heavy_sleeper/app.dart';
import 'package:heavy_sleeper/core/db/database.dart';
import 'package:heavy_sleeper/core/providers/providers.dart';
import 'package:material_ui/material_ui.dart';

class FakeEngine extends AlarmEngine {
  FakeEngine(this.checks);
  final List<ReliabilityCheck> checks;
  final opened = <String>[];

  @override
  Future<List<ReliabilityCheck>> getReliabilityChecks() async => checks;

  @override
  Future<bool> openSettingsFor(String checkId) async {
    opened.add(checkId);
    return true;
  }

  @override
  Future<DeviceCapabilities> getCapabilities() async => DeviceCapabilities(
    platform: 'android',
    osVersion: '16',
    sdkInt: 36,
    manufacturer: 'Google',
    model: 'Pixel 9',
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
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });

  // Unmount first so Drift stream subscriptions end before the database closes.
  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  }

  Future<void> tallScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  Widget app(FakeEngine engine) => ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      alarmEngineProvider.overrideWithValue(engine),
    ],
    child: const HeavySleeperApp(),
  );

  testWidgets('home shows a blocked alarm setup and opens the fix', (
    tester,
  ) async {
    final engine = FakeEngine([
      ReliabilityCheck(
        id: 'exact_alarm',
        state: CheckState.blocked,
        canOpenSettings: true,
      ),
      ReliabilityCheck(
        id: 'battery_optimisation',
        state: CheckState.warning,
        canOpenSettings: true,
      ),
      ReliabilityCheck(
        id: 'notifications',
        state: CheckState.ok,
        canOpenSettings: true,
      ),
    ]);
    await tester.pumpWidget(app(engine));
    await tester.pumpAndSettle();

    expect(find.text('Alarm setup: alarms may not ring'), findsOneWidget);

    await tester.tap(find.text('Alarm setup: alarms may not ring'));
    await tester.pumpAndSettle();
    expect(find.text('Alarms may not ring'), findsOneWidget);
    expect(find.text('Alarms & reminders permission'), findsOneWidget);

    // Blocked item is listed first, so the first button fixes it.
    await tester.tap(find.text('Open settings').first);
    expect(engine.opened, ['exact_alarm']);
    await finish(tester);
  });

  testWidgets('all five tabs are reachable and unfinished features say so', (
    tester,
  ) async {
    await tallScreen(tester);
    await tester.pumpWidget(
      app(
        FakeEngine([
          ReliabilityCheck(
            id: 'exact_alarm',
            state: CheckState.ok,
            canOpenSettings: true,
          ),
        ]),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Alarm setup: ready'), findsOneWidget);

    for (final tab in ['Sleep', 'Alarm', 'Insights', 'Profile']) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(tab),
        ),
      );
      await tester.pumpAndSettle();
    }
    expect(find.text('Google Pixel 9'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Alarm'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Not built yet'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('theme choice is saved', (tester) async {
    await tester.pumpWidget(app(FakeEngine(const [])));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Profile'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Day (light)'));
    await tester.pumpAndSettle();
    expect(
      await tester.runAsync(() => db.getSetting(SettingKeys.themeMode)),
      'light',
    );
    await finish(tester);
  });
}
