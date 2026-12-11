import 'dart:math' as math;

import '../models/case_models.dart';
import '../models/evidence_models.dart';

/// Builds the three evidence cards shown after each answer.
///
/// Exactly one card is the turn's authored [InterrogationTurn.targetEvidence];
/// the other two come from the hand-written [InterrogationTurn.evidenceDecoys]
/// so a wrong pick is always plausible rather than random.
class EvidenceDeck {
  EvidenceDeck._();

  static const int optionCount = 3;

  static List<EvidenceOption> build({
    required CaseData caseData,
    required InterrogationTurn turn,
    math.Random? random,
  }) {
    final correctTitle = turn.targetEvidence;
    if (correctTitle == null || correctTitle.isEmpty) return const [];

    final byTitle = <String, Evidence>{
      for (final evidence in caseData.evidence) evidence.title: evidence,
    };
    final correct = byTitle[correctTitle];
    if (correct == null) return const [];

    final decoyTitles = <String>[];
    void take(String title) {
      if (decoyTitles.length >= optionCount - 1) return;
      if (title == correctTitle || decoyTitles.contains(title)) return;
      if (!byTitle.containsKey(title)) return;
      decoyTitles.add(title);
    }

    for (final title in turn.evidenceDecoys) {
      take(title);
    }
    // Safety net for hand-authored turns that forgot a decoy: fall back to the
    // case evidence so the pick never collapses to fewer than three cards.
    for (final evidence in caseData.evidence) {
      take(evidence.title);
    }

    final options = <EvidenceOption>[
      EvidenceOption(
        title: correct.title,
        description: correct.description,
        correct: true,
      ),
      for (final title in decoyTitles)
        EvidenceOption(
          title: byTitle[title]!.title,
          description: byTitle[title]!.description,
          correct: false,
        ),
    ];
    options.shuffle(random ?? math.Random());
    return options;
  }
}
