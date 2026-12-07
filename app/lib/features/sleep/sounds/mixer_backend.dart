import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

import 'sound_catalog.dart';

/// Plays several looping sounds at once. Kept behind an interface so the
/// mixer logic can be tested without audio hardware.
abstract class MixerBackend {
  /// Makes the playing set match [gains] (sound id to final volume 0..1),
  /// loading new sounds and releasing removed ones.
  Future<void> apply(Map<String, double> gains);

  Future<void> play();
  Future<void> pause();

  /// Stops and releases every sound.
  Future<void> stop();

  /// Audio interruptions (calls, other apps) and the headphones being
  /// unplugged. The mixer decides what to do; players do not act alone.
  Stream<MixerInterruption> get interruptions;
}

enum MixerInterruption { began, ended, endedNoResume, headphonesUnplugged }

class JustAudioMixerBackend implements MixerBackend {
  final _players = <String, AudioPlayer>{};
  bool _playing = false;
  bool _sessionReady = false;

  Future<AudioSession> _session() async {
    final session = await AudioSession.instance;
    if (!_sessionReady) {
      // Plays in the background and through silent mode, like music.
      await session.configure(const AudioSessionConfiguration.music());
      _sessionReady = true;
    }
    return session;
  }

  @override
  Stream<MixerInterruption> get interruptions {
    late StreamController<MixerInterruption> out;
    final subs = <StreamSubscription<Object?>>[];
    out = StreamController<MixerInterruption>(
      onListen: () async {
        final session = await _session();
        subs
          ..add(
            session.interruptionEventStream.listen((e) {
              if (e.type == AudioInterruptionType.duck) return;
              out.add(
                e.begin
                    ? MixerInterruption.began
                    : (e.type == AudioInterruptionType.pause
                          ? MixerInterruption.ended
                          : MixerInterruption.endedNoResume),
              );
            }),
          )
          ..add(
            session.becomingNoisyEventStream.listen(
              (_) => out.add(MixerInterruption.headphonesUnplugged),
            ),
          );
      },
      onCancel: () async {
        for (final s in subs) {
          await s.cancel();
        }
      },
    );
    return out.stream;
  }

  @override
  Future<void> apply(Map<String, double> gains) async {
    for (final id in _players.keys.toList()) {
      if (!gains.containsKey(id)) {
        await _players.remove(id)!.dispose();
      }
    }
    for (final entry in gains.entries) {
      var player = _players[entry.key];
      if (player == null) {
        final sound = soundById(entry.key);
        if (sound == null) continue;
        player = AudioPlayer(handleInterruptions: false);
        _players[entry.key] = player;
        await player.setAsset(sound.asset);
        await player.setLoopMode(LoopMode.one);
        await player.setVolume(entry.value);
        if (_playing) _start(player);
      } else {
        await player.setVolume(entry.value);
      }
    }
  }

  // AudioPlayer.play() completes only when playback stops, so never await it.
  void _start(AudioPlayer p) => p.play();

  @override
  Future<void> play() async {
    final session = await _session();
    if (!await session.setActive(true)) return;
    _playing = true;
    _players.values.forEach(_start);
  }

  @override
  Future<void> pause() async {
    _playing = false;
    await Future.wait(_players.values.map((p) => p.pause()));
  }

  @override
  Future<void> stop() async {
    _playing = false;
    final players = _players.values.toList();
    _players.clear();
    await Future.wait(players.map((p) => p.dispose()));
  }
}
