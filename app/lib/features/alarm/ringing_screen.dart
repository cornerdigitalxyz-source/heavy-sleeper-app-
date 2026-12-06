import 'package:alarm_engine/alarm_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers/providers.dart';
import '../../core/theme/app_theme.dart';
import 'alarm_format.dart';
import 'domain/challenges.dart';
import 'widgets/challenge_views.dart';

/// Full-screen wake-up screen. Shown over the lock screen on Android while an
/// alarm rings; on iPhone when the app is opened during the backup chain.
class RingingScreen extends ConsumerStatefulWidget {
  const RingingScreen({super.key, required this.ringing, required this.onDone});
  final RingingAlarm ringing;
  final VoidCallback onDone;

  @override
  ConsumerState<RingingScreen> createState() => _RingingScreenState();
}

class _RingingScreenState extends ConsumerState<RingingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _challengeOpen = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _syncPulse();
  }

  @override
  void didUpdateWidget(RingingScreen old) {
    super.didUpdateWidget(old);
    _syncPulse();
  }

  // A soft pulse rather than a strobe, to stay safe for photosensitive users.
  void _syncPulse() {
    if (widget.ringing.screenFlash && !_challengeOpen) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    } else {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _dismiss() async {
    setState(() => _busy = true);
    final engine = ref.read(alarmEngineProvider);
    try {
      await engine.dismiss(widget.ringing.alarmId);
    } catch (e) {
      // Keep the screen up: the alarm may still be ringing natively.
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not stop the alarm: $e')));
      return;
    }
    await ref
        .read(alarmServiceProvider)
        .recordOutcome(widget.ringing, 'dismissed');
    widget.onDone();
  }

  Future<void> _snooze() async {
    setState(() => _busy = true);
    final ok = await ref
        .read(alarmEngineProvider)
        .snooze(widget.ringing.alarmId);
    if (ok) {
      await ref
          .read(alarmServiceProvider)
          .recordOutcome(widget.ringing, 'snoozed');
      widget.onDone();
    } else if (mounted) {
      setState(() => _busy = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('No snoozes left.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.ringing;
    final theme = Theme.of(context);
    final ringAt = DateTime.fromMillisecondsSinceEpoch(r.ringAtEpochMs);
    final challenge = ChallengeType.parse(r.challengeType);

    return PopScope(
      canPop: false,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) => Scaffold(
          backgroundColor: Color.lerp(
            AppColors.night,
            AppColors.nightSurfaceHigh,
            _pulse.value,
          ),
          body: child,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: _challengeOpen
                ? Center(
                    child: SingleChildScrollView(
                      child: switch (challenge) {
                        ChallengeType.memory => MemoryChallengeView(
                          difficulty: r.challengeDifficulty,
                          onSolved: _dismiss,
                        ),
                        _ => MathChallengeView(
                          difficulty: r.challengeDifficulty,
                          onSolved: _dismiss,
                        ),
                      },
                    ),
                  )
                : Column(
                    children: [
                      const Spacer(),
                      Text(
                        hhmm(ringAt.hour, ringAt.minute),
                        style: theme.textTheme.displayLarge?.copyWith(
                          color: AppColors.moon,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        r.label.isEmpty ? 'Time to wake up' : r.label,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: AppColors.moon,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (r.stageCount > 1)
                        Text(
                          'Stage ${r.currentStage + 1} of ${r.stageCount}',
                          style: const TextStyle(color: AppColors.lavender),
                        ),
                      const Spacer(),
                      if (r.snoozesLeft > 0)
                        OutlinedButton(
                          onPressed: _busy ? null : _snooze,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(64),
                          ),
                          child: Text(
                            'Snooze ${r.snoozeMinutes} min (${r.snoozesLeft} left)',
                          ),
                        ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _busy
                            ? null
                            : challenge == ChallengeType.none
                            ? _dismiss
                            : () => setState(() {
                                _challengeOpen = true;
                                _syncPulse();
                              }),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(72),
                        ),
                        child: Text(
                          challenge == ChallengeType.none
                              ? "I'm awake"
                              : "I'm awake: start challenge",
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
