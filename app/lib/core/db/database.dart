import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// User-facing alarms. The ring time is always derived from the rule fields
/// (see AlarmRule), never stored as a fixed instant.
class Alarms extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get label => text().withDefault(const Constant(''))();
  IntColumn get hour => integer()();
  IntColumn get minute => integer()();

  /// Comma-separated ISO weekdays (1 = Monday). Empty = one-off.
  TextColumn get weekdays => text().withDefault(const Constant(''))();

  /// IANA zone the user set the alarm in, for example Europe/London.
  TextColumn get timeZone => text()();
  IntColumn get wakeWindowMinutes => integer().withDefault(const Constant(0))();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  IntColumn get profileId =>
      integer().nullable().references(EscalationProfiles, #id)();

  /// JSON challenge configuration.
  TextColumn get challenge => text().withDefault(const Constant('{}'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class EscalationProfiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();

  /// JSON list of stages.
  TextColumn get stages => text()();
}

/// One scheduled occurrence of an alarm and the OS request ids behind it.
class AlarmInstances extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get alarmId => integer().references(Alarms, #id)();
  DateTimeColumn get plannedAt => dateTime()();
  TextColumn get osRequestIds => text().withDefault(const Constant(''))();

  /// scheduled, ringing, dismissed, missed, cancelled
  TextColumn get state => text()();
}

class AlarmEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get instanceId => integer().references(AlarmInstances, #id)();

  /// fired, stage, snooze, challenge_started, challenge_passed, dismissed, missed
  TextColumn get type => text()();
  IntColumn get stage => integer().nullable()();
  DateTimeColumn get at => dateTime()();
}

class SleepSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get start => dateTime()();
  DateTimeColumn get end => dateTime()();

  /// manual, phone, healthkit, health_connect
  TextColumn get source => text()();

  /// True when duration came from a wearable or the user; false when estimated.
  BoolColumn get durationMeasured => boolean()();
}

class DisturbanceEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId => integer().references(SleepSessions, #id)();

  /// snore, cough, noise, movement
  TextColumn get type => text()();
  DateTimeColumn get start => dateTime()();
  IntColumn get durationSeconds => integer()();
  RealColumn get confidence => real()();
}

/// Simple key-value preferences.
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Sound mixes the user saved. volumes is JSON: {"rain": 0.8, ...}.
@DataClassName('SavedMix')
class SoundMixes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  TextColumn get volumesJson => text()();
  DateTimeColumn get createdAt => dateTime()();
}

@DriftDatabase(
  tables: [
    Alarms,
    EscalationProfiles,
    AlarmInstances,
    AlarmEvents,
    SleepSessions,
    DisturbanceEvents,
    AppSettings,
    SoundMixes,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'heavy_sleeper'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(soundMixes);
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  // ------------------------------------------------------------ settings

  Future<String?> getSetting(String key) async {
    final row = await (select(
      appSettings,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Stream<String?> watchSetting(String key) =>
      (select(appSettings)..where((t) => t.key.equals(key)))
          .watchSingleOrNull()
          .map((row) => row?.value);

  Future<void> setSetting(String key, String value) => into(
    appSettings,
  ).insertOnConflictUpdate(AppSettingsCompanion.insert(key: key, value: value));

  // ------------------------------------------------------------ sound mixes

  Stream<List<SavedMix>> watchSoundMixes() => (select(
    soundMixes,
  )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();

  Future<int> saveSoundMix(String name, String volumesJson) =>
      into(soundMixes).insert(
        SoundMixesCompanion.insert(
          name: name,
          volumesJson: volumesJson,
          createdAt: DateTime.now(),
        ),
      );

  Future<void> deleteSoundMix(int id) =>
      (delete(soundMixes)..where((t) => t.id.equals(id))).go();

  // ------------------------------------------------------------ alarms

  Stream<List<Alarm>> watchEnabledAlarms() =>
      (select(alarms)..where((t) => t.enabled.equals(true))).watch();

  // ------------------------------------------------------------ sleep

  Stream<List<SleepSession>> watchRecentSleep({int days = 14}) {
    final since = DateTime.now().subtract(Duration(days: days));
    return (select(sleepSessions)
          ..where((t) => t.end.isBiggerOrEqualValue(since))
          ..orderBy([(t) => OrderingTerm.asc(t.end)]))
        .watch();
  }
}
