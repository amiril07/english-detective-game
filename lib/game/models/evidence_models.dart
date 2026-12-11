import 'package:flutter/foundation.dart';

/// One evidence card shown after an answer.
@immutable
class EvidenceOption {
  const EvidenceOption({
    required this.title,
    required this.description,
    required this.correct,
  });

  final String title;
  final String description;

  /// True for the single piece of evidence that backs the active claim.
  final bool correct;
}

/// Outcome of one evidence pick, consumed by the evidence overlay.
@immutable
class EvidencePickResult {
  const EvidencePickResult({
    required this.claim,
    required this.chosenTitle,
    required this.correctTitle,
    required this.correct,
    required this.pressureDelta,
    required this.hpDelta,
    required this.perfectMatch,
    required this.bossComposure,
    required this.note,
    required this.headline,
    required this.detail,
  });

  /// The claim the player was asked to prove.
  final String claim;

  /// The evidence card the player picked.
  final String chosenTitle;

  /// The evidence card that actually backs the claim.
  final String correctTitle;

  final bool correct;
  final int pressureDelta;
  final int hpDelta;

  /// True when the pick landed inside the Pressure Window after an Optimal
  /// answer: the old Critical Break juice is reused for this.
  final bool perfectMatch;

  /// True when a wrong boss pick let the suspect regain composure.
  final bool bossComposure;

  /// Why the correct evidence proves the claim.
  final String note;

  final String headline;
  final String detail;
}
