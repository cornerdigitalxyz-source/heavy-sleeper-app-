import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'guided_scripts.dart';

/// Reads text aloud. Behind an interface so sessions can be tested.
abstract class Speaker {
  /// Completes when the text has been spoken (or speaking was stopped).
  Future<void> speak(String text);
  Future<void> stop();
}

/// Uses the phone's built-in text-to-speech voice. Wakara sends no text to
/// any server; some Android voice engines may use their own online voices if
/// the user chose one in system settings.
class DeviceSpeaker implements Speaker {
  final _tts = FlutterTts();
  bool _ready = false;

  Future<void> _setUp() async {
    if (_ready) return;
    await _tts.awaitSpeakCompletion(true);
    await _tts.setSpeechRate(0.4); // slow and calm
    await _tts.setPitch(0.95);
    await _tts.setVolume(1.0);
    // iOS: share the app's audio session with the sleep sounds and keep it
    // active between lines, so background sounds are not cut off.
    await _tts.setSharedInstance(true);
    await _tts.autoStopSharedSession(false);
    _ready = true;
  }

  @override
  Future<void> speak(String text) async {
    await _setUp();
    await _tts.speak(text);
  }

  @override
  Future<void> stop() => _tts.stop();
}

final speakerProvider = Provider<Speaker>((ref) => DeviceSpeaker());

/// Lets tests skip the pauses between lines.
final guidedPauseScaleProvider = Provider<double>((ref) => 1.0);

class GuidedState {
  const GuidedState({this.script, this.lineIndex = 0, this.playing = false});
  final GuidedScript? script;
  final int lineIndex;
  final bool playing;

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
        // A missing voice should not crash the session; show the text.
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
