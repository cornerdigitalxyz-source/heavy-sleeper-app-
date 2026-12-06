import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/challenges.dart';

/// Solve [MathChallenge.problemCount] problems in a row.
class MathChallengeView extends StatefulWidget {
  const MathChallengeView({
    super.key,
    required this.difficulty,
    required this.onSolved,
  });
  final int difficulty;
  final VoidCallback onSolved;

  @override
  State<MathChallengeView> createState() => _MathChallengeViewState();
}

class _MathChallengeViewState extends State<MathChallengeView> {
  late final MathChallenge _challenge = MathChallenge(
    difficulty: widget.difficulty,
  );
  late MathProblem _problem = _challenge.next();
  final _input = TextEditingController();
  int _solved = 0;
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _submit() {
    final value = int.tryParse(_input.text.trim());
    if (value == _problem.answer) {
      _solved++;
      if (_solved >= _challenge.problemCount) {
        widget.onSolved();
        return;
      }
      setState(() {
        _problem = _challenge.next();
        _error = null;
      });
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _problem = _challenge.next();
        _error = 'Not quite. Here is a new one.';
      });
    }
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Problem ${_solved + 1} of ${_challenge.problemCount}',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        Text(_problem.question, style: theme.textTheme.displayMedium),
        const SizedBox(height: 16),
        TextField(
          controller: _input,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(signed: true),
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            errorText: _error,
          ),
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
          child: const Text('Check'),
        ),
      ],
    );
  }
}

/// Remember the lit cells, then tap them all.
class MemoryChallengeView extends StatefulWidget {
  const MemoryChallengeView({
    super.key,
    required this.difficulty,
    required this.onSolved,
  });
  final int difficulty;
  final VoidCallback onSolved;

  @override
  State<MemoryChallengeView> createState() => _MemoryChallengeViewState();
}

class _MemoryChallengeViewState extends State<MemoryChallengeView> {
  late MemoryChallenge _challenge;
  final _selected = <int>{};
  bool _showing = true;
  String? _message;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  void _newRound() {
    _timer?.cancel();
    _challenge = MemoryChallenge(difficulty: widget.difficulty);
    _selected.clear();
    _showing = true;
    _timer = Timer(_challenge.showFor, () {
      if (mounted) setState(() => _showing = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tap(int cell) {
    if (_showing) return;
    if (_challenge.isWrongTap(cell)) {
      HapticFeedback.heavyImpact();
      setState(() {
        _message = 'Wrong cell. Watch the new pattern.';
        _newRound();
      });
      return;
    }
    setState(() => _selected.add(cell));
    if (_challenge.isSolvedBy(_selected)) widget.onSolved();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final n = _challenge.gridSize;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _showing
              ? 'Remember the lit squares'
              : 'Tap the ${_challenge.litCount} squares',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (_message != null)
          Text(_message!, style: TextStyle(color: scheme.error)),
        const SizedBox(height: 16),
        AspectRatio(
          aspectRatio: 1,
          child: GridView.count(
            crossAxisCount: n,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var i = 0; i < n * n; i++)
                Material(
                  color:
                      (_showing && _challenge.target.contains(i)) ||
                          _selected.contains(i)
                      ? scheme.primary
                      : scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    key: ValueKey('memory-cell-$i'),
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _tap(i),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
