import 'package:alarm_engine/alarm_engine.dart';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateProvider;

import '../../features/alarm/data/alarm_service.dart';
import '../db/database.dart';

/// Overridden in main() and in tests.
final databaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('databaseProvider must be overridden');
});

final alarmEngineProvider = Provider<AlarmEngine>((ref) => const AlarmEngine());

final capabilitiesProvider = FutureProvider<DeviceCapabilities>(
  (ref) => ref.watch(alarmEngineProvider).getCapabilities(),
);

/// Re-read with `ref.invalidate(reliabilityChecksProvider)` when the app resumes.
final reliabilityChecksProvider = FutureProvider<List<ReliabilityCheck>>(
  (ref) => ref.watch(alarmEngineProvider).getReliabilityChecks(),
);

enum OverallReliability { ready, needsAttention, blocked }

final overallReliabilityProvider = Provider<AsyncValue<OverallReliability>>((
  ref,
) {
  return ref.watch(reliabilityChecksProvider).whenData(summariseChecks);
});

OverallReliability summariseChecks(List<ReliabilityCheck> checks) {
  if (checks.any((c) => c.state == CheckState.blocked)) {
    return OverallReliability.blocked;
  }
  if (checks.any((c) => c.state == CheckState.warning)) {
    return OverallReliability.needsAttention;
  }
  return OverallReliability.ready;
}

/// Settings keys.
abstract final class SettingKeys {
  static const themeMode = 'theme_mode'; // system | dark | light
  static const analyticsOptIn = 'analytics_opt_in'; // true | false
}

final themeModeSettingProvider = StreamProvider<String>(
  (ref) => ref
      .watch(databaseProvider)
      .watchSetting(SettingKeys.themeMode)
      .map((v) => v ?? 'dark'),
);

final analyticsOptInProvider = StreamProvider<bool>(
  (ref) => ref
      .watch(databaseProvider)
      .watchSetting(SettingKeys.analyticsOptIn)
      .map((v) => v == 'true'),
);

final enabledAlarmsProvider = StreamProvider<List<Alarm>>(
  (ref) => ref.watch(databaseProvider).watchEnabledAlarms(),
);

final recentSleepProvider = StreamProvider<List<SleepSession>>(
  (ref) => ref.watch(databaseProvider).watchRecentSleep(),
);

final alarmServiceProvider = Provider<AlarmService>(
  (ref) =>
      AlarmService(ref.watch(databaseProvider), ref.watch(alarmEngineProvider)),
);

final allAlarmsProvider = StreamProvider<List<Alarm>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.alarms)..orderBy([
        (t) => OrderingTerm.asc(t.hour),
        (t) => OrderingTerm.asc(t.minute),
      ]))
      .watch();
});

/// Problems from the last reconcile (for example, permission revoked).
final alarmSyncProblemsProvider = StateProvider<List<String>>(
  (ref) => const [],
);
