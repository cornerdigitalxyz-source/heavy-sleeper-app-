import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Thrown when the phone cannot speak: no text-to-speech engine, no English
/// voice, or the engine reported an error.
class SpeakerUnavailable implements Exception {
  const SpeakerUnavailable(this.reason);
  final String reason;
  @override
  String toString() => 'SpeakerUnavailable: $reason';
}

/// Reads text aloud. Behind an interface so sessions can be tested.
abstract class Speaker {
  /// Completes when the text has been spoken (or speaking was stopped).
  /// Throws [SpeakerUnavailable] if the phone cannot speak.
  Future<void> speak(String text);
  Future<void> stop();
}

/// Uses the phone's built-in text-to-speech voice. Wakara sends no text to
/// any server; some Android voice engines may use their own online voices if
/// the user chose one in system settings.
class DeviceSpeaker implements Speaker {
  final _tts = FlutterTts();
  Future<void>? _setUp;
  Completer<void>? _current;

  Future<void> _prepare() async {
    // Completion and errors come back through these handlers, so a failed
    // utterance can never leave a session waiting forever.
    _tts.setCompletionHandler(() => _finish());
    _tts.setCancelHandler(() => _finish());
    _tts.setErrorHandler(
      (msg) => _finish(SpeakerUnavailable('speech error: $msg')),
    );
    await _tts.awaitSpeakCompletion(true);
    await _tts.setVolume(1.0);
    await _tts.setPitch(0.95);
    if (Platform.isIOS) {
      // iOS only: share the app's audio session with the sleep sounds and
      // keep it active between lines, so background sounds are not cut off.
      // (Android has no such calls; invoking them there fails.)
      await _tts.setSharedInstance(true);
      await _tts.autoStopSharedSession(false);
      await _tts.setSpeechRate(0.42);
    } else {
      await _tts.setSpeechRate(0.4);
    }
    await _chooseEnglish();
  }

  Future<void> _chooseEnglish() async {
    for (final lang in const ['en-GB', 'en-US', 'en-AU', 'en-IE', 'en']) {
      try {
        final ok = await _tts.isLanguageAvailable(lang);
        if (ok == true) {
          await _tts.setLanguage(lang);
          return;
        }
      } catch (_) {
        // Some engines do not answer; try the next one or keep the default.
      }
    }
  }

  void _finish([Object? error]) {
    final c = _current;
    _current = null;
    if (c == null || c.isCompleted) return;
    error == null ? c.complete() : c.completeError(error);
  }

  @override
  Future<void> speak(String text) async {
    try {
      await (_setUp ??= _prepare());
    } catch (e) {
      _setUp = null;
      throw SpeakerUnavailable('setup failed: $e');
    }
    _finish(); // never leave an older line waiting
    final done = _current = Completer<void>();
    // Generous limit: about 1.5 words per second plus margin. If the engine
    // never starts (for example none is installed), give up instead of hanging.
    final words = text.split(RegExp(r'\s+')).length;
    final limit = Duration(seconds: 10 + (words / 1.5).ceil());
    final spoken = _tts.speak(text).then((r) {
      if (r != 1) throw SpeakerUnavailable('speak returned $r');
    });
    // Whichever finishes first wins; late errors from the other are ignored.
    spoken.ignore();
    done.future.ignore();
    try {
      await Future.any([spoken, done.future]).timeout(limit);
    } on TimeoutException {
      _finish();
      await _tts.stop();
      throw const SpeakerUnavailable('no voice responded');
    }
  }

  @override
  Future<void> stop() async {
    _finish();
    await _tts.stop();
  }
}

final speakerProvider = Provider<Speaker>((ref) => DeviceSpeaker());

const voiceHelp =
    'Your phone\'s voice is not available. On Android, open Settings, search '
    'for "Text-to-speech", and install or update a voice (for example '
    'Speech Services by Google) with English. Then try again.';
