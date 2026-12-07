import 'package:audio_service/audio_service.dart';

/// Connects the sound mixer to the system media controls: the lock screen,
/// the notification shade, headphone buttons and, on Android, the media
/// playback foreground service that keeps sounds playing with the screen off.
///
/// The mixer sets the callbacks; this class only relays them.
class SleepAudioHandler extends BaseAudioHandler {
  Future<void> Function()? onPlay;
  Future<void> Function()? onPause;
  Future<void> Function()? onStop;

  @override
  Future<void> play() async => onPlay?.call();

  @override
  Future<void> pause() async => onPause?.call();

  @override
  Future<void> stop() async => onStop?.call();

  void show({required bool playing, required String title, String? subtitle}) {
    mediaItem.add(
      MediaItem(
        id: 'wakara-sleep-sounds',
        title: title,
        artist: subtitle ?? 'Wakara sleep sounds',
      ),
    );
    playbackState.add(
      playbackState.value.copyWith(
        controls: [
          playing ? MediaControl.pause : MediaControl.play,
          MediaControl.stop,
        ],
        systemActions: const {
          MediaAction.play,
          MediaAction.pause,
          MediaAction.stop,
        },
        androidCompactActionIndices: const [0, 1],
        processingState: AudioProcessingState.ready,
        playing: playing,
      ),
    );
  }

  /// Removes the media notification and lets Android stop the service.
  void hide() {
    playbackState.add(
      playbackState.value.copyWith(
        processingState: AudioProcessingState.idle,
        playing: false,
      ),
    );
  }

  static Future<SleepAudioHandler?> start() async {
    try {
      return await AudioService.init(
        builder: SleepAudioHandler.new,
        config: const AudioServiceConfig(
          androidNotificationChannelId: 'xyz.cornerdigital.wakara.sleep_sounds',
          androidNotificationChannelName: 'Sleep sounds',
          androidNotificationChannelDescription:
              'Shows while sleep sounds are playing.',
          androidNotificationOngoing: true,
          androidStopForegroundOnPause: true,
        ),
      );
    } catch (_) {
      // Sounds still play while the app is open; only the lock-screen
      // controls and screen-off playback on Android are lost.
      return null;
    }
  }
}
