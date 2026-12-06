import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/database.dart';
import '../../../core/providers/providers.dart';
import '../../alarm/alarm_format.dart';
import 'mixer_backend.dart';
import 'sleep_audio_handler.dart';
import 'sleep_timer.dart';
import 'sound_catalog.dart';
import 'sound_mix.dart';

final mixerBackendProvider = Provider<MixerBackend>((ref) {
  final backend = JustAudioMixerBackend();
  ref.onDispose(backend.stop);
  return backend;
});

/// Set in main() once the system media session is ready. Null in tests or
/// if the media session could not start.
final sleepAudioHandlerProvider = Provider<SleepAudioHandler?>((ref) => null);

/// Injected so timer and fade logic can be tested.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final mixerProvider = NotifierProvider<MixerController, MixerState>(
  MixerController.new,
);

abstract final class SoundSettingKeys {
  static const mix = 'sleep_sounds_mix';
  static const master = 'sleep_sounds_master';
  static const fadeMinutes = 'sleep_sounds_fade_minutes';
  static const stopBeforeAlarm = 'sleep_sounds_stop_before_alarm';
}

class MixerState {
  const MixerState({
    this.volumes = const {},
    this.master = 0.8,
    this.playing = false,
    this.mixName,
    this.timerEnd,
    this.timerLength,
    this.fade = const Duration(minutes: 5),
    this.stopBeforeAlarm = true,
    this.endsAt,
    this.gain = 1,
    this.message,
  });

  /// Sound id to its own volume (0..1).
  final Map<String, double> volumes;
  final double master;
  final bool playing;

  /// Name of the mix last loaded, cleared once the user changes it.
  final String? mixName;

  /// Sleep timer end, and the length chosen (for highlighting the choice).
  final DateTime? timerEnd;
  final Duration? timerLength;

  final Duration fade;
  final bool stopBeforeAlarm;

  /// When sound will actually stop: the timer or just before the next alarm.
  final DateTime? endsAt;

  /// Current fade multiplier.
  final double gain;

  /// A short note for the user, such as why playback stopped.
  final String? message;

  bool get isEmpty => volumes.isEmpty;

  String get title => mixName ?? (isEmpty ? 'Sleep sounds' : 'Custom mix');

  MixerState copyWith({
    Map<String, double>? volumes,
    double? master,
    bool? playing,
    String? Function()? mixName,
    DateTime? Function()? timerEnd,
    Duration? Function()? timerLength,
    Duration? fade,
    bool? stopBeforeAlarm,
    DateTime? Function()? endsAt,
    double? gain,
    String? Function()? message,
  }) => MixerState(
    volumes: volumes ?? this.volumes,
    master: master ?? this.master,
    playing: playing ?? this.playing,
    mixName: mixName == null ? this.mixName : mixName(),
    timerEnd: timerEnd == null ? this.timerEnd : timerEnd(),
    timerLength: timerLength == null ? this.timerLength : timerLength(),
    fade: fade ?? this.fade,
    stopBeforeAlarm: stopBeforeAlarm ?? this.stopBeforeAlarm,
    endsAt: endsAt == null ? this.endsAt : endsAt(),
    gain: gain ?? this.gain,
    message: message == null ? this.message : message(),
  );
}

class MixerController extends Notifier<MixerState> {
  static const defaultVolume = 0.6;

  Timer? _ticker;
  StreamSubscription<Object?>? _ringingSub;
  StreamSubscription<MixerInterruption>? _interruptSub;
  DateTime? _nextAlarm;
  bool _resumeAfterInterruption = false;

  MixerBackend get _backend => ref.read(mixerBackendProvider);
  SleepAudioHandler? get _handler => ref.read(sleepAudioHandlerProvider);
  DateTime _now() => ref.read(clockProvider)();

