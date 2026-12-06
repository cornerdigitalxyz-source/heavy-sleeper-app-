import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/database.dart';
import '../../core/providers/providers.dart';
import 'alarm_format.dart';
import 'data/alarm_service.dart';
import 'data/alarm_spec_builder.dart';

class AlarmScreen extends ConsumerWidget {
  const AlarmScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alarms = ref.watch(allAlarmsProvider);
    final problems = ref.watch(alarmSyncProblemsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alarm'),
        actions: [
          IconButton(
            tooltip: 'Alarm reliability',
            icon: const Icon(Icons.verified_outlined),
            onPressed: () => context.push('/reliability'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/alarm/new'),
        icon: const Icon(Icons.add),
        label: const Text('New alarm'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          for (final p in problems) ...[
            Card(
              color: Theme.of(context).colorScheme.errorContainer,
              child: ListTile(
                leading: const Icon(Icons.warning_amber),
                title: Text(p),
                onTap: () => context.push('/reliability'),
              ),
            ),
            const SizedBox(height: 12),
          ],
          ...alarms.when(
            loading: () => [const Center(child: CircularProgressIndicator())],
            error: (e, _) => [Text('Could not load alarms: $e')],
            data: (list) => list.isEmpty
                ? [const _EmptyState()]
                : [
                    for (final a in list) ...[
                      _AlarmTile(alarm: a),
                      const SizedBox(height: 12),
                    ],
                  ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.play_circle_outline),
            label: const Text('Test my alarm in 1 minute'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            onPressed: () async {
              final r = await ref
                  .read(alarmServiceProvider)
                  .testIn(seconds: 60);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(switch (r) {
                    Scheduled() => 'Test alarm rings in 1 minute. Lock your phone to try it.',
                    NotScheduled(:final reason) => reason,
                  }),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Column(
      children: [
        Icon(
          Icons.alarm_add,
          size: 48,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 12),
        const Text('No alarms yet'),
        const SizedBox(height: 4),
        const Text('Tap "New alarm" to set your first wake-up.'),
      ],
    ),
  );
}

class _AlarmTile extends ConsumerWidget {
  const _AlarmTile({required this.alarm});
  final Alarm alarm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final options = AlarmOptions.fromJson(alarm.challenge);
    final days = parseWeekdays(alarm.weekdays);
    final next = nextRingOf(alarm);
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => context.push('/alarm/${alarm.id}'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hhmm(alarm.hour, alarm.minute),
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: alarm.enabled ? null : theme.disabledColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [
                        if (alarm.label.isNotEmpty) alarm.label,
                        describeDays(days),
                        options.challenge.label,
                      ].join(' · '),
                    ),
                    if (alarm.enabled)
                      Text(
                        'Rings ${describeCountdown(next.difference(DateTime.now()))}',
                        style: theme.textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              Switch(
                value: alarm.enabled,
                onChanged: (on) async {
                  final service = ref.read(alarmServiceProvider);
                  await service.update(alarm.copyWith(enabled: on));
                  final r = await service.apply(alarm.id);
                  if (on && r is NotScheduled && context.mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(r.reason)));
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
