import 'package:alarm_engine/alarm_engine.dart';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../core/db/database.dart';
import 'alarm_spec_builder.dart';

/// Result of trying to hand an alarm to the OS.
sealed class ScheduleResult {
  const ScheduleResult();
}

class Scheduled extends ScheduleResult {
  const Scheduled(this.nextRing);
  final DateTime nextRing;
}

class NotScheduled extends ScheduleResult {
  const NotScheduled(this.reason);
  final String reason;
}

/// Keeps the database (what the user wants) and the native engine (what the
/// OS will ring) in step.
class AlarmService {
  AlarmService(this._db, this._engine);

  final AppDatabase _db;
  final AlarmEngine _engine;

  Future<int> create({
    required int hour,
    required int minute,
    required Set<int> weekdays,
    required String label,
    required AlarmOptions options,
  }) => _db
      .into(_db.alarms)
      .insert(
        AlarmsCompanion.insert(
          hour: hour,
          minute: minute,
          weekdays: Value(encodeWeekdays(weekdays)),
          label: Value(label),
          timeZone: tz.local.name,
          challenge: Value(options.toJson()),
        ),
      );

  Future<void> update(Alarm alarm) => _db.update(_db.alarms).replace(alarm);

  Future<Alarm?> byId(int id) =>
      (_db.select(_db.alarms)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> delete(int id) async {
    await _engine.cancel(id);
    await (_db.delete(_db.alarms)..where((t) => t.id.equals(id))).go();
  }

  /// Hands the alarm to the OS (or removes it when disabled).
  Future<ScheduleResult> apply(int id) async {
    final alarm = await byId(id);
    if (alarm == null) return const NotScheduled('Alarm not found');
    if (!alarm.enabled) {
      await _engine.cancel(id);
      return const NotScheduled('Alarm is off');
    }
    try {
      return Scheduled(await _engine.schedule(buildSpec(alarm)));
    } on PlatformException catch (e) {
      return NotScheduled(_explain(e));
    }
  }

  /// Run at start-up and on resume: schedules alarms the OS lost and removes
  /// ones the user turned off. Does not disturb alarms already scheduled.
  Future<List<String>> reconcile() async {
    final problems = <String>[];
    final List<int> native;
    try {
      native = await _engine.scheduledAlarmIds();
    } on PlatformException catch (e) {
      return [_explain(e)];
    }
    final enabled = await (_db.select(
      _db.alarms,
    )..where((t) => t.enabled.equals(true))).get();
    final enabledIds = enabled.map((a) => a.id).toSet();
    for (final alarm in enabled) {
      if (native.contains(alarm.id)) continue;
      final r = await apply(alarm.id);
      if (r is NotScheduled) problems.add(r.reason);
    }
    for (final id in native) {
      if (!enabledIds.contains(id)) await _engine.cancel(id);
    }
    return problems;
  }

  Future<ScheduleResult> testIn({int seconds = 60}) async {
    final options = const AlarmOptions(maxSnoozes: 0);
    final fake = Alarm(
      id: testAlarmId,
      label: 'Test alarm',
      hour: 0,
      minute: 0,
      weekdays: '',
      timeZone: tz.local.name,
      wakeWindowMinutes: 0,
      enabled: true,
      challenge: options.toJson(),
      createdAt: DateTime.now(),
    );
    try {
      await _engine.scheduleTest(buildSpec(fake), seconds: seconds);
      return Scheduled(DateTime.now().add(Duration(seconds: seconds)));
    } on PlatformException catch (e) {
      return NotScheduled(_explain(e));
    }
  }

  /// Records the outcome of a ringing occurrence for later insights.
  /// Never throws: logging must not block stopping an alarm.
  Future<void> recordOutcome(RingingAlarm ringing, String outcome) async {
    if (ringing.alarmId == testAlarmId) return;
    try {
      // The alarm may have been deleted while it was ringing.
      if (await byId(ringing.alarmId) == null) return;
      await _record(ringing, outcome);
    } catch (_) {
      // Ignore: insights lose one data point, the user is not affected.
    }
  }

  Future<void> _record(RingingAlarm ringing, String outcome) async {
    await _db.transaction(() async {
      final instanceId = await _db
          .into(_db.alarmInstances)
          .insert(
            AlarmInstancesCompanion.insert(
              alarmId: ringing.alarmId,
              plannedAt: DateTime.fromMillisecondsSinceEpoch(
                ringing.ringAtEpochMs,
              ),
              state: outcome,
            ),
          );
      await _db
          .into(_db.alarmEvents)
          .insert(
            AlarmEventsCompanion.insert(
              instanceId: instanceId,
              type: outcome,
              stage: Value(ringing.currentStage),
              at: DateTime.now(),
            ),
          );
    });
  }

  static const testAlarmId = 999999;

  String _explain(PlatformException e) => switch (e.code) {
    'exact_alarm_denied' => 'Android has blocked exact alarms for this app. Open Alarm reliability to fix it.',
    'alarm_denied' =>
      'Alarm permission is off. Open Alarm reliability to fix it.',
    'unsupported' => 'Alarms need iOS 26 or later on iPhone.',
    _ => 'Could not schedule the alarm (${e.code}).',
  };
}
