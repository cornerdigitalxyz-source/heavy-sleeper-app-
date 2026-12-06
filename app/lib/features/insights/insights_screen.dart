import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/phase_placeholder.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Insights')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        PhasePlaceholder(
          icon: Icons.insights_outlined,
          title: 'Sleep debt, consistency and wake-up history',
          description: 'Charts and explainable recommendations. The calculations exist; the screens come later.',
          plannedFor: 'the personalisation phase',
        ),
      ],
    ),
  );
}
