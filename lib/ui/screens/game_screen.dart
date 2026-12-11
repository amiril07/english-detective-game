import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../../app/level_progress.dart';
import '../../game/data/case_01.dart';
import '../../game/data/case_02.dart';
import '../../game/data/case_03.dart';
import '../../game/detective_game.dart';
import '../../game/models/case_models.dart';
import '../../game/overlays/case_file_modal.dart';
import '../../game/overlays/case_intro_overlay.dart';
import '../../game/overlays/cutscene_overlay.dart';
import '../../game/overlays/dialogue_and_choices_overlay.dart';
import '../../game/overlays/hud_overlay.dart';
import '../../game/overlays/result_overlay.dart';

/// Hosts the Flame interrogation for a chosen level.
class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.level,
    required this.onExitToMenu,
  });

  final int level;
  final VoidCallback onExitToMenu;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final DetectiveGame _game = _createGame();

  DetectiveGame _createGame() {
    final game = DetectiveGame(
      caseData: _caseForLevel(widget.level),
    );
    game.onExitToMenu = widget.onExitToMenu;
    game.onCaseEnded = _recordResult;
    return game;
  }

  /// Persists the player's best stars and best score for this level.
  void _recordResult(bool won, int stars, int score) {
    LevelProgress.instance.submit(
      level: widget.level,
      won: won,
      stars: stars,
      score: score,
    );
  }

  CaseData _caseForLevel(int level) {
    return switch (level) {
      1 => case01,
      2 => case02,
      3 => case03,
      _ => case01,
    };
  }

  @override
  void didUpdateWidget(GameScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _game.onExitToMenu = widget.onExitToMenu;
    _game.onCaseEnded = _recordResult;
  }

  @override
  Widget build(BuildContext context) {
    return GameWidget<DetectiveGame>(
      game: _game,
      // Overlay order = stacking order (later entries sit on top).
      overlayBuilderMap: {
        DetectiveGame.dialogueOverlay: (_, g) =>
            DialogueAndChoicesOverlay(game: g),
        DetectiveGame.hudOverlay: (_, g) => HudOverlay(game: g),
        DetectiveGame.caseOverlay: (_, g) => CaseFileModal(game: g),
        DetectiveGame.cutsceneOverlay: (_, g) => CutsceneOverlay(game: g),
        DetectiveGame.introOverlay: (_, g) => CaseIntroOverlay(game: g),
        DetectiveGame.resultOverlay: (_, g) => ResultOverlay(game: g),
      },
      initialActiveOverlays: const [
        DetectiveGame.dialogueOverlay,
        DetectiveGame.hudOverlay,
      ],
    );
  }
}
