import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'guided_player.dart';
import 'guided_scripts.dart';

class GuidedScreen extends ConsumerWidget {
  const GuidedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(guidedProvider);
    final controller = ref.read(guidedProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Relax and stories')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (state.script != null) ...[
            _NowReading(state: state, onStop: controller.stop),
            const SizedBox(height: 16),
          ],
          Text(
            'Read aloud by your phone\'s built-in voice. Keep Wakara open '
            'while a session plays. Your sleep sounds keep playing underneath.',
            style: theme.textTheme.bodyMedium,
          ),
          for (final kind in GuidedKind.values) ...[
            const SizedBox(height: 20),
            Text(kind.label, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final s in guidedScripts.where((s) => s.kind == kind))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    title: Text(s.title),
                    subtitle: Text(
                      '${s.summary}\nAbout ${(s.estimatedLength.inSeconds / 60).ceil()} min',
                    ),
                    isThreeLine: true,
                    trailing: const Icon(Icons.play_circle_outline, size: 32),
                    onTap: () => controller.start(s),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _NowReading extends StatelessWidget {
  const _NowReading({required this.state, required this.onStop});

  final GuidedState state;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final script = state.script!;
    final line = state.lineIndex < script.lines.length
        ? script.lines[state.lineIndex].text
        : 'Finished. Goodnight.';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(script.title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: state.lineIndex / script.lines.length,
            ),
            const SizedBox(height: 16),
            Text(line, style: theme.textTheme.bodyLarge),
            if (state.error != null) ...[
              const SizedBox(height: 12),
              Text(
                state.error!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (state.playing)
              FilledButton.icon(
                onPressed: onStop,
                icon: const Icon(Icons.stop),
                label: const Text('Stop'),
              ),
          ],
        ),
      ),
    );
  }
}
