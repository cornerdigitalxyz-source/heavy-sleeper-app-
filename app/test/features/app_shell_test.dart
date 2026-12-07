import 'package:alarm_engine/alarm_engine.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heavy_sleeper/app.dart';
import 'package:heavy_sleeper/core/db/database.dart';
import 'package:heavy_sleeper/core/providers/providers.dart';
import 'package:heavy_sleeper/features/sleep/sounds/mixer_controller.dart';

import 'mixer_controller_test.dart' show FakeBackend;

import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class FakeEngine extends AlarmEngine {
  FakeEngine(this.checks, {this.ringing});
  final List<ReliabilityCheck> checks;
  final opened = <String>[];
  final scheduled = <int>[];
  final dismissed = <int>[];
  RingingAlarm? ringing;

  @override
  Future<DateTime> schedule(AlarmSpec spec) async {
    scheduled.add(spec.alarmId);
    return DateTime.now().add(const Duration(hours: 8));
  }

  @override
  Future<void> cancel(int alarmId) async => scheduled.remove(alarmId);

  @override
  Future<List<int>> scheduledAlarmIds() async => List.of(scheduled);

  @override
  Future<RingingAlarm?> getRingingAlarm() async => ringing;

  @override
  Future<void> dismiss(int alarmId) async {
    dismissed.add(alarmId);
    ringing = null;
  }

  @override
  Future<bool> snooze(int alarmId) async => false;

  @override
  Stream<RingingAlarm?> get ringingChanges => const Stream.empty();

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

  setUpAll(() {
    // Each test opens its own in-memory database.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/London'));
  });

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

  /// Lets real async work (database, plugin calls) finish between frames.
  Future<void> settleAsync(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
    }
  }

  Future<void> tallScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  Widget app(FakeEngine engine, {FakeBackend? sounds}) => ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      alarmEngineProvider.overrideWithValue(engine),
      mixerBackendProvider.overrideWithValue(sounds ?? FakeBackend()),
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
        matching: find.text('Sleep'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Not built yet'), findsWidgets);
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

  testWidgets('creating an alarm saves it and hands it to the engine', (
    tester,
  ) async {
    await tallScreen(tester);
    final engine = FakeEngine(const []);
    await tester.pumpWidget(app(engine));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Alarm'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No alarms yet'), findsOneWidget);

    await tester.tap(find.text('New alarm'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Work');
    await tester.tap(find.text('Save alarm'));
    await settleAsync(tester);

    final rows = await tester.runAsync(() => db.select(db.alarms).get());
    expect(rows, hasLength(1));
    expect(rows!.single.label, 'Work');
    expect(rows.single.weekdays, '1,2,3,4,5');
    expect(engine.scheduled, [rows.single.id]);
    expect(find.text('07:00'), findsOneWidget);
    await finish(tester);
  });

  testWidgets(
    'ringing alarm with maths challenge is dismissed only after solving',
    (tester) async {
      await tallScreen(tester);
      final engine = FakeEngine(
        const [],
        ringing: RingingAlarm(
          alarmId: 3,
          label: 'Work',
          ringAtEpochMs: DateTime(2026, 12, 7, 6, 30).millisecondsSinceEpoch,
          currentStage: 1,
          stageCount: 5,
          screenFlash: false,
          challengeType: 'math',
          challengeDifficulty: 1,
          snoozesLeft: 0,
          snoozeMinutes: 9,
        ),
      );
      await tester.pumpWidget(app(engine));
      await tester.pumpAndSettle();

      expect(find.text('06:30'), findsOneWidget);
      expect(find.text('Stage 2 of 5'), findsOneWidget);
      expect(find.textContaining('Snooze'), findsNothing);

      await tester.tap(find.textContaining('start challenge'));
      await tester.pumpAndSettle();

      // Difficulty 1 = two addition problems. Solve them by reading the question.
      for (var i = 0; i < 2; i++) {
        final question = tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => t.data ?? '')
            .firstWhere((t) => RegExp(r'^\d+ \+ \d+$').hasMatch(t));
        final parts = question.split(' + ').map(int.parse).toList();
        await tester.enterText(
          find.byType(TextField),
          '${parts[0] + parts[1]}',
        );
        await tester.tap(find.text('Check'));
        await tester.pumpAndSettle();
      }

      expect(engine.dismissed, [3]);
      expect(find.text('Stage 2 of 5'), findsNothing);
      await finish(tester);
    },
  );

  testWidgets('sleep tab mixes sounds and plays them', (tester) async {
    await tallScreen(tester);
    final sounds = FakeBackend();
    await tester.pumpWidget(app(FakeEngine(const []), sounds: sounds));
    await settleAsync(tester);
    await tester.tap(find.text('Sleep').last);
    await settleAsync(tester);

    await tester.tap(find.text('Rain'));
    await tester.tap(find.text('Ocean waves'));
    await settleAsync(tester);
    expect(find.text('Custom mix'), findsOneWidget);

    await tester.tap(find.byKey(const Key('mixer-play')));
    await settleAsync(tester);
    expect(sounds.playing, isTrue);
    expect(sounds.gains.keys.toSet(), {'rain', 'ocean_waves'});

    await tester.tap(find.byKey(const Key('mixer-play')));
    await settleAsync(tester);
    expect(sounds.playing, isFalse);
    await finish(tester);
  });
}
