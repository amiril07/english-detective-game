import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// Final grade for a closed case.
enum MasteryRank {
  s('S'),
  a('A'),
  b('B'),
  c('C');

  const MasteryRank(this.label);
  final String label;
}

/// Special accomplishments shown on the victory screen.
enum MasteryBadge {
  noHint(
    'Sharp Eye',
    'Won without ever choosing the wrong piece of evidence.',
  ),
  bluffBreaker(
    'Bluff Breaker',
    'Broke every Pressure Window with a perfect evidence match.',
  ),
  perfectCase(
    'Perfect Case',
    'Every answer was Case-Optimal.',
  ),
  ironNerve(
    'Iron Nerve',
    'Won without losing a single HP.',
  ),
  evidenceReader(
    'Evidence Reader',
    'Beat the boss case without ever missing the active claim.',
  );

  const MasteryBadge(this.label, this.description);
  final String label;
  final String description;
}

/// Raw counters gathered during one case, before scoring.
@immutable
class MasteryStats {
  const MasteryStats({
    required this.won,
    required this.optimalAnswers,
    required this.answeredTurns,
    required this.hp,
    required this.maxHp,
    required this.correctPicks,
    required this.picks,
    required this.criticalBreaks,
    required this.wrongPicks,
    required this.windowPicks,
    required this.perfectMatches,
    this.contextMisses = 0,
    this.boss = false,
  });

  final bool won;
  final int optimalAnswers;
  final int answeredTurns;
  final int hp;
  final int maxHp;

  /// Evidence picks that named the piece backing the active claim.
  final int correctPicks;

  /// Evidence picks attempted across the case.
  final int picks;

  final int criticalBreaks;
  final int wrongPicks;

  /// Picks made while the Pressure Window was open.
  final int windowPicks;

  /// Picks that landed a perfect match inside the Pressure Window.
  final int perfectMatches;

  /// Answers that were grammatically valid but missed the active claim (only
  /// tracked on Context & Evidence Reading turns).
  final int contextMisses;

  /// True for the final boss case, which unlocks the [MasteryBadge.evidenceReader]
  /// badge.
  final bool boss;

  double get accuracy =>
      answeredTurns == 0 ? 0 : optimalAnswers / answeredTurns;

  double get hpRatio => maxHp == 0 ? 0 : hp / maxHp;

  /// Share of evidence picks that matched the active claim. Cases without an
  /// evidence phase count as clean so they are not silently penalised.
  double get evidenceAccuracy => picks == 0 ? 1 : correctPicks / picks;
}

/// Scored result consumed by the victory / defeat overlay.
@immutable
class MasteryResult {
  const MasteryResult({
    required this.score,
    required this.rank,
    required this.badges,
    required this.accuracy,
    required this.criticalBreaks,
  });

  final int score;
  final MasteryRank rank;
  final Set<MasteryBadge> badges;
  final double accuracy;
  final int criticalBreaks;
}

/// Pure, testable scoring for the end-of-case evaluation.
///
/// Weights (max 1000):
///   - Case-Optimal answer accuracy ..... 400
///   - Detective HP left ................ 200
///   - Evidence accuracy ................ 100
///   - Perfect matches (300 each) ....... up to 600, then capped at 1000
///   - No wrong evidence picks .......... 50 (25 penalty per wrong pick)
class MasteryCalculator {
  MasteryCalculator._();

  static const int _accuracyWeight = 400;
  static const int _hpWeight = 200;
  static const int _evidenceWeight = 100;
  static const int _perfectBonus = 300;
  static const int _noWrongPickBonus = 50;
  static const int _wrongPickPenalty = 25;

  static MasteryResult evaluate(MasteryStats stats) {
    final noWrongPickBonus = math.max(
      0,
      _noWrongPickBonus - _wrongPickPenalty * stats.wrongPicks,
    );
    final raw = (_accuracyWeight * stats.accuracy +
            _hpWeight * stats.hpRatio +
            _evidenceWeight * stats.evidenceAccuracy +
            _perfectBonus * stats.perfectMatches +
            noWrongPickBonus)
        .round();
    final score = math.min(1000, raw);

    final rank = _rankFor(score, won: stats.won);
    return MasteryResult(
      score: score,
      rank: rank,
      badges: _badgesFor(stats),
      accuracy: stats.accuracy,
      criticalBreaks: stats.criticalBreaks,
    );
  }

  static MasteryRank _rankFor(int score, {required bool won}) {
    if (!won) return MasteryRank.c;
    if (score >= 850) return MasteryRank.s;
    if (score >= 700) return MasteryRank.a;
    if (score >= 500) return MasteryRank.b;
    return MasteryRank.c;
  }

  static Set<MasteryBadge> _badgesFor(MasteryStats stats) {
    if (!stats.won) return const <MasteryBadge>{};
    return {
      if (stats.wrongPicks == 0) MasteryBadge.noHint,
      if (stats.windowPicks > 0 && stats.perfectMatches >= stats.windowPicks)
        MasteryBadge.bluffBreaker,
      if (stats.answeredTurns > 0 &&
          stats.optimalAnswers == stats.answeredTurns)
        MasteryBadge.perfectCase,
      if (stats.hp == stats.maxHp) MasteryBadge.ironNerve,
      if (stats.boss && stats.contextMisses == 0) MasteryBadge.evidenceReader,
    };
  }
}
