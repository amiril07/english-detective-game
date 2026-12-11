import 'package:flutter_test/flutter_test.dart';
import 'package:my_detective_game/game/data/case_01.dart';
import 'package:my_detective_game/game/data/case_02.dart';
import 'package:my_detective_game/game/data/case_03.dart';
import 'package:my_detective_game/game/models/case_models.dart';

void main() {
  group('case 01 structure', () {
    test('has five main turns', () {
      expect(case01.turns.length, 5);
    });

    test('every turn has exactly one option per grade', () {
      final allTurns = [...case01.turns, ...case01.mistakeTurns.values];
      for (final turn in allTurns) {
        expect(turn.options.length, 4);
        expect(
          turn.options.map((o) => o.grade).toSet(),
          TagGrade.values.toSet(),
        );
      }
    });

    test('every option has its own reaction and coach text', () {
      final allTurns = [...case01.turns, ...case01.mistakeTurns.values];
      for (final turn in allTurns) {
        for (final option in turn.options) {
          expect(option.reaction.trim(), isNotEmpty);
          expect(option.coach.trim(), isNotEmpty);
        }
      }
    });

    test('mistake variants only target valid, non-first turns', () {
      expect(case01.mistakeTurns.keys, everyElement(greaterThan(0)));
      expect(
        case01.mistakeTurns.keys,
        everyElement(lessThan(case01.turns.length)),
      );
    });

    test('mistake variants make the thief laugh', () {
      for (final turn in case01.mistakeTurns.values) {
        expect(turn.mood, SuspectMood.laughing);
        expect(turn.mood.stance, SuspectStance.laughing);
      }
    });
  });

  group('case 02 structure', () {
    test('has six main turns', () {
      expect(case02.turns.length, 6);
    });

    test('every turn has exactly one option per grade', () {
      final allTurns = [...case02.turns, ...case02.mistakeTurns.values];
      for (final turn in allTurns) {
        expect(turn.options.length, 4);
        expect(
          turn.options.map((o) => o.grade).toSet(),
          TagGrade.values.toSet(),
        );
      }
    });

    test('every option has its own reaction and coach text', () {
      final allTurns = [...case02.turns, ...case02.mistakeTurns.values];
      for (final turn in allTurns) {
        for (final option in turn.options) {
          expect(option.reaction.trim(), isNotEmpty);
          expect(option.coach.trim(), isNotEmpty);
        }
      }
    });

    test('mistake variants only target valid, non-first turns', () {
      expect(case02.mistakeTurns.keys, everyElement(greaterThan(0)));
      expect(
        case02.mistakeTurns.keys,
        everyElement(lessThan(case02.turns.length)),
      );
    });

    test('mistake variants make the corrupt detective laugh', () {
      for (final turn in case02.mistakeTurns.values) {
        expect(turn.mood, SuspectMood.laughing);
        expect(turn.mood.stance, SuspectStance.laughing);
      }
    });

    test('is harder and uses its own art and scene', () {
      expect(case02.confessThreshold, greaterThan(case01.confessThreshold));
      expect(case02.cutsceneAsset, contains('Case02_Heist_Busted'));
      expect(case02.backgroundAsset, contains('level 2'));

      expect(case02.spriteAssets?.keys.toSet(), SuspectStance.values.toSet());
      expect(case02.portraitAssets?.keys.toSet(), SuspectStance.values.toSet());
      for (final stance in SuspectStance.values) {
        expect(case02.spriteAssetFor(stance), contains('characters/'));
        expect(case02.portraitAssetFor(stance),
            startsWith('assets/images/characters/'));
      }
    });

    test('pressure stance scales with the case threshold', () {
      expect(SuspectStance.fromPressure(100, threshold: 160),
          isNot(SuspectStance.confessed));
      expect(SuspectStance.fromPressure(112, threshold: 160),
          SuspectStance.panicked);
      expect(SuspectStance.fromPressure(48, threshold: 160),
          SuspectStance.hesitant);
      expect(SuspectStance.fromPressure(160, threshold: 160),
          SuspectStance.confessed);
    });
  });

  group('case 03 boss structure', () {
    test('has eight main turns', () {
      expect(case03.turns.length, 8);
    });

    test('every turn has exactly one option per grade', () {
      final allTurns = [...case03.turns, ...case03.mistakeTurns.values];
      for (final turn in allTurns) {
        expect(turn.options.length, 4);
        expect(
          turn.options.map((o) => o.grade).toSet(),
          TagGrade.values.toSet(),
        );
      }
    });

    test('every option has its own reaction and coach text', () {
      final allTurns = [...case03.turns, ...case03.mistakeTurns.values];
      for (final turn in allTurns) {
        for (final option in turn.options) {
          expect(option.reaction.trim(), isNotEmpty);
          expect(option.coach.trim(), isNotEmpty);
        }
      }
    });

    test('mistake variants only target valid, non-first turns', () {
      expect(case03.mistakeTurns.keys, everyElement(greaterThan(0)));
      expect(
        case03.mistakeTurns.keys,
        everyElement(lessThan(case03.turns.length)),
      );
    });

    test('mistake variants make the old friend laugh', () {
      for (final turn in case03.mistakeTurns.values) {
        expect(turn.mood, SuspectMood.laughing);
        expect(turn.mood.stance, SuspectStance.laughing);
      }
    });

    test('is the boss case with its own art and scene', () {
      expect(case03.boss, isTrue);
      expect(case03.confessThreshold, greaterThan(case02.confessThreshold));
      expect(case03.pressureDecayPerTurn, greaterThan(0));
      expect(case03.cutsceneAsset,
          'assets/video/Case03_The_Grand_Reserve_Job_EPIC.mp4');
      expect(case03.backgroundAsset, contains('level 3'));

      expect(case03.spriteAssets?.keys.toSet(), SuspectStance.values.toSet());
      expect(case03.portraitAssets?.keys.toSet(), SuspectStance.values.toSet());
      for (final stance in SuspectStance.values) {
        expect(case03.spriteAssetFor(stance), contains('characters/'));
        expect(case03.portraitAssetFor(stance),
            startsWith('assets/images/characters/'));
      }
    });

    test('a flawless boss run can still win after composure decay', () {
      const decayedTurns = 7; // every turn after the first
      final bestCase =
          case03.turns.length * 40 - decayedTurns * case03.pressureDecayPerTurn;
      expect(bestCase, greaterThanOrEqualTo(case03.confessThreshold));
    });

    test('every turn declares an active claim backed by unlocked evidence', () {
      final titles = case03.evidence.map((e) => e.title).toSet();

      void check(InterrogationTurn turn, int index, String where) {
        expect(turn.hasContext, isTrue, reason: where);
        expect(turn.targetType, isNotNull, reason: where);
        expect(turn.targetClaim?.trim(), isNotEmpty, reason: where);
        expect(turn.targetEvidence, isNotNull, reason: where);
        expect(titles, contains(turn.targetEvidence), reason: where);
        expect(turn.contextNote?.trim(), isNotEmpty, reason: where);
        final evidence =
            case03.evidence.firstWhere((e) => e.title == turn.targetEvidence);
        expect(evidence.unlockTurn, lessThanOrEqualTo(index), reason: where);
      }

      for (var i = 0; i < case03.turns.length; i++) {
        check(case03.turns[i], i, 'main turn $i');
      }
      case03.mistakeTurns.forEach((i, turn) {
        check(turn, i, 'mistake turn $i');
      });
    });

    test('every option is scored on grammar AND case context', () {
      final statuses = <TagEvaluationStatus>{};
      final patterns = <TrickyPatternType>{};
      final targets = <InterrogationTargetType>{};
      final allTurns = [...case03.turns, ...case03.mistakeTurns.values];

      for (final turn in allTurns) {
        targets.add(turn.targetType!);
        for (final option in turn.options) {
          expect(option.evaluation, isNotNull);
          expect(option.trickyPattern, isNotNull);
          expect(option.contextReason?.trim(), isNotEmpty);
          // Context rules are the source of truth for scoring; the authored
          // grade must agree with the verdict tier.
          expect(option.evaluationStatus.grade, option.grade);
          statuses.add(option.evaluation!);
          patterns.add(option.trickyPattern!);
        }
      }

      expect(statuses, TagEvaluationStatus.values.toSet());
      expect(patterns, TrickyPatternType.values.toSet());
      expect(targets, InterrogationTargetType.values.toSet());
    });

    test('every main turn can deal three fair evidence cards', () {
      for (final caseData in [case01, case02, case03]) {
        final titles = caseData.evidence.map((e) => e.title).toSet();
        for (var i = 0; i < caseData.turns.length; i++) {
          final turn = caseData.turns[i];
          final where = '${caseData.code} turn $i';

          expect(turn.targetEvidence, isNotNull, reason: where);
          expect(titles, contains(turn.targetEvidence), reason: where);
          expect(turn.evidenceDecoys.length, 2, reason: where);
          expect(turn.evidenceDecoys.toSet().length, 2, reason: where);
          expect(turn.evidenceDecoys, isNot(contains(turn.targetEvidence)),
              reason: where);
          for (final decoy in turn.evidenceDecoys) {
            expect(titles, contains(decoy), reason: where);
          }
          expect((turn.evidenceNote ?? turn.contextNote)?.trim(), isNotEmpty,
              reason: where);
        }
      }
    });
  });
}
