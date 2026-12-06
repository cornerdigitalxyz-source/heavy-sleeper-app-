import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'app.dart';
import 'core/db/database.dart';
import 'core/providers/providers.dart';
import 'features/sleep/sounds/mixer_controller.dart';
import 'features/sleep/sounds/sleep_audio_handler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tzdata.initializeTimeZones();
  try {
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone.identifier));
  } catch (_) {
    // Unknown zone name: fall back to UTC; alarms store their own zone anyway.
  }

  final db = AppDatabase();
  final audioHandler = await SleepAudioHandler.start();
  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        sleepAudioHandlerProvider.overrideWithValue(audioHandler),
      ],
      child: const HeavySleeperApp(),
    ),
  );
}
