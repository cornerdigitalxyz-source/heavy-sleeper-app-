import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:heavy_sleeper/features/sleep/sounds/sleep_timer.dart';
import 'package:heavy_sleeper/features/sleep/sounds/sound_catalog.dart';
import 'package:heavy_sleeper/features/sleep/sounds/sound_mix.dart';

void main() {
  final now = DateTime(2026, 12, 6, 23, 0);

  group('fadeGain', () {
    const fade = Duration(minutes: 5);

    test('full volume with no end, or before the fade starts', () {
      expect(fadeGain(now, null, fade), 1);
      expect(fadeGain(now, now.add(const Duration(minutes: 30)), fade), 1);
      expect(fadeGain(now, now.add(fade), fade), 1);
    });

    test('falls smoothly to silence at the end', () {
      final end = now.add(fade);
      final half = fadeGain(now.add(const Duration(seconds: 150)), end, fade);
      expect(half, closeTo(0.25, 1e-9)); // squared curve
      final nearEnd = fadeGain(
        end.subtract(const Duration(seconds: 3)),
        end,
        fade,
      );
      expect(nearEnd, lessThan(0.001));
      expect(fadeGain(end, end, fade), 0);
      expect(fadeGain(end.add(const Duration(seconds: 1)), end, fade), 0);
    });

    test('is never louder later in the fade', () {
      final end = now.add(fade);
      var last = 1.0;
      for (var s = 0; s <= 300; s += 10) {
        final g = fadeGain(now.add(Duration(seconds: s)), end, fade);
        expect(g, lessThanOrEqualTo(last));
        last = g;
      }
    });

    test('a zero fade cuts at the end', () {
      final end = now.add(const Duration(minutes: 1));
      expect(fadeGain(now, end, Duration.zero), 1);
      expect(fadeGain(end, end, Duration.zero), 0);
    });
  });

  group('effectiveEnd', () {
    final alarm = now.add(const Duration(hours: 8));

    test('stops one minute before an alarm within 24 hours', () {
      expect(
        effectiveEnd(now: now, nextAlarm: alarm, stopBeforeAlarm: true),
        alarm.subtract(const Duration(minutes: 1)),
      );
    });

    test('ignores the alarm when the option is off or it is days away', () {
      expect(
        effectiveEnd(now: now, nextAlarm: alarm, stopBeforeAlarm: false),
        isNull,
      );
      expect(
        effectiveEnd(
          now: now,
          nextAlarm: now.add(const Duration(days: 3)),
          stopBeforeAlarm: true,
        ),
        isNull,
      );
    });

    test('uses whichever comes first, timer or alarm', () {
      final timer = now.add(const Duration(minutes: 45));
      expect(
        effectiveEnd(
          now: now,
          timerEnd: timer,
          nextAlarm: alarm,
          stopBeforeAlarm: true,
        ),
        timer,
      );
      final soon = now.add(const Duration(minutes: 20));
      expect(
        effectiveEnd(
          now: now,
          timerEnd: timer,
          nextAlarm: soon,
          stopBeforeAlarm: true,
        ),
        soon.subtract(const Duration(minutes: 1)),
      );
    });
  });

  group('SoundMix', () {
    test('round-trips through JSON', () {
      const mix = SoundMix(name: 'Test', volumes: {'rain': 0.8, 'fan': 0.2});
      final back = SoundMix.tryDecode(mix.encode())!;
      expect(back.name, 'Test');
      expect(back.volumes, {'rain': 0.8, 'fan': 0.2});
    });

    test('drops unknown sounds and clamps volumes', () {
      final mix = SoundMix.fromJson({
        'name': 'Odd',
        'volumes': {'rain': 3, 'whale_song': 0.5, 'wind': -1},
      });
      expect(mix.volumes, {'rain': 1.0, 'wind': 0.0});
    });

    test('bad data gives null rather than an error', () {
      expect(SoundMix.tryDecode('not json'), isNull);
      expect(SoundMix.tryDecode(null), isNull);
    });

    test('built-in mixes only use sounds that exist', () {
      for (final mix in builtInMixes) {
        for (final id in mix.volumes.keys) {
          expect(soundById(id), isNotNull, reason: '${mix.name}: $id');
        }
      }
    });
  });

  test('every catalogue sound has a seamless 16-bit WAV asset', () {
    for (final sound in sleepSounds) {
      final file = File(sound.asset);
      expect(file.existsSync(), isTrue, reason: sound.asset);
      final bytes = file.readAsBytesSync();
      final header = ByteData.sublistView(bytes, 0, 44);
      expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WAVE');
      expect(header.getUint16(34, Endian.little), 16, reason: 'bits');
      final samples = ByteData.sublistView(bytes, 44);
      final n = samples.lengthInBytes ~/ 2;
      expect(n, greaterThan(22050 * 10), reason: 'at least 10 s');
      // The loop seam should be no bigger a jump than normal sample steps.
      final first = samples.getInt16(0, Endian.little);
      final last = samples.getInt16((n - 1) * 2, Endian.little);
      var biggest = 0;
      for (var i = 1; i < n; i += 7) {
        final d =
            (samples.getInt16(i * 2, Endian.little) -
                    samples.getInt16((i - 1) * 2, Endian.little))
                .abs();
        if (d > biggest) biggest = d;
      }
      expect(
        (first - last).abs(),
        lessThanOrEqualTo(biggest),
        reason: sound.id,
      );
    }
  });
}
