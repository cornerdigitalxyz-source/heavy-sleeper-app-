import 'dart:async';

import 'package:alarm_engine/alarm_engine.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers/providers.dart';
import 'ringing_screen.dart';

/// Sits above the whole app. Shows the ringing screen whenever the native
/// engine reports an alarm ringing (or, on iPhone, waiting for its challenge),
/// and keeps the OS schedule in step with the database on start and resume.
class RingingGate extends ConsumerStatefulWidget {
  const RingingGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<RingingGate> createState() => _RingingGateState();
}

class _RingingGateState extends ConsumerState<RingingGate>
    with WidgetsBindingObserver {
  RingingAlarm? _ringing;
  StreamSubscription<RingingAlarm?>? _sub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final engine = ref.read(alarmEngineProvider);
    _sub = engine.ringingChanges.listen((r) {
      if (mounted) setState(() => _ringing = r);
    });
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sub?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    try {
      final r = await ref.read(alarmEngineProvider).getRingingAlarm();
      if (mounted) setState(() => _ringing = r);
      final problems = await ref.read(alarmServiceProvider).reconcile();
      if (mounted) {
        ref.read(alarmSyncProblemsProvider.notifier).state = problems;
      }
      ref.invalidate(reliabilityChecksProvider);
    } on PlatformException {
      // Native side unavailable (for example in a widget test); nothing to show.
    } on MissingPluginException {
      // Same, on platforms without the plugin.
    }
  }

  @override
  Widget build(BuildContext context) {
    final ringing = _ringing;
    if (ringing == null) return widget.child;
    return Overlay(
      initialEntries: [
        OverlayEntry(
          builder: (_) => RingingScreen(
            key: ValueKey(
              'ringing-${ringing.alarmId}-${ringing.ringAtEpochMs}',
            ),
            ringing: ringing,
            onDone: () {
              if (mounted) setState(() => _ringing = null);
            },
          ),
        ),
      ],
    );
  }
}
