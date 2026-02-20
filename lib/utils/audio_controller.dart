import 'package:audioplayers/audioplayers.dart';

/// Audio controller that supports parallel sound playback.
/// Uses multiple [AudioPlayer] instances to play sounds simultaneously.
class AudioController {
  static final AudioController _instance = AudioController._internal();
  factory AudioController() => _instance;

  final AudioPlayer _audioPlayer = AudioPlayer();
  final List<AudioPlayer> _parallelPlayers = [];

  /// Maximum number of parallel players to create
  static const int _maxParallelPlayers = 5;

  AudioController._internal() {
    _initializePlayers();
  }

  /// Initialize multiple audio players for parallel playback
  void _initializePlayers() {
    for (int i = 0; i < _maxParallelPlayers; i++) {
      final player = AudioPlayer();
      player.setReleaseMode(ReleaseMode.release);
      // Use gainTransientMayDuck for SFX so music ducks instead of stopping
      player.setAudioContext(AudioContext(
        android: AudioContextAndroid(
          audioFocus: AndroidAudioFocus.gainTransientMayDuck,
        ),
      ));
      _parallelPlayers.add(player);
    }
    // Music player uses permanent audio focus
    _audioPlayer.setAudioContext(AudioContext(
      android: AudioContextAndroid(
        audioFocus: AndroidAudioFocus.gain,
      ),
    ));
  }

  /// Main audio player for single sounds
  AudioPlayer get player => _audioPlayer;

  /// Play a sound effect (supports parallel playback)
  /// Returns the index of the player used, or -1 if all players are busy
  Future<int> playSound(String path, {double volume = 1.0}) async {
    // Find an available player
    for (int i = 0; i < _parallelPlayers.length; i++) {
      final player = _parallelPlayers[i];
      if (player.state == PlayerState.stopped || player.state == PlayerState.completed) {
        await player.setVolume(volume);
        await player.play(AssetSource(path));
        return i;
      }
    }

    // If all players are busy, use the first one (force play)
    await _parallelPlayers.first.setVolume(volume);
    await _parallelPlayers.first.play(AssetSource(path));
    return 0;
  }

  /// Play multiple sounds simultaneously
  Future<void> playSounds(List<String> paths, {double volume = 1.0}) async {
    for (final path in paths) {
      playSound(path, volume: volume);
    }
  }

  /// Play background music (uses the main player)
  Future<void> playMusic(String path, {double volume = 0.5}) async {
    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    await _audioPlayer.setVolume(volume);
    await _audioPlayer.play(AssetSource(path));
  }

  /// Stop background music
  Future<void> stopMusic() async {
    await _audioPlayer.stop();
  }

  /// Pause background music
  Future<void> pauseMusic() async {
    await _audioPlayer.pause();
  }

  /// Resume background music
  Future<void> resumeMusic() async {
    await _audioPlayer.resume();
  }

  /// Stop a specific parallel player by index
  Future<void> stopPlayer(int index) async {
    if (index >= 0 && index < _parallelPlayers.length) {
      await _parallelPlayers[index].stop();
    }
  }

  /// Stop all parallel players
  Future<void> stopAllSounds() async {
    for (final player in _parallelPlayers) {
      await player.stop();
    }
  }

  /// Stop all audio (music and sounds)
  Future<void> stopAll() async {
    await stopMusic();
    await stopAllSounds();
  }

  /// Set volume for all players (music and sounds)
  Future<void> setVolume(double volume) async {
    await _audioPlayer.setVolume(volume);
    for (final player in _parallelPlayers) {
      await player.setVolume(volume);
    }
  }

  /// Check if any player is currently playing
  bool get isPlaying => _parallelPlayers.any((p) => p.state == PlayerState.playing);

  /// Check if music is playing
  bool get isMusicPlaying => _audioPlayer.state == PlayerState.playing;

  /// Dispose all players
  Future<void> dispose() async {
    await _audioPlayer.dispose();
    for (final player in _parallelPlayers) {
      await player.dispose();
    }
  }
}