  @override
  MixerState build() {
    ref.onDispose(() {
      _ticker?.cancel();
      _ringingSub?.cancel();
      _interruptSub?.cancel();
    });

    // An alarm always wins: stop sounds the moment one starts ringing.
    try {
      _ringingSub = ref.read(alarmEngineProvider).ringingChanges.listen((r) {
        if (r != null && state.playing) {
          stop(message: 'Stopped because your alarm is ringing.');
        }
      }, onError: (_) {});
    } catch (_) {
      // No alarm engine on this platform (host tests); nothing to watch.
    }

    DateTime? soonest(List<Alarm>? alarms) => alarms == null || alarms.isEmpty
        ? null
        : alarms.map(nextRingOf).reduce((a, b) => a.isBefore(b) ? a : b);
    _nextAlarm = soonest(ref.read(enabledAlarmsProvider).value);
    ref.listen(enabledAlarmsProvider, (_, next) {
      _nextAlarm = soonest(next.value);
      _recomputeEnd();
    });

    final handler = _handler;
    if (handler != null) {
      handler.onPlay = play;
      handler.onPause = pause;
      handler.onStop = stop;
    }

    unawaited(_restore());
    return MixerState(
      endsAt: effectiveEnd(
        now: _now(),
        nextAlarm: _nextAlarm,
        stopBeforeAlarm: true,
      ),
    );
  }

  Future<void> _restore() async {
    final db = ref.read(databaseProvider);
    try {
      final mix = SoundMix.tryDecode(await db.getSetting(SoundSettingKeys.mix));
      final master = double.tryParse(
        await db.getSetting(SoundSettingKeys.master) ?? '',
      );
      final fade = int.tryParse(
        await db.getSetting(SoundSettingKeys.fadeMinutes) ?? '',
      );
      final stopBefore = await db.getSetting(SoundSettingKeys.stopBeforeAlarm);
      if (!ref.mounted) return;
      // Anything the user already changed this session wins.
      state = state.copyWith(
        volumes: state.isEmpty && mix != null ? mix.volumes : null,
        mixName: state.isEmpty && mix != null && mix.name.isNotEmpty
            ? () => mix.name
            : null,
        master: master?.clamp(0.0, 1.0),
        fade: fade == null ? null : Duration(minutes: fade),
        stopBeforeAlarm: stopBefore == null ? null : stopBefore == 'true',
      );
      _recomputeEnd();
    } catch (_) {
      // Preferences are a convenience; start with defaults.
    }
  }

  // ------------------------------------------------------------ mix

  Future<void> toggleSound(String id) async {
    if (soundById(id) == null) return;
    final volumes = Map.of(state.volumes);
    if (volumes.remove(id) == null) volumes[id] = defaultVolume;
    await _setVolumes(volumes);
    if (volumes.isEmpty && state.playing) await stop();
  }

  Future<void> setVolume(String id, double volume) async {
    if (!state.volumes.containsKey(id)) return;
    await _setVolumes({...state.volumes, id: volume.clamp(0.0, 1.0)});
  }

  Future<void> loadMix(SoundMix mix, {bool startPlaying = true}) async {
    state = state.copyWith(
      volumes: Map.of(mix.volumes),
      mixName: () => mix.name,
    );
    _persistMix();
    await _applyGains();
    if (startPlaying && !state.playing) await play();
  }

  Future<void> clear() async {
    await stop();
    state = state.copyWith(volumes: const {}, mixName: () => null);
    _persistMix();
  }

  Future<void> _setVolumes(Map<String, double> volumes) async {
    state = state.copyWith(volumes: volumes, mixName: () => null);
    _persistMix();
    await _applyGains();
  }

  Future<void> setMaster(double value) async {
    state = state.copyWith(master: value.clamp(0.0, 1.0));
    unawaited(_saveSetting(SoundSettingKeys.master, '${state.master}'));
    await _applyGains();
  }

  void _persistMix() {
    final mix = SoundMix(name: state.mixName ?? '', volumes: state.volumes);
    unawaited(_saveSetting(SoundSettingKeys.mix, mix.encode()));
  }

  Future<void> _saveSetting(String key, String value) async {
    try {
      await ref.read(databaseProvider).setSetting(key, value);
    } catch (_) {}
  }

  /// Final per-sound volumes after master volume and fade.
  Map<String, double> get gains => {
    for (final e in state.volumes.entries)
      e.key: (e.value * state.master * state.gain).clamp(0.0, 1.0),
  };

