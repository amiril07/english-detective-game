import 'package:flutter/foundation.dart';

/// Lightweight, in-memory player preferences shared by the menu and the game.
///
/// The audio controller reads these when it starts a track or fires an SFX, so
/// toggling a switch in the settings dialog takes effect the next time the
/// corresponding sound plays.
class GameSettings {
  GameSettings._();

  static final GameSettings instance = GameSettings._();

  final ValueNotifier<bool> musicEnabled = ValueNotifier<bool>(true);
  final ValueNotifier<bool> sfxEnabled = ValueNotifier<bool>(true);
}
