import 'package:material_ui/material_ui.dart';

enum SoundCategory { noise, nature, home }

/// One looping sleep sound bundled with the app.
///
/// The audio files are synthesised by tools/generate_sleep_sounds.py, so the
/// app ships no third-party recordings. A licensed recording can replace any
/// file later under the same name.
class SleepSound {
  const SleepSound({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.description,
  });

  final String id;
  final String name;
  final SoundCategory category;
  final IconData icon;
  final String description;

  String get asset => 'assets/sounds/$id.wav';
}

const sleepSounds = <SleepSound>[
  SleepSound(
    id: 'white_noise',
    name: 'White noise',
    category: SoundCategory.noise,
    icon: Icons.blur_on,
    description: 'Even hiss across all pitches. Good at masking speech.',
  ),
  SleepSound(
    id: 'pink_noise',
    name: 'Pink noise',
    category: SoundCategory.noise,
    icon: Icons.grain,
    description: 'Softer than white noise, with less high hiss.',
  ),
  SleepSound(
    id: 'brown_noise',
    name: 'Brown noise',
    category: SoundCategory.noise,
    icon: Icons.waves,
    description: 'Deep, low rumble. Good at masking traffic.',
  ),
  SleepSound(
    id: 'rain',
    name: 'Rain',
    category: SoundCategory.nature,
    icon: Icons.water_drop_outlined,
    description: 'Steady rainfall with nearby drops.',
  ),
  SleepSound(
    id: 'thunderstorm',
    name: 'Thunderstorm',
    category: SoundCategory.nature,
    icon: Icons.thunderstorm_outlined,
    description: 'Rain with distant rolling thunder.',
  ),
  SleepSound(
    id: 'ocean_waves',
    name: 'Ocean waves',
    category: SoundCategory.nature,
    icon: Icons.water,
    description: 'Slow waves rolling in about every eight seconds.',
  ),
  SleepSound(
    id: 'wind',
    name: 'Wind',
    category: SoundCategory.nature,
    icon: Icons.air,
    description: 'Soft gusts that rise and fall.',
  ),
  SleepSound(
    id: 'forest',
    name: 'Forest',
    category: SoundCategory.nature,
    icon: Icons.forest_outlined,
    description: 'Rustling leaves and occasional birdsong.',
  ),
  SleepSound(
    id: 'fireplace',
    name: 'Fireplace',
    category: SoundCategory.home,
    icon: Icons.local_fire_department_outlined,
    description: 'Low fire with crackles and pops.',
  ),
  SleepSound(
    id: 'fan',
    name: 'Fan',
    category: SoundCategory.home,
    icon: Icons.mode_fan_off_outlined,
    description: 'Steady airflow with a gentle motor hum.',
  ),
];

SleepSound? soundById(String id) {
  for (final s in sleepSounds) {
    if (s.id == id) return s;
  }
  return null;
}