  Future<void> _applyGains() async {
    if (!state.playing) return;
    try {
      await _backend.apply(gains);
    } catch (_) {
      await _fail();
    }
  }

  // ------------------------------------------------------------ transport

  Future<void> play() async {
    if (state.isEmpty) return;
    _resumeAfterInterruption = false;
    state = state.copyWith(playing: true, message: () => null);
    _recomputeEnd();
    state = state.copyWith(gain: fadeGain(_now(), state.endsAt, state.fade));
    try {
      _interruptSub ??= _backend.interruptions.listen(_onInterruption);
      await _backend.apply(gains);
      await _backend.play();
    } catch (_) {
      await _fail();
      return;
    }
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => tick());
    _showInMediaControls();
  }

  Future<void> pause() async {
    _ticker?.cancel();
    state = state.copyWith(playing: false);
    try {
      await _backend.pause();
    } catch (_) {}
    _showInMediaControls();
  }

  Future<void> togglePlay() => state.playing ? pause() : play();

  /// Stops sound and the sleep timer. The mix stays selected.
  Future<void> stop({String? message}) async {
    _ticker?.cancel();
    _resumeAfterInterruption = false;
    state = state.copyWith(
      playing: false,
      timerEnd: () => null,
      timerLength: () => null,
      gain: 1,
      message: () => message,
    );
    _recomputeEnd();
    try {
      await _backend.stop();
    } catch (_) {}
    _handler?.hide();
  }

  Future<void> _fail() async {
    await stop(message: 'Could not play sounds on this device.');
  }

  void _onInterruption(MixerInterruption event) {
    switch (event) {
      case MixerInterruption.began:
        if (state.playing) {
          _resumeAfterInterruption = true;
          unawaited(pause());
        }
      case MixerInterruption.ended:
        if (_resumeAfterInterruption) unawaited(play());
        _resumeAfterInterruption = false;
      case MixerInterruption.endedNoResume:
        _resumeAfterInterruption = false;
      case MixerInterruption.headphonesUnplugged:
        // Never switch a bedroom to the loudspeaker without asking.
        if (state.playing) unawaited(pause());
        _resumeAfterInterruption = false;
    }
  }

  void _showInMediaControls() {
    final names = state.volumes.keys
        .map((id) => soundById(id)?.name ?? id)
        .join(', ');
    _handler?.show(playing: state.playing, title: state.title, subtitle: names);
  }

  // ------------------------------------------------------------ timer

  /// Null turns the timer off.
  void setTimer(Duration? length) {
    state = state.copyWith(
      timerLength: () => length,
      timerEnd: () => length == null ? null : _now().add(length),
    );
    _recomputeEnd();
  }

  void setFade(Duration fade) {
    state = state.copyWith(fade: fade);
    unawaited(_saveSetting(SoundSettingKeys.fadeMinutes, '${fade.inMinutes}'));
  }

  void setStopBeforeAlarm(bool on) {
    state = state.copyWith(stopBeforeAlarm: on);
    unawaited(_saveSetting(SoundSettingKeys.stopBeforeAlarm, '$on'));
    _recomputeEnd();
  }

  void _recomputeEnd() {
    if (!ref.mounted) return;
    final end = effectiveEnd(
      now: _now(),
      timerEnd: state.timerEnd,
      nextAlarm: _nextAlarm,
      stopBeforeAlarm: state.stopBeforeAlarm,
    );
    state = state.copyWith(endsAt: () => end);
  }

  /// Runs every second while playing; public so tests can drive it.
  Future<void> tick() async {
    if (!state.playing) return;
    final now = _now();
    _recomputeEnd();
    final end = state.endsAt;
    if (end != null && !now.isBefore(end)) {
      final byAlarm = state.timerEnd == null || end.isBefore(state.timerEnd!);
      await stop(
        message: byAlarm
            ? 'Stopped one minute before your alarm.'
            : 'Sleep timer finished.',
      );
      return;
    }
    final gain = fadeGain(now, end, state.fade);
    if ((gain - state.gain).abs() > 0.005) {
      state = state.copyWith(gain: gain);
      await _applyGains();
    }
  }
}
