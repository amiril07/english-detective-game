import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';

import '../app/game_settings.dart';

/// Looping theme for the shell screens (main menu + level select).
///
/// Separate from [InterrogationAudioController] so menu music can keep playing
/// across navigation and is cleanly silenced before a case starts. Every call is
/// best-effort: if a platform has no audio (or blocks autoplay until the first
/// tap), the game keeps running silently.
class MenuMusicController {
  MenuMusicController._();

  static final MenuMusicController instance = MenuMusicController._();

  /// Relative to `assets/audio/`.
  static const String asset =
      'backsound/Detective Theme Song  Pink Panther Theme.mp3';

  static const double volume = 0.38;

  AudioPlayer? _player;

  /// True while the menu music should be audible. Needed because a browser
  /// blocks the first play attempt; the next pointer-down retries.
  bool _wanted = false;

  bool get isWanted => _wanted;

  /// Starts (or resumes) the menu theme. Safe to call repeatedly: a running
  /// track is left alone, so a web autoplay retry never restarts the song.
  Future<void> start() async {
    if (!GameSettings.instance.musicEnabled.value) {
      await stop();
      return;
    }
    _wanted = true;
    try {
      _player ??= AudioPlayer()..audioCache = FlameAudio.audioCache;
      await _player!.setReleaseMode(ReleaseMode.loop);
      await _player!.setPlayerMode(PlayerMode.mediaPlayer);
      if (_player!.state == PlayerState.playing) return;
      await _player!.play(AssetSource(asset), volume: volume);
    } catch (error) {
      debugPrint('MenuMusicController: start failed. $error');
    }
  }

  /// Stops the menu theme (used while a case is running). The next [start]
  /// begins the track again from the top.
  Future<void> stop() async {
    _wanted = false;
    try {
      await _player?.stop();
    } catch (error) {
      debugPrint('MenuMusicController: stop failed. $error');
    }
  }

  /// Settings toggle: start again when music is re-enabled, silence otherwise.
  Future<void> syncWithSettings({required bool onMenu}) async {
    if (GameSettings.instance.musicEnabled.value && onMenu) {
      await start();
    } else {
      await stop();
    }
  }

  Future<void> dispose() async {
    _wanted = false;
    try {
      await _player?.dispose();
    } catch (error) {
      debugPrint('MenuMusicController: dispose failed. $error');
    } finally {
      _player = null;
    }
  }
}
