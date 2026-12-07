import 'dart:convert';

import 'sound_catalog.dart';

/// A set of sounds and their individual volumes (0..1).
class SoundMix {
  const SoundMix({required this.name, required this.volumes});

  final String name;
  final Map<String, double> volumes;

  bool get isEmpty => volumes.isEmpty;

  /// Unknown sound ids (for example from a newer app version) are dropped.
  factory SoundMix.fromJson(Map<String, dynamic> json) {
    final raw = (json['volumes'] as Map?) ?? const {};
    final volumes = <String, double>{};
    raw.forEach((key, value) {
      if (key is String && value is num && soundById(key) != null) {
        volumes[key] = value.toDouble().clamp(0.0, 1.0);
      }
    });
    return SoundMix(name: (json['name'] as String?) ?? 'Mix', volumes: volumes);
  }

  Map<String, dynamic> toJson() => {'name': name, 'volumes': volumes};

  String encode() => jsonEncode(toJson());

  static SoundMix? tryDecode(String? source) {
    if (source == null || source.isEmpty) return null;
    try {
      return SoundMix.fromJson(jsonDecode(source) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// Names of the sounds in the mix, loudest first.
  String describe() {
    final ids = volumes.keys.toList()
      ..sort((a, b) => volumes[b]!.compareTo(volumes[a]!));
    return ids.map((id) => soundById(id)?.name ?? id).join(', ');
  }
}

/// Starting points. Everyone can use these.
const builtInMixes = <SoundMix>[
  SoundMix(name: 'Rainy night', volumes: {'rain': 0.8, 'brown_noise': 0.3}),
  SoundMix(
    name: 'Cabin fire',
    volumes: {'fireplace': 0.8, 'wind': 0.3, 'rain': 0.2},
  ),
  SoundMix(name: 'Seaside', volumes: {'ocean_waves': 0.8, 'wind': 0.2}),
  SoundMix(name: 'Summer forest', volumes: {'forest': 0.7, 'wind': 0.25}),
  SoundMix(
    name: 'Storm shelter',
    volumes: {'thunderstorm': 0.75, 'brown_noise': 0.25},
  ),
  SoundMix(name: 'Bedroom fan', volumes: {'fan': 0.8, 'pink_noise': 0.2}),
];
