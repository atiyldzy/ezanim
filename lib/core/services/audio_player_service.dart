import 'package:just_audio/just_audio.dart';
import '../../features/quran/models/reciter_model.dart';
import '../../features/quran/models/ayah_model.dart';

class AudioPlayerService {
  final AudioPlayer _player = AudioPlayer();

  Stream<bool> get isPlayingStream => _player.playingStream;
  Stream<Duration> get currentPositionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;

  Future<void> initBackgroundService() async {
    // Basic setup for background audio service lock screen playback media notifications
    // Real implementation requires a custom BackgroundAudioHandler extending BaseAudioHandler
  }

  Future<void> setPlaybackSpeed(double speed) async {
    if (speed >= 0.5 && speed <= 2.0) {
      await _player.setSpeed(speed);
    }
  }

  Future<void> playAyah(AyahModel ayah, ReciterModel reciter) async {
    try {
      final url = '${reciter.baseUrl}/${ayah.surahId}/${ayah.numberInSurah}.mp3';
      await _player.setUrl(url);
      await _player.play();
    } catch (e) {
      // Ignored
    }
  }

  Future<void> pause() async {
    await _player.pause();
  }

  Future<void> stop() async {
    await _player.stop();
  }

  void dispose() {
    _player.dispose();
  }
}
