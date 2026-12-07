import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../voice/speaker.dart';
import 'breathing.dart';

enum BreathCueMode { chime, voice, off }

extension BreathCueModeLabel on BreathCueMode {
  String get label => switch (this) {
    BreathCueMode.chime => 'Chimes',
    BreathCueMode.voice => 'Voice',
    BreathCueMode.off => 'Silent',
  };
}

/// Plays a short sound at each change of breathing phase.
abstract class BreathCues {
  /// Never throws; reports a problem through the returned future's value
  /// (false when the sound could not play).
  Future<bool> cue(BreathPhase phase, BreathCueMode mode);
  Future<void> dispose();
}

class DeviceBreathCues implements BreathCues {
  DeviceBreathCues(this._speaker);

  final Speaker _speaker;
  final _players = <BreathPhase, AudioPlayer>{};
  bool _sessionReady = false;

  static String _asset(BreathPhase p) => switch (p) {
    BreathPhase.inhale => 'assets/cues/breathe_in.wav',
    BreathPhase.exhale => 'assets/cues/breathe_out.wav',
    BreathPhase.holdFull || BreathPhase.holdEmpty => 'assets/cues/hold.wav',
  };

  static String _words(BreathPhase p) => switch (p) {
    BreathPhase.inhale => 'Breathe in',
    BreathPhase.holdFull => 'Hold',
    BreathPhase.exhale => 'Breathe out',
    BreathPhase.holdEmpty => 'Rest',
  };

  Future<AudioPlayer> _player(BreathPhase p) async {
    final key = p == BreathPhase.holdEmpty ? BreathPhase.holdFull : p;
    final existing = _players[key];
    if (existing != null) return existing;
    if (!_sessionReady) {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
      await session.setActive(true);
      _sessionReady = true;
    }
    final player = AudioPlayer(handleInterruptions: false);
    _players[key] = player;
    await player.setAsset(_asset(key));
    return player;
  }

  @override
  Future<bool> cue(BreathPhase phase, BreathCueMode mode) async {
    try {
      switch (mode) {
        case BreathCueMode.off:
          return true;
        case BreathCueMode.chime:
          final p = await _player(phase);
          await p.seek(Duration.zero);
          unawaited(p.play()); // completes only when playback ends
          return true;
        case BreathCueMode.voice:
          await _speaker.stop();
          await _speaker.speak(_words(phase));
          return true;
      }
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> dispose() async {
    for (final p in _players.values) {
      await p.dispose();
    }
    _players.clear();
  }
}

final breathCuesProvider = Provider<BreathCues>((ref) {
  final cues = DeviceBreathCues(ref.read(speakerProvider));
  ref.onDispose(cues.dispose);
  return cues;
});
