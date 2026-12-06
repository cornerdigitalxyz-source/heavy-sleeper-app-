import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/phase_placeholder.dart';

class SleepScreen extends StatelessWidget {
  const SleepScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sleep')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        PhasePlaceholder(
          icon: Icons.graphic_eq,
          title: 'Sleep sounds and mixer',
          description: 'White, pink and brown noise, nature sounds, layered mixes and fade-out timers.',
          plannedFor: 'the sleep management phase',
        ),
        SizedBox(height: 12),
        PhasePlaceholder(
          icon: Icons.self_improvement,
          title: 'Breathing and wind-down',
          description: 'Guided breathing with haptic pacing and an evening routine checklist.',
          plannedFor: 'the sleep management phase',
        ),
        SizedBox(height: 12),
        PhasePlaceholder(
          icon: Icons.mic_none,
          title: 'Night sound monitoring (opt-in)',
          description: 'On-device detection of snoring, coughing and noise. No raw audio leaves the phone.',
          plannedFor: 'the sensor and health phase',
        ),
      ],
    ),
  );
}
