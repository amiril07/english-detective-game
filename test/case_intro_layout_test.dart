import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_detective_game/game/data/case_01.dart';
import 'package:my_detective_game/game/data/case_02.dart';
import 'package:my_detective_game/game/data/case_03.dart';
import 'package:my_detective_game/game/detective_game.dart';
import 'package:my_detective_game/game/models/case_models.dart';
import 'package:my_detective_game/game/overlays/case_intro_overlay.dart';

void main() {
  Future<void> pumpBriefing(WidgetTester tester, CaseData data) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CaseIntroOverlay(game: DetectiveGame(caseData: data)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // A RenderFlex overflow is reported as a FlutterError, so any leftover
    // exception means the briefing no longer fits the fixed 1920x1080 stage.
    expect(tester.takeException(), isNull);
  }

  testWidgets('case 01 briefing fits the stage', (tester) async {
    await pumpBriefing(tester, case01);
    expect(find.text('The Back-Alley Vault Job'), findsOneWidget);
  });

  testWidgets('case 02 briefing fits the stage', (tester) async {
    await pumpBriefing(tester, case02);
    expect(find.text('The Crooked Badge'), findsOneWidget);
  });

  testWidgets('case 03 boss briefing fits the stage', (tester) async {
    await pumpBriefing(tester, case03);
    expect(find.text('The Grand Reserve Job'), findsOneWidget);
    expect(find.text('BOSS CASE'), findsOneWidget);
  });

  testWidgets('boss briefing gates the first question behind a trap warning',
      (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final game = DetectiveGame(caseData: case03);
    game.phase.value = GamePhase.caseIntro;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: CaseIntroOverlay(game: game)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start Interrogation'));
    await tester.pumpAndSettle();

    // The warning must render inside the fixed stage without overflow.
    expect(tester.takeException(), isNull);
    expect(find.text('TRAP WARNING'), findsOneWidget);
    expect(find.textContaining('Some answer tags are traps'), findsOneWidget);
    // The interrogation has not started yet.
    expect(game.phase.value, GamePhase.caseIntro);
  });
}
