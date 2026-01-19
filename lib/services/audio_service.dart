import 'package:flame_audio/flame_audio.dart';

/// Manages all game audio - sound effects and background music
class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  bool _initialized = false;
  bool _soundEnabled = true;
  bool _musicEnabled = true;

  // Sound effect file names (place files in assets/audio/)
  static const String sfxBlockPlace = 'block_place.wav';
  static const String sfxBlockDrop = 'block_drop.wav';
  static const String sfxLineClear = 'line_clear.wav';
  static const String sfxLineClearSweep = 'line_clear_sweep.wav';
  static const String sfxGameOver = 'game_over.wav';
  static const String sfxClick = 'click.wav';
  static const String bgmMain = 'bgm_main.mp3';

  // Track which sounds are available
  final Set<String> _availableSounds = {};

  bool get soundEnabled => _soundEnabled;
  bool get musicEnabled => _musicEnabled;
  bool get isInitialized => _initialized;

  /// Initialize audio - call once at app start
  Future<void> init() async {
    if (_initialized) return;

    // Try to preload each sound, track which ones exist
    final sounds = [
      sfxBlockPlace,
      sfxBlockDrop,
      sfxLineClear,
      sfxLineClearSweep,
      sfxClick,
    ];

    for (final sound in sounds) {
      try {
        await FlameAudio.audioCache.load(sound);
        _availableSounds.add(sound);
      } catch (e) {
        // Sound file not found - skip silently
      }
    }

    _initialized = true;
  }

  /// Play sound effect (safe - won't crash if file missing)
  void playSfx(String fileName, {double volume = 1.0}) {
    if (!_soundEnabled || !_availableSounds.contains(fileName)) return;
    try {
      FlameAudio.play(fileName, volume: volume);
    } catch (e) {
      // Ignore playback errors
    }
  }

  /// Play block placement sound
  void playBlockPlace() => playSfx(sfxBlockPlace, volume: 0.7);

  /// Play block drop/return sound
  void playBlockDrop() => playSfx(sfxBlockDrop, volume: 0.5);

  /// Play line clear start sound
  void playLineClear() => playSfx(sfxLineClear, volume: 0.8);

  /// Play line clear sweep sound (during animation)
  void playLineClearSweep() => playSfx(sfxLineClearSweep, volume: 0.6);

  /// Play game over sound
  void playGameOver() => playSfx(sfxGameOver, volume: 0.9);

  /// Play UI click sound
  void playClick() => playSfx(sfxClick, volume: 0.5);

  /// Start background music
  Future<void> startBgm() async {
    if (!_musicEnabled) return;
    await FlameAudio.bgm.play(bgmMain, volume: 0.3);
  }

  /// Stop background music
  void stopBgm() {
    FlameAudio.bgm.stop();
  }

  /// Pause background music
  void pauseBgm() {
    FlameAudio.bgm.pause();
  }

  /// Resume background music
  void resumeBgm() {
    if (!_musicEnabled) return;
    FlameAudio.bgm.resume();
  }

  /// Toggle sound effects
  void toggleSound() {
    _soundEnabled = !_soundEnabled;
  }

  /// Toggle background music
  void toggleMusic() {
    _musicEnabled = !_musicEnabled;
    if (_musicEnabled) {
      resumeBgm();
    } else {
      pauseBgm();
    }
  }

  /// Dispose audio resources
  void dispose() {
    FlameAudio.bgm.stop();
    FlameAudio.bgm.dispose();
  }
}
