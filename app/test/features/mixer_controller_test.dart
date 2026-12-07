import 'dart:async';

import 'package:alarm_engine/alarm_engine.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heavy_sleeper/core/db/database.dart';
import 'package:heavy_sleeper/core/providers/providers.dart';
import 'package:heavy_sleeper/features/sleep/guided/guided_player.dart';
import 'package:heavy_sleeper/features/sleep/guided/guided_scripts.dart';
import 'package:heavy_sleeper/features/sleep/sounds/mixer_backend.dart';
import 'package:heavy_sleeper/features/sleep/sounds/mixer_controller.dart';
import 'package:heavy_sleeper/features/sleep/sounds/sound_mix.dart';

class FakeBackend implements MixerBackend {
  Map<String, double> gains = {};
  bool playing = false;
  int stops = 0;
  final interrupt = StreamController<MixerInterruption>.broadcast();

  @override
  Future<void> apply(Map<String, double> g) async => gains = Map.of(g);
  @override
  Future<void> play() async => playing = true;
  @override
  Future<void> pause() async => playing = false;
  @override
  Future<void> stop() async {
    playing = false;
    gains = {};
    stops++;
  }

  @override
  Stream<MixerInterruption> get interruptions => interrupt.stream;
}

class RingingEngine extends AlarmEngine {
  final ringing = StreamController<RingingAlarm?>.broadcast();
  @override
  Stream<RingingAlarm?> get ringingChanges => ringing.stream;
}

class FakeSpeaker implements Speaker {
  FakeSpeaker({this.broken = false});
  final bool broken;
  final spoken = <String>[];
  @override
  Future<void> speak(String text) async {
    if (broken) throw const SpeakerUnavailable('no engine');
    spoken.add(text);
  }

  @override
  Future<void> stop() async {}
}

