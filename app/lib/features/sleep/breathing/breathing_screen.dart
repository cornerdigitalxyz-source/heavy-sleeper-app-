import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'breath_cues.dart';
import 'breathing.dart';

/// Paced breathing with a growing and shrinking circle, a soft chime or
/// spoken cue, and a light haptic tap at each change of phase.
class BreathingScreen extends ConsumerStatefulWidget {
  const BreathingScreen({super.key});

  @override
  ConsumerState<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends ConsumerState<BreathingScreen>
    with SingleTickerProviderStateMixin {
  BreathPattern _pattern = breathPatterns.first;
  Duration _target = const Duration(minutes: 5);
  bool _haptics = true;
  BreathCueMode _cueMode = BreathCueMode.chime;
  String? _cueProblem;

  late final Ticker _ticker = createTicker(_onTick);
  Duration _elapsed = Duration.zero;
  bool _running = false;
  bool _finished = false;
  int _lastStep = -1;

  Duration get _length => sessionLength(_pattern, _target);

  void _onTick(Duration elapsed) {
    if (elapsed >= _length) {
      _ticker.stop();
      setState(() {
        _running = false;
        _finished = true;
        _elapsed = _length;
      });
      return;
    }
    final pos = positionAt(_pattern, elapsed);
    final step = pos.cycle * _pattern.steps.length + pos.stepIndex;
    if (step != _lastStep) {
      _lastStep = step;
      if (_haptics) HapticFeedback.lightImpact();
      _playCue(pos.phase);
    }
    setState(() => _elapsed = elapsed);
  }

  Future<void> _playCue(BreathPhase phase) async {
    final mode = _cueMode;
    final ok = await ref.read(breathCuesProvider).cue(phase, mode);
    if (!ok && mounted && _cueProblem == null) {
      setState(
        () => _cueProblem = mode == BreathCueMode.voice
            ? 'Your phone\'s voice is not available. Try Chimes, or install '
                  'a text-to-speech voice in your phone\'s settings.'
            : 'The chime could not play on this phone.',
      );
    }
  }

  void _start() {
    setState(() {
      _elapsed = Duration.zero;
      _lastStep = -1;
      _running = true;
      _finished = false;
      _cueProblem = null;
    });
    _ticker.start();
  }

  void _stop() {
    _ticker.stop();
    setState(() {
      _running = false;
      _elapsed = Duration.zero;
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pos = positionAt(_pattern, _elapsed);
    final remaining = _length - _elapsed;

    return Scaffold(
      appBar: AppBar(title: const Text('Breathing')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 300,
            child: Center(
              child: _BreathCircle(
                fullness: _running ? pos.fullness : 0.35,
                label: _finished
                    ? 'Well done'
                    : _running
                    ? pos.phase.label
                    : 'Ready',
                sub: _running ? '${pos.secondsLeftInStep}' : null,
              ),
            ),
          ),
          if (_running)
            Text(
              '${remaining.inMinutes}:${(remaining.inSeconds % 60).toString().padLeft(2, '0')} left',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
          if (_cueProblem != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _cueProblem!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _running ? _stop : _start,
            icon: Icon(_running ? Icons.stop : Icons.play_arrow),
            label: Text(_running ? 'Stop' : 'Start'),
          ),
          const SizedBox(height: 24),
          if (!_running) ...[
            Text('Pattern', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            RadioGroup<String>(
              groupValue: _pattern.id,
              onChanged: (id) => setState(
                () => _pattern = breathPatterns.firstWhere((p) => p.id == id),
              ),
              child: Column(
                children: [
                  for (final p in breathPatterns)
                    RadioListTile<String>(
                      value: p.id,
                      title: Text(p.name),
                      subtitle: Text(p.summary),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text('Length', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final m in const [2, 5, 10])
                  ChoiceChip(
                    label: Text('$m min'),
                    selected: _target.inMinutes == m,
                    onSelected: (_) =>
                        setState(() => _target = Duration(minutes: m)),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Sound', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<BreathCueMode>(
              segments: [
                for (final m in BreathCueMode.values)
                  ButtonSegment(value: m, label: Text(m.label)),
              ],
              selected: {_cueMode},
              onSelectionChanged: (v) {
                setState(() {
                  _cueMode = v.first;
                  _cueProblem = null;
                });
                // Let people hear the choice straight away.
                _playCue(BreathPhase.inhale);
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Haptic tap at each change'),
              value: _haptics,
              onChanged: (v) => setState(() => _haptics = v),
            ),
            const SizedBox(height: 8),
            Text(
              'Breathing exercises help many people relax. They are not a '
              'treatment for any condition. Stop if you feel dizzy.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _BreathCircle extends StatelessWidget {
  const _BreathCircle({required this.fullness, required this.label, this.sub});

  final double fullness;
  final String label;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final size = 100 + 140 * fullness;
    final circle = Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 240,
          height: 240,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: scheme.primary.withValues(alpha: 0.25)),
          ),
        ),
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                scheme.secondary.withValues(alpha: 0.9),
                scheme.primary.withValues(alpha: 0.6),
              ],
            ),
          ),
        ),
        if (sub != null)
          Text(
            sub!,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: scheme.onPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        circle,
        const SizedBox(height: 12),
        Text(label, style: Theme.of(context).textTheme.headlineSmall),
      ],
    );
  }
}
