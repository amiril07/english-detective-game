import 'package:flutter_test/flutter_test.dart';
import 'package:my_detective_game/game/models/mastery.dart';

MasteryStats _stats({
  bool won = true,
  int optimal = 3,
  int answered = 3,
  int hp = 3,
  int maxHp = 3,
  int correctPicks = 3,
  int picks = 3,
  int wrongPicks = 0,
  int critical = 0,
  int windowPicks = 0,
  int perfectMatches = 0,
  int contextMisses = 0,
  bool boss = false,
}) =>
    MasteryStats(
      won: won,
      optimalAnswers: optimal,
      answeredTurns: answered,
      hp: hp,
      maxHp: maxHp,
      correctPicks: correctPicks,
      picks: picks,
      criticalBreaks: critical,
      wrongPicks: wrongPicks,
      windowPicks: windowPicks,
      perfectMatches: perfectMatches,
      contextMisses: contextMisses,
      boss: boss,
    );

void main() {
  test('a clean win with perfect evidence reaches rank A', () {
    final result = MasteryCalculator.evaluate(_stats());
    expect(result.rank, MasteryRank.a);
    expect(result.score, 750);
    expect(result.badges, contains(MasteryBadge.noHint));
    expect(result.badges, contains(MasteryBadge.perfectCase));
    expect(result.badges, contains(MasteryBadge.ironNerve));
    expect(result.badges, isNot(contains(MasteryBadge.bluffBreaker)));
  });

  test('a perfect match pushes a flawless case to rank S', () {
    final result = MasteryCalculator.evaluate(_stats(perfectMatches: 1));
    expect(result.rank, MasteryRank.s);
    expect(result.score, 1000); // capped
  });

  test('a wrong evidence pick costs score and the no-hint badge', () {
    final without = MasteryCalculator.evaluate(_stats());
    final withWrongPick = MasteryCalculator.evaluate(
      _stats(picks: 3, correctPicks: 2, wrongPicks: 1),
    );
    expect(withWrongPick.score, lessThan(without.score));
    expect(withWrongPick.badges, isNot(contains(MasteryBadge.noHint)));
  });

  test('a loss always ranks C and grants no badges', () {
    final result = MasteryCalculator.evaluate(_stats(won: false, optimal: 1));
    expect(result.rank, MasteryRank.c);
    expect(result.badges, isEmpty);
  });

  test('a perfect match in every open window earns Bluff Breaker', () {
    final result = MasteryCalculator.evaluate(
      _stats(windowPicks: 2, perfectMatches: 2),
    );
    expect(result.badges, contains(MasteryBadge.bluffBreaker));
  });

  test('missing one open window denies Bluff Breaker', () {
    final result = MasteryCalculator.evaluate(
      _stats(windowPicks: 2, perfectMatches: 1),
    );
    expect(result.badges, isNot(contains(MasteryBadge.bluffBreaker)));
  });

  test('a clean boss win earns Evidence Reader', () {
    final result = MasteryCalculator.evaluate(_stats(boss: true));
    expect(result.badges, contains(MasteryBadge.evidenceReader));
  });

  test('missing the active claim once denies Evidence Reader', () {
    final result = MasteryCalculator.evaluate(
      _stats(boss: true, contextMisses: 1),
    );
    expect(result.badges, isNot(contains(MasteryBadge.evidenceReader)));
  });

  test('Evidence Reader is boss-only', () {
    final result = MasteryCalculator.evaluate(_stats(contextMisses: 0));
    expect(result.badges, isNot(contains(MasteryBadge.evidenceReader)));
  });
}
