import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers/providers.dart';
import '../../shared/widgets/phase_placeholder.dart';
import '../alarm/alarm_format.dart';
import 'sounds/mixer_controller.dart';
import 'sounds/sound_catalog.dart';
import 'sounds/sound_mix.dart';

final savedMixesProvider = StreamProvider(
  (ref) => ref.watch(databaseProvider).watchSoundMixes(),
);

class SleepScreen extends ConsumerWidget {
  const SleepScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Sleep')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _NowPlayingCard(),
          const SizedBox(height: 20),
          Text('Sounds', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Tap to add or remove. Mix as many as you like.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          const _SoundGrid(),
          const SizedBox(height: 20),
          const _MixesSection(),
          const SizedBox(height: 20),
          Text('Wind down', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.self_improvement),
              title: const Text('Breathing exercises'),
              subtitle: const Text('Slow exhale, 4-7-8 and box breathing'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/sleep/breathing'),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.auto_stories_outlined),
              title: const Text('Relaxation, meditation and stories'),
              subtitle: const Text('Read aloud by your phone\'s voice'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/sleep/guided'),
            ),
          ),
          const SizedBox(height: 12),
          const PhasePlaceholder(
            icon: Icons.mic_none,
            title: 'Night sound monitoring (opt-in)',
            description:
                'On-device detection of snoring, coughing and noise. No raw '
                'audio leaves the phone.',
            plannedFor: 'the sensor and health phase',
          ),
        ],
      ),
    );
  }
}

class _NowPlayingCard extends ConsumerWidget {
  const _NowPlayingCard();

  static const _timerChoices = [15, 30, 45, 60, 90];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(mixerProvider);
    final mixer = ref.read(mixerProvider.notifier);
    final theme = Theme.of(context);

