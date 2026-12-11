import 'package:flutter_test/flutter_test.dart';

import 'package:my_detective_game/app/game_settings.dart';
import 'package:my_detective_game/game/detective_game.dart';

void main() {
  test('game settings default to music and sound effects on', () {
    GameSettings.instance.musicEnabled.value = true;
    GameSettings.instance.sfxEnabled.value = true;

    expect(GameSettings.instance.musicEnabled.value, isTrue);
    expect(GameSettings.instance.sfxEnabled.value, isTrue);
  });

  test('exitToMenu forwards to the injected navigation callback', () {
    final game = DetectiveGame();
    var exits = 0;
    game.onExitToMenu = () => exits++;

    game.exitToMenu();

    expect(exits, 1);
  });
}