void main() {
  late AppDatabase db;
  late FakeBackend backend;
  late RingingEngine engine;
  late DateTime now;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    backend = FakeBackend();
    engine = RingingEngine();
    now = DateTime(2026, 12, 6, 23, 0);
  });

  tearDown(() => db.close());

  ProviderContainer make() {
    final c = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        alarmEngineProvider.overrideWithValue(engine),
        mixerBackendProvider.overrideWithValue(backend),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<void> flush() =>
      Future<void>.delayed(const Duration(milliseconds: 20));

  test('plays the mix with each volume scaled by the master volume', () async {
    final c = make();
    final mixer = c.read(mixerProvider.notifier);
    await flush();
    await mixer.toggleSound('rain');
    await mixer.setVolume('rain', 0.5);
    await mixer.toggleSound('fan');
    await mixer.setMaster(0.5);
    await mixer.play();
    expect(backend.playing, isTrue);
    expect(backend.gains['rain'], closeTo(0.25, 1e-9));
    expect(
      backend.gains['fan'],
      closeTo(MixerController.defaultVolume * 0.5, 1e-9),
    );

    await mixer.toggleSound('fan');
    expect(backend.gains.keys, ['rain']);
    await mixer.toggleSound('rain');
    expect(c.read(mixerProvider).playing, isFalse, reason: 'nothing left');
  });

  test('sleep timer fades out and then stops', () async {
    final c = make();
    final mixer = c.read(mixerProvider.notifier);
    await flush();
    mixer.setStopBeforeAlarm(false);
    await mixer.loadMix(const SoundMix(name: 'R', volumes: {'rain': 1}));
    mixer.setFade(const Duration(minutes: 10));
    mixer.setTimer(const Duration(minutes: 30));
    await mixer.setMaster(1);

    now = now.add(const Duration(minutes: 15));
    await mixer.tick();
    expect(backend.gains['rain'], 1);

    now = now.add(const Duration(minutes: 10)); // 5 min left of a 10 min fade
    await mixer.tick();
    expect(backend.gains['rain'], closeTo(0.25, 0.01));

    now = now.add(const Duration(minutes: 5));
    await mixer.tick();
    final s = c.read(mixerProvider);
    expect(s.playing, isFalse);
    expect(s.message, 'Sleep timer finished.');
    expect(s.timerEnd, isNull);
    expect(s.volumes, {'rain': 1.0}, reason: 'mix kept for next time');
    expect(backend.stops, 1);
  });

  test('a ringing alarm stops the sounds at once', () async {
    final c = make();
    final mixer = c.read(mixerProvider.notifier);
    await flush();
    await mixer.loadMix(builtInMixes.first);
    expect(backend.playing, isTrue);
    engine.ringing.add(
      RingingAlarm(
        alarmId: 1,
        label: 'Wake',
        ringAtEpochMs: now.millisecondsSinceEpoch,
        currentStage: 0,
        stageCount: 5,
        screenFlash: false,
        challengeType: 'math',
        challengeDifficulty: 1,
        snoozesLeft: 0,
        snoozeMinutes: 5,
      ),
    );
    await flush();
    expect(backend.playing, isFalse);
    expect(c.read(mixerProvider).message, contains('alarm is ringing'));
  });

  test('unplugging headphones pauses; a call resumes afterwards', () async {
    final c = make();
    final mixer = c.read(mixerProvider.notifier);
    await flush();
    await mixer.loadMix(builtInMixes.first);

    backend.interrupt.add(MixerInterruption.began);
    await flush();
    expect(c.read(mixerProvider).playing, isFalse);
    backend.interrupt.add(MixerInterruption.ended);
    await flush();
    expect(c.read(mixerProvider).playing, isTrue);

    backend.interrupt.add(MixerInterruption.headphonesUnplugged);
    await flush();
    expect(c.read(mixerProvider).playing, isFalse);
    backend.interrupt.add(MixerInterruption.ended);
    await flush();
    expect(
      c.read(mixerProvider).playing,
      isFalse,
      reason: 'no loudspeaker surprise',
    );
  });

  test('remembers the mix and settings between launches', () async {
    final c1 = make();
    final m1 = c1.read(mixerProvider.notifier);
    await flush();
    await m1.loadMix(builtInMixes[2], startPlaying: false);
    await m1.setMaster(0.3);
    m1.setFade(const Duration(minutes: 20));
    m1.setStopBeforeAlarm(false);
    await flush();
    c1.dispose();

    final c2 = make();
    c2.read(mixerProvider);
    await flush();
    final s = c2.read(mixerProvider);
    expect(s.volumes, builtInMixes[2].volumes);
    expect(s.mixName, builtInMixes[2].name);
    expect(s.master, closeTo(0.3, 1e-9));
    expect(s.fade, const Duration(minutes: 20));
    expect(s.stopBeforeAlarm, isFalse);
    expect(s.playing, isFalse, reason: 'never starts sound by itself');
  });

  test('saved mixes are stored and deleted', () async {
    final id = await db.saveSoundMix('Mine', builtInMixes.first.encode());
    var rows = await db.watchSoundMixes().first;
    expect(rows.single.name, 'Mine');
    await db.deleteSoundMix(id);
    rows = await db.watchSoundMixes().first;
    expect(rows, isEmpty);
  });

  test('guided session reads every line in order and can be stopped', () async {
    final speaker = FakeSpeaker();
    final c = ProviderContainer(
      overrides: [
        speakerProvider.overrideWithValue(speaker),
        guidedPauseScaleProvider.overrideWithValue(0),
      ],
    );
    addTearDown(c.dispose);
    final script = guidedScripts.first;
    await c.read(guidedProvider.notifier).start(script);
    expect(speaker.spoken, script.lines.map((l) => l.text).toList());
    expect(c.read(guidedProvider).finished, isTrue);

    speaker.spoken.clear();
    final slow = ProviderContainer(
      overrides: [speakerProvider.overrideWithValue(speaker)],
    );
    addTearDown(slow.dispose);
    final run = slow.read(guidedProvider.notifier).start(script);
    await flush();
    await slow.read(guidedProvider.notifier).stop();
    await run;
    expect(speaker.spoken.length, 1, reason: 'stopped during the first pause');
    expect(slow.read(guidedProvider).playing, isFalse);
  });

  test(
    'a phone without a voice stops with advice instead of silence',
    () async {
      final c = ProviderContainer(
        overrides: [
          speakerProvider.overrideWithValue(FakeSpeaker(broken: true)),
          guidedPauseScaleProvider.overrideWithValue(0),
        ],
      );
      addTearDown(c.dispose);
      await c.read(guidedProvider.notifier).start(guidedScripts.first);
      final s = c.read(guidedProvider);
      expect(s.playing, isFalse);
      expect(s.lineIndex, 0);
      expect(s.error, voiceHelp);
    },
  );
}