    String? endsText;
    if (s.endsAt != null) {
      final t = s.endsAt!;
      endsText = 'Stops at ${hhmm(t.hour, t.minute)}';
      if (s.timerEnd == null || t.isBefore(s.timerEnd!)) {
        endsText += ', one minute before your alarm';
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.title, style: theme.textTheme.titleLarge),
                      Text(
                        s.isEmpty
                            ? 'Pick sounds or a mix below.'
                            : SoundMix(name: '', volumes: s.volumes).describe(),
                        style: theme.textTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                IconButton.filled(
                  key: const Key('mixer-play'),
                  iconSize: 36,
                  tooltip: s.playing ? 'Pause' : 'Play',
                  onPressed: s.isEmpty ? null : mixer.togglePlay,
                  icon: Icon(s.playing ? Icons.pause : Icons.play_arrow),
                ),
              ],
            ),
            if (s.message != null) ...[
              const SizedBox(height: 8),
              Text(
                s.message!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.secondary,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.volume_down, size: 20),
                Expanded(
                  child: Slider(
                    value: s.master,
                    onChanged: mixer.setMaster,
                    semanticFormatterCallback: (v) =>
                        'Overall volume ${(v * 100).round()} percent',
                  ),
                ),
                const Icon(Icons.volume_up, size: 20),
              ],
            ),
            Text('Sleep timer', style: theme.textTheme.labelLarge),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                ChoiceChip(
                  label: const Text('Off'),
                  selected: s.timerLength == null,
                  onSelected: (_) => mixer.setTimer(null),
                ),
                for (final m in _timerChoices)
                  ChoiceChip(
                    label: Text(
                      m < 60 ? '$m min' : '${m / 60} h'.replaceAll('.0', ''),
                    ),
                    selected: s.timerLength == Duration(minutes: m),
                    onSelected: (_) => mixer.setTimer(Duration(minutes: m)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('Fade out over', style: theme.textTheme.bodyMedium),
                const SizedBox(width: 12),
                DropdownButton<int>(
                  value: s.fade.inMinutes,
                  items: [
                    for (final m in const [1, 5, 10, 20])
                      DropdownMenuItem(value: m, child: Text('$m min')),
                  ],
                  onChanged: (m) {
                    if (m != null) mixer.setFade(Duration(minutes: m));
                  },
                ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Stop before my alarm'),
              subtitle: const Text(
                'Fades out and stops one minute before your next alarm.',
              ),
              value: s.stopBeforeAlarm,
              onChanged: mixer.setStopBeforeAlarm,
            ),
            if (endsText != null)
              Text(endsText, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _SoundGrid extends ConsumerWidget {
  const _SoundGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(mixerProvider);
    final mixer = ref.read(mixerProvider.notifier);
    final theme = Theme.of(context);

    return Column(
      children: [
        for (final sound in sleepSounds)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              color: s.volumes.containsKey(sound.id)
                  ? theme.colorScheme.primary.withValues(alpha: 0.14)
                  : null,
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(sound.icon),
                    title: Text(sound.name),
                    subtitle: Text(sound.description),
                    trailing: Icon(
                      s.volumes.containsKey(sound.id)
                          ? Icons.check_circle
                          : Icons.add_circle_outline,
                      color: theme.colorScheme.primary,
                    ),
                    onTap: () => mixer.toggleSound(sound.id),
                  ),
                  if (s.volumes.containsKey(sound.id))
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
                      child: Slider(
                        value: s.volumes[sound.id]!,
                        onChanged: (v) => mixer.setVolume(sound.id, v),
                        semanticFormatterCallback: (v) =>
                            '${sound.name} volume ${(v * 100).round()} percent',
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _MixesSection extends ConsumerWidget {
  const _MixesSection();

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final s = ref.read(mixerProvider);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _NameDialog(initial: s.mixName ?? ''),
    );
    if (name == null || name.trim().isEmpty) return;
    final mix = SoundMix(name: name.trim(), volumes: s.volumes);
    await ref.read(databaseProvider).saveSoundMix(mix.name, mix.encode());
    await ref.read(mixerProvider.notifier).loadMix(mix, startPlaying: false);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(mixerProvider);
    final saved = ref.watch(savedMixesProvider).value ?? const [];
    final mixer = ref.read(mixerProvider.notifier);

    Widget tile(SoundMix mix, {VoidCallback? onDelete}) => Card(
      child: ListTile(
        title: Text(mix.name),
        subtitle: Text(mix.describe()),
        onTap: () => mixer.loadMix(mix),
        trailing: onDelete == null
            ? const Icon(Icons.play_arrow)
            : IconButton(
                tooltip: 'Delete ${mix.name}',
                icon: const Icon(Icons.delete_outline),
                onPressed: onDelete,
              ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('Mixes', style: theme.textTheme.titleMedium)),
            TextButton.icon(
              onPressed: s.isEmpty ? null : () => _save(context, ref),
              icon: const Icon(Icons.bookmark_add_outlined),
              label: const Text('Save current mix'),
            ),
          ],
        ),
        if (saved.isNotEmpty) ...[
          Text('Yours', style: theme.textTheme.labelLarge),
          const SizedBox(height: 6),
          for (final row in saved)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: tile(
                SoundMix.fromJson({
                  'name': row.name,
                  'volumes': SoundMix.tryDecode(row.volumesJson)?.volumes ?? {},
                }),
                onDelete: () =>
                    ref.read(databaseProvider).deleteSoundMix(row.id),
              ),
            ),
          const SizedBox(height: 8),
        ],
        Text('Starting points', style: theme.textTheme.labelLarge),
        const SizedBox(height: 6),
        for (final mix in builtInMixes)
          Padding(padding: const EdgeInsets.only(bottom: 8), child: tile(mix)),
      ],
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initial});
  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Name this mix'),
    content: TextField(
      controller: _controller,
      autofocus: true,
      maxLength: 60,
      decoration: const InputDecoration(hintText: 'For example, Rainy cabin'),
      onSubmitted: (v) => Navigator.pop(context, v),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _controller.text),
        child: const Text('Save'),
      ),
    ],
  );
}
