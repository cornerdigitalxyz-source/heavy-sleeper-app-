import 'package:alarm_engine/alarm_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers/providers.dart';
import '../../core/theme/app_theme.dart';
import 'reliability_copy.dart';

class ReliabilityScreen extends ConsumerStatefulWidget {
  const ReliabilityScreen({super.key});

  @override
  ConsumerState<ReliabilityScreen> createState() => _ReliabilityScreenState();
}

class _ReliabilityScreenState extends ConsumerState<ReliabilityScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // The user usually comes back from system settings, so re-check on resume.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(reliabilityChecksProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final checks = ref.watch(reliabilityChecksProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Alarm reliability')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(reliabilityChecksProvider.future),
        child: checks.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(
            padding: const EdgeInsets.all(20),
            children: [Text('Could not read the phone\'s settings: $e')],
          ),
          data: (list) {
            final sorted = [...list]
              ..sort((a, b) => severity(a.state).compareTo(severity(b.state)));
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _Summary(overall: summariseChecks(list)),
                const SizedBox(height: 16),
                for (final c in sorted) ...[
                  _CheckTile(check: c),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 8),
                Text(
                  'No app can guarantee an alarm if the phone is switched off, '
                  'out of battery, or the app is uninstalled.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.overall});
  final OverallReliability overall;

  @override
  Widget build(BuildContext context) {
    final (color, title, body) = switch (overall) {
      OverallReliability.ready => (
        AppColors.good,
        'Ready to wake you',
        'Every setting this app can check is in place.',
      ),
      OverallReliability.needsAttention => (
        AppColors.amber,
        'Alarms will ring, with limits',
        'Fix the items marked "Check" to get the full wake-up sequence.',
      ),
      OverallReliability.blocked => (
        AppColors.danger,
        'Alarms may not ring',
        'Fix the items marked "Fix now" before relying on this app.',
      ),
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(Icons.circle, color: color, size: 18),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(body),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckTile extends ConsumerWidget {
  const _CheckTile({required this.check});
  final ReliabilityCheck check;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final copy = copyFor(check);
    final color = switch (check.state) {
      CheckState.ok => AppColors.good,
      CheckState.warning || CheckState.unknown => AppColors.amber,
      CheckState.blocked => AppColors.danger,
      CheckState.notApplicable => Theme.of(context).disabledColor,
    };
    final needsAction =
        check.state != CheckState.ok && check.state != CheckState.notApplicable;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    copy.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  stateLabel(check.state),
                  style: TextStyle(color: color, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            if (copy.why.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(copy.why),
            ],
            if (needsAction) ...[
              const SizedBox(height: 6),
              Text(
                copy.fix,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ],
            if (needsAction && check.canOpenSettings) ...[
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () =>
                    ref.read(alarmEngineProvider).openSettingsFor(check.id),
                child: const Text('Open settings'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
