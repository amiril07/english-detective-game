import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:my_detective_game/app/level_progress.dart';
import 'package:my_detective_game/ui/screens/level_select_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    LevelProgress.instance.records.value = const <int, LevelRecord>{};
  });

  group('LevelRecord', () {
    test('keeps the best stars and best score independently', () {
      const first = LevelRecord(stars: 2, bestScore: 640, cleared: true);

      final betterStars = first.merge(won: true, stars: 3, score: 500);
      expect(betterStars.stars, 3);
      expect(betterStars.bestScore, 640, reason: 'a lower score must not win');

      final betterScore = first.merge(won: true, stars: 1, score: 910);
      expect(betterScore.stars, 2, reason: 'a lower star count must not win');
      expect(betterScore.bestScore, 910);
    });

    test('a loss never lowers or clears a record', () {
      const current = LevelRecord(stars: 3, bestScore: 850, cleared: true);

      final afterLoss = current.merge(won: false, stars: 0, score: 120);
      expect(afterLoss.stars, 3);
      expect(afterLoss.bestScore, 850);
      expect(afterLoss.cleared, isTrue);
    });

    test('survives a JSON round trip', () {
      const record = LevelRecord(stars: 3, bestScore: 912, cleared: true);
      final restored = LevelRecord.fromJson(record.toJson());
      expect(restored.stars, 3);
      expect(restored.bestScore, 912);
      expect(restored.cleared, isTrue);
    });
  });

  group('LevelProgress', () {
    test('submit ignores losses and persists the best result', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final progress = LevelProgress.instance;

      await progress.submit(level: 1, won: false, stars: 0, score: 100);
      expect(progress.recordFor(1), isNull,
          reason: 'a loss must not create a star entry');

      await progress.submit(level: 1, won: true, stars: 2, score: 700);
      expect(progress.recordFor(1)!.stars, 2);
      expect(progress.recordFor(1)!.bestScore, 700);

      // A later run with more stars but a lower score keeps both bests.
      await progress.submit(level: 1, won: true, stars: 3, score: 650);
      expect(progress.recordFor(1)!.stars, 3);
      expect(progress.recordFor(1)!.bestScore, 700);

      // The record survives a fresh reload from storage.
      progress.records.value = const <int, LevelRecord>{};
      await progress.load();
      expect(progress.recordFor(1)!.stars, 3);
      expect(progress.recordFor(1)!.bestScore, 700);
      expect(progress.recordFor(1)!.cleared, isTrue);
    });
  });

  group('LevelSelect star sash', () {
    testWidgets('a cleared level shows best stars and best score',
        (tester) async {
      LevelProgress.instance.records.value = const <int, LevelRecord>{
        1: LevelRecord(stars: 3, bestScore: 912, cleared: true),
      };

      await tester.pumpWidget(
        MaterialApp(
          home: LevelSelectScreen(onBack: () {}, onSelectLevel: (_) {}),
        ),
      );
      await tester.pump();

      expect(find.text('BEST 912'), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(3));
    });

    testWidgets('an unplayed level shows no star sash', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: LevelSelectScreen(onBack: () {}, onSelectLevel: (_) {}),
        ),
      );
      await tester.pump();

      expect(find.textContaining('BEST'), findsNothing);
    });
  });
}
