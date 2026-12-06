import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers/providers.dart';
import '../../core/theme/app_theme.dart';
import '../alarm/alarm_format.dart';
import '../insights/domain/sleep_stats.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alarms = ref.watch(enabledAlarmsProvider);
    final sleep = ref.watch(recentSleepProvider);
    final reliability = ref.watch(overallReliabilityProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tonight')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ReliabilityBanner(state: reliability),
          const SizedBox(height: 12),
          _InfoCard(
            icon: Icons.alarm,
            title: 'Next wake-up',
            body: alarms.when(
              data: (list) {
                if (list.isEmpty) {
                  return 'No alarms set. Add one in the Alarm tab.';
                }
                final next = list
                    .map(nextRingOf)
                    .reduce((a, b) => a.isBefore(b) ? a : b);
                return '${hhmm(next.hour, next.minute)}, '
                    '${describeCountdown(next.difference(DateTime.now()))}';
              },
              loading: () => '...',
              error: (e, _) => 'Could not load alarms.',
            ),
            onTap: () => context.go('/alarm'),
          ),
          const SizedBox(height: 12),
          const _InfoCard(
            icon: Icons.bedtime_outlined,
            title: 'Next bedtime',
            body: 'Set a wake-up time and sleep goal to get a bedtime.',
          ),
          const SizedBox(height: 12),
          _InfoCard(
            icon: Icons.insights_outlined,
            title: 'Last night and consistency',
            body: sleep.when(
              data: (sessions) {
                if (sessions.isEmpty) return 'No sleep data yet.';
                final nights = [
                  for (final s in sessions)
                    NightRecord(bedtime: s.start, wake: s.end),
                ];
                final last = nights.last.duration;
                final score = consistencyScore(nights);
                final h = last.inHours, m = last.inMinutes % 60;
                return 'Last night: ${h}h ${m}m. Consistency: '
                    '${score == null ? 'needs 3 nights' : '$score/100'}.';
              },
              loading: () => '...',
              error: (e, _) => 'Could not load sleep data.',
            ),
          ),
        ],
      ),
    );
  }
}

class _ReliabilityBanner extends StatelessWidget {
  const _ReliabilityBanner({required this.state});
  final AsyncValue<OverallReliability> state;

  @override
  Widget build(BuildContext context) {
    final (color, text) = state.when(
      data: (s) => switch (s) {
        OverallReliability.ready => (AppColors.good, 'Alarm setup: ready'),
        OverallReliability.needsAttention => (
          AppColors.amber,
          'Alarm setup: needs attention',
        ),
        OverallReliability.blocked => (
          AppColors.danger,
          'Alarm setup: alarms may not ring',
        ),
      },
      loading: () =>
          (Theme.of(context).disabledColor, 'Checking alarm setup...'),
      error: (e, _) => (AppColors.amber, 'Could not check alarm setup'),
    );
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => context.push('/reliability'),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppTheme.largeTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Icon(Icons.circle, size: 14, color: color),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.body,
    this.onTap,
  });
  final IconData icon;
  final String title;
  final String body;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(body),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
