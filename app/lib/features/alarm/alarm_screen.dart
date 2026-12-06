import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/phase_placeholder.dart';

class AlarmScreen extends StatelessWidget {
  const AlarmScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Alarm')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FilledButton.icon(
          onPressed: () => context.push('/reliability'),
          icon: const Icon(Icons.verified_outlined),
          label: const Text('Check alarm reliability'),
        ),
        const SizedBox(height: 16),
        const PhasePlaceholder(
          icon: Icons.alarm_add,
          title: 'Heavy-sleeper alarms',
          description: 'Weekday and weekend schedules, 5-stage escalation, backup alarms and wake-up challenges.',
          plannedFor: 'the alarm engine phase (next)',
        ),
      ],
    ),
  );
}
