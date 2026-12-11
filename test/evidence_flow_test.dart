import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_detective_game/app/game_settings.dart';
import 'package:my_detective_game/game/data/case_01.dart';
import 'package:my_detective_game/game/data/case_02.dart';
import 'package:my_detective_game/game/data/case_03.dart';
import 'package:my_detective_game/game/data/evidence_deck.dart';
import 'package:my_detective_game/game/detective_game.dart';
import 'package:my_detective_game/game/models/case_models.dart';
import 'package:my_detective_game/game/models/evidence_models.dart';
import 'package:my_detective_game/game/overlays/evidence_pick_view.dart';

void main() {
  group('evidence deck', () {
    test('deals three unique exhibits with exactly one match per turn', () {
      for (final caseData in [case01, case02, case03]) {
        for (var i = 0; i < caseData.turns.length; i++) {
          final turn = caseData.turns[i];
          final options = EvidenceDeck.build(
            caseData: caseData,
            turn: turn,
            random: math.Random(i),
          );
          final where = '${caseData.code} turn $i';

          expect(options.length, EvidenceDeck.optionCount, reason: where);
          expect(
            options.map((option) => option.title).toSet().length,
            options.length,
            reason: where,
          );
          expect(options.where((option) => option.correct).length, 1,
              reason: where);
          expect(
            options.singleWhere((option) => option.correct).title,
            turn.targetEvidence,
            reason: where,
          );

          // Every card, right or wrong, is a real exhibit in the case file.
          final titles = caseData.evidence.map((e) => e.title).toSet();
          for (final option in options) {
            expect(titles, contains(option.title), reason: where);
          }
        }
      }
    });

    test('the two authored decoys always make the spread', () {
      for (final caseData in [case01, case02]) {
        for (var i = 0; i < caseData.turns.length; i++) {
          final turn = caseData.turns[i];
          final options = EvidenceDeck.build(
            caseData: caseData,
            turn: turn,
            random: math.Random(7),
          );
          final decoyTitles =
              options.where((option) => !option.correct).map((o) => o.title);
          expect(decoyTitles.toSet(), turn.evidenceDecoys.toSet(),
              reason: '${caseData.code} turn $i');
        }
      }
    });

    test('a turn without target evidence skips the pick', () {
      const turn = InterrogationTurn(
        suspectLine: 'No claim here.',
        detectivePrompt: 'Just talk.',
        options: [],
      );
      final options = EvidenceDeck.build(caseData: case01, turn: turn);
      expect(options, isEmpty);
    });
  });

  group('evidence view', () {
    Future<void> pumpView(WidgetTester tester, DetectiveGame game) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: EvidencePickView(game: game))),
      );
      await tester.pumpAndSettle();
    }

    DetectiveGame gameForFirstTurn() {
      final game = DetectiveGame(caseData: case01);
      game.evidenceOptions.value = EvidenceDeck.build(
        caseData: case01,
        turn: case01.turns.first,
        random: math.Random(3),
      );
      game.phase.value = GamePhase.evidencePick;
      return game;
    }

    testWidgets('renders the claim and all three exhibits', (tester) async {
      final game = gameForFirstTurn();
      await pumpView(tester, game);

      expect(tester.takeException(), isNull);
      expect(find.text('PROVE THIS CLAIM'), findsOneWidget);
      expect(find.text(case01.turns.first.targetClaim!), findsOneWidget);
      for (final option in game.evidenceOptions.value) {
        expect(find.text(option.title), findsOneWidget);
      }
      expect(find.text('TAP TO PRESENT'), findsNWidgets(3));
    });

    testWidgets('hovering an exhibit lifts it and leaving drops it',
        (tester) async {
      GameSettings.instance.sfxEnabled.value = false;
      addTearDown(() => GameSettings.instance.sfxEnabled.value = true);

      final game = gameForFirstTurn();
      await pumpView(tester, game);

      final card = find.text(game.evidenceOptions.value.first.title);
      final restingTop = tester.getTopLeft(card).dy;

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await tester.pump();

      await mouse.moveTo(tester.getCenter(card));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(card).dy, lessThan(restingTop));
      expect(tester.takeException(), isNull);

      // Leaving the spread clears the hover again.
      await mouse.moveTo(const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(card).dy, closeTo(restingTop, 1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a resolved pick marks the match and the miss', (tester) async {
      final game = gameForFirstTurn();
      final options = game.evidenceOptions.value;
      final correct = options.firstWhere((option) => option.correct);
      final wrong = options.firstWhere((option) => !option.correct);
      final turn = case01.turns.first;
      game.evidenceResult.value = EvidencePickResult(
        claim: turn.targetClaim ?? '',
        chosenTitle: wrong.title,
        correctTitle: correct.title,
        correct: false,
        pressureDelta: 0,
        hpDelta: 0,
        perfectMatch: false,
        bossComposure: false,
        note: 'The camera timestamp puts him at the vault.',
        headline: 'WRONG EVIDENCE',
        detail: 'No pressure gained.',
      );

      await pumpView(tester, game);

      expect(tester.takeException(), isNull);
      expect(find.text('WRONG EVIDENCE'), findsOneWidget);
      expect(find.text('THE MATCH'), findsOneWidget);
      expect(find.text('WRONG PICK'), findsOneWidget);
      expect(find.text('PROVES THE CLAIM'), findsOneWidget);
      expect(find.text('MISSED THE CLAIM'), findsOneWidget);
    });
  });
}
