import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_detective_game/game/data/case_01.dart';
import 'package:my_detective_game/game/data/case_03.dart';
import 'package:my_detective_game/game/detective_game.dart';
import 'package:my_detective_game/game/models/case_models.dart';
import 'package:my_detective_game/game/overlays/dialogue_and_choices_overlay.dart';

void main() {
  group('TagOption evaluation fallback', () {
    const option = TagOption(
      'didn\'t you?',
      TagGrade.optimal,
      reaction: 'reaction',
      coach: 'coach',
    );

    test('an untagged grammar-only option derives a status from its grade', () {
      expect(option.evaluation, isNull);
      expect(option.evaluationStatus, TagEvaluationStatus.caseOptimal);
    });

    test('every grade maps to a matching evaluation tier', () {
      for (final grade in TagGrade.values) {
        final derived = TagOption(
          'x',
          grade,
          reaction: 'r',
          coach: 'c',
        ).evaluationStatus;
        expect(derived.grade, grade);
      }
    });
  });

  group('Context & Evidence Reading layout', () {
    Future<DetectiveGame> pumpChoices(
      WidgetTester tester, {
      required bool boss,
    }) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final game = DetectiveGame(caseData: boss ? case03 : case01);
      game.phase.value = GamePhase.questionChoice;
      game.displayOptions.value = List<TagOption>.of(
        game.currentTurn.options,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DialogueAndChoicesOverlay(game: game),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return game;
    }

    testWidgets('boss choices hide the claim hint above the prompt',
        (tester) async {
      await pumpChoices(tester, boss: true);

      expect(tester.takeException(), isNull);
      expect(find.text('ACTIVE TARGET'), findsNothing);
      expect(
        find.textContaining('EVIDENCE: WORKSHOP DRILL BIT'),
        findsNothing,
      );
      expect(
        find.textContaining('Mack was inside the Grand Reserve at midnight.'),
        findsNothing,
      );
      // The prompt strip still renders normally.
      expect(
        find.textContaining('You walked into the Grand Reserve at midnight'),
        findsOneWidget,
      );
    });

    testWidgets('regular levels keep the grammar-only layout', (tester) async {
      await pumpChoices(tester, boss: false);

      expect(tester.takeException(), isNull);
      expect(find.text('ACTIVE TARGET'), findsNothing);
    });
  });
}
