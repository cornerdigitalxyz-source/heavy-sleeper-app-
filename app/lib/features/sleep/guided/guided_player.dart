import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../voice/speaker.dart';
import 'guided_scripts.dart';

export '../voice/speaker.dart';

/// Lets tests skip the pauses between lines.
final guidedPauseScaleProvider = Provider<double>((ref) => 1.0);

class GuidedState {
  const GuidedState({
    this.script,
    this.lineIndex = 0,
    this.playing = false,
    this.error,
  });
  final GuidedScript? script;
  final int lineIndex;
  final bool playing;

  /// Set when the phone could not speak; the session stops.
  final String? error;

  bool get finished =>
      script != null && !playing && lineIndex >= script!.lines.length;
}

final guidedProvider = NotifierProvider<GuidedController, GuidedState>(
  GuidedController.new,
);

class GuidedController extends Notifier<GuidedState> {
  int _run = 0; // bumps on stop so an older loop exits
  Completer<void>? _pause;

  @override
  GuidedState build() {
    final speaker = ref.read(speakerProvider);
    ref.onDispose(() {
      _run++;
      if (!(_pause?.isCompleted ?? true)) _pause!.complete();
      speaker.stop();
    });
    return const GuidedState();
  }

  Future<void> start(GuidedScript script) async {
    await stop();
    final run = ++_run;
    state = GuidedState(script: script, playing: true);
    final speaker = ref.read(speakerProvider);
    final scale = ref.read(guidedPauseScaleProvider);
    for (var i = 0; i < script.lines.length; i++) {
      if (run != _run) return;
      state = GuidedState(script: script, lineIndex: i, playing: true);
      final line = script.lines[i];
      try {
        await speaker.speak(line.text);
      } catch (_) {
        // Never carry on silently: stop and tell the user how to fix it.
        if (run != _run) return;
        _run++;
        state = GuidedState(script: script, lineIndex: i, error: voiceHelp);
        return;
      }
      if (run != _run) return;
      final pause = Duration(
        milliseconds: (line.pauseSeconds * 1000 * scale).round(),
      );
      _pause = Completer<void>();
      final timer = Timer(pause, () {
        if (!(_pause?.isCompleted ?? true)) _pause!.complete();
      });
      await _pause!.future;
      timer.cancel();
    }
    if (run != _run) return;
    state = GuidedState(
      script: script,
      lineIndex: script.lines.length,
      playing: false,
    );
  }

  Future<void> stop() async {
    _run++;
    if (!(_pause?.isCompleted ?? true)) _pause!.complete();
    final script = state.script;
    state = GuidedState(script: script, lineIndex: state.lineIndex);
    try {
      await ref.read(speakerProvider).stop();
    } catch (_) {}
  }
}
