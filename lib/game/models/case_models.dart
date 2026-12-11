import 'package:flutter/foundation.dart';

/// Suspect expression, driven by how much pressure the detective has applied.
enum SuspectStance {
  calm('Calm'),
  hesitant('Hesitant'),
  panicked('Panicked'),
  confessed('Confessed'),
  laughing('Laughing');

  const SuspectStance(this.label);
  final String label;

  /// Path relative to Flame's image prefix (assets/images/).
  String get spriteAsset => switch (this) {
        SuspectStance.laughing =>
          'characters/Smug Balaclava Laughing Sticker.png',
        _ => 'characters/suspect_$name.png',
      };

  /// Full asset path for Flutter `Image.asset`.
  String get portraitAsset => switch (this) {
        SuspectStance.laughing =>
          'assets/images/characters/Smug Balaclava Laughing Sticker.png',
        _ => 'assets/images/characters/portrait_$name.png',
      };

  static SuspectStance fromPressure(int pressure, {int threshold = 100}) {
    final gate = threshold <= 0 ? 100 : threshold;
    if (pressure >= gate) return SuspectStance.confessed;
    if (pressure >= gate * 0.7) return SuspectStance.panicked;
    if (pressure >= gate * 0.3) return SuspectStance.hesitant;
    return SuspectStance.calm;
  }
}

/// The suspect's emotional state for a turn. Each turn authors its own mood,
/// and it shifts after every answer; the sprite stance is derived from it
/// (and from pressure).
enum SuspectMood {
  calm('Calm', 'Cool and controlled'),
  smug('Smug', 'Thinks he is two steps ahead'),
  laughing('Laughing', 'Savouring your mistake'),
  nervous('Nervous', 'His story is starting to crack'),
  angry('Angry', 'Pushes back hard'),
  scared('Scared', 'Losing his nerve'),
  desperate('Desperate', 'Cornered and dangerous');

  const SuspectMood(this.label, this.description);
  final String label;
  final String description;

  SuspectStance get stance => switch (this) {
        SuspectMood.laughing => SuspectStance.laughing,
        SuspectMood.calm || SuspectMood.smug => SuspectStance.calm,
        SuspectMood.nervous || SuspectMood.angry => SuspectStance.hesitant,
        SuspectMood.scared || SuspectMood.desperate => SuspectStance.panicked,
      };

  static SuspectMood fromName(String? raw) {
    final key = (raw ?? '').toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
    return switch (key) {
      'smug' || 'confident' || 'arrogant' => SuspectMood.smug,
      'nervous' || 'anxious' || 'hesitant' => SuspectMood.nervous,
      'angry' || 'irritated' || 'hostile' => SuspectMood.angry,
      'scared' || 'afraid' || 'fearful' => SuspectMood.scared,
      'desperate' || 'cornered' => SuspectMood.desperate,
      'laughing' || 'laugh' || 'amused' => SuspectMood.laughing,
      _ => SuspectMood.calm,
    };
  }
}

/// How good a Tag Question answer is. Order matters (best -> worst).
enum TagGrade {
  optimal('Case-Optimal'),
  partial('Partial'),
  offTopic('Off-Topic'),
  wrong('Wrong');

  const TagGrade(this.label);
  final String label;
}

/// Scores an answer on TWO axes: grammar accuracy and case-context accuracy.
///
/// The boss case uses this so a grammatically correct tag can still be a bad
/// answer when it chases a red herring or ignores the active evidence.
enum TagEvaluationStatus {
  caseOptimal(
    'Case-Optimal',
    'Grammar correct, on the active claim, and supported by the evidence.',
  ),
  grammarValidOnly(
    'Grammar Valid',
    'Grammar is correct, but it attacks a side issue instead of the active claim.',
  ),
  trickyTrapFail(
    'Tricky Trap',
    'Fell for a tricky grammar pattern hidden in the sentence.',
  ),
  polarityOrAuxErr(
    'Polarity / Aux Error',
    'Wrong polarity, auxiliary, or tag pronoun.',
  );

  const TagEvaluationStatus(this.label, this.description);
  final String label;
  final String description;

  bool get isCaseOptimal => this == TagEvaluationStatus.caseOptimal;

  /// Pressure tier this status maps onto.
  TagGrade get grade => switch (this) {
        TagEvaluationStatus.caseOptimal => TagGrade.optimal,
        TagEvaluationStatus.grammarValidOnly => TagGrade.partial,
        TagEvaluationStatus.trickyTrapFail => TagGrade.offTopic,
        TagEvaluationStatus.polarityOrAuxErr => TagGrade.wrong,
      };
}

/// The tricky grammar family a Tag Question is testing.
enum TrickyPatternType {
  standardAux('Standard Auxiliary'),
  negativeAdverb('Negative Adverb'),
  imperativeRequest('Imperative / Request'),
  indefiniteSubject('Indefinite Subject'),
  haveMainVsAux('Have: Main vs Auxiliary');

  const TrickyPatternType(this.label);
  final String label;
}

/// What the detective is trying to pin down on a given turn.
enum InterrogationTargetType {
  timeAlibi('Time Alibi'),
  locationAlibi('Location Alibi'),
  accessDenial('Access Denial'),
  evidenceContradiction('Evidence Contradiction'),
  logicalContradiction('Logical Contradiction'),
  motive('Motive / Red Herring');

  const InterrogationTargetType(this.label);
  final String label;
}

/// One answer button. Every option carries its own reaction, coaching note and
/// suspect expression, so four options can land differently even when they
/// share a grade.
@immutable
class TagOption {
  const TagOption(
    this.text,
    this.grade, {
    required this.reaction,
    required this.coach,
    this.stance,
    this.mood,
    this.evaluation,
    this.trickyPattern,
    this.contextReason,
  });

  final String text;
  final TagGrade grade;

  /// What the suspect says when this exact option is chosen.
  final String reaction;

  /// One-line grammar note shown after answering.
  final String coach;

  /// Exact expression to snap the suspect into (null = pressure-driven).
  final SuspectStance? stance;

  /// Exact mood label for the HUD (null = grade-driven).
  final SuspectMood? mood;

  /// Context & Evidence Reading status. Null for the hand-authored levels that
  /// only score grammar; the boss case fills it in for every option.
  final TagEvaluationStatus? evaluation;

  /// Grammar family this option is testing (null = not tagged).
  final TrickyPatternType? trickyPattern;

  /// One-line explanation of why this option does or does not hit the active
  /// claim and its evidence. Shown in the reaction feedback.
  final String? contextReason;

  /// Status to show/score for this option, falling back to its grade.
  TagEvaluationStatus get evaluationStatus =>
      evaluation ?? _statusForGrade(grade);

  static TagEvaluationStatus _statusForGrade(TagGrade grade) => switch (grade) {
        TagGrade.optimal => TagEvaluationStatus.caseOptimal,
        TagGrade.partial => TagEvaluationStatus.grammarValidOnly,
        TagGrade.offTopic => TagEvaluationStatus.trickyTrapFail,
        TagGrade.wrong => TagEvaluationStatus.polarityOrAuxErr,
      };
}

@immutable
class Evidence {
  const Evidence({
    required this.title,
    required this.description,
    this.unlockTurn = 0,
  });

  final String title;
  final String description;

  /// Turn index (0-based) from which this clue is visible in the Case File.
  final int unlockTurn;
}

@immutable
class InterrogationTurn {
  const InterrogationTurn({
    required this.suspectLine,
    required this.detectivePrompt,
    required this.options,
    this.mood = SuspectMood.calm,
    this.targetType,
    this.targetClaim,
    this.targetEvidence,
    this.evidenceDecoys = const [],
    this.evidenceNote,
    this.contextNote,
  });

  /// What the suspect says (State 1).
  final String suspectLine;

  /// The suspect's emotional state while this question is asked.
  final SuspectMood mood;

  /// The detective's incomplete sentence; the blank is written as `____`.
  final String detectivePrompt;

  /// Exactly four options (one per grade).
  final List<TagOption> options;

  /// What this turn is trying to pin down (null = grammar-only level).
  final InterrogationTargetType? targetType;

  /// The one-sentence claim under attack, shown in the ACTIVE TARGET panel.
  final String? targetClaim;

  /// Evidence title (from [CaseData.evidence]) that carries this turn.
  final String? targetEvidence;

  /// Two authored decoy evidence titles shown beside [targetEvidence] in the
  /// evidence pick. Kept hand-written so every turn has fair, plausible wrong
  /// answers instead of random ones.
  final List<String> evidenceDecoys;

  /// One-line explanation of why [targetEvidence] proves the active claim.
  /// Falls back to [contextNote] when null.
  final String? evidenceNote;

  /// Short contextual hint about the evidence / trap in this turn.
  final String? contextNote;

  /// Boss turns (and any hand-authored turn with a target) run the Context &
  /// Evidence Reading rules instead of plain grammar scoring.
  bool get hasContext => targetType != null || targetClaim != null;
}

@immutable
class CaseData {
  const CaseData({
    required this.code,
    required this.title,
    required this.briefing,
    required this.alibi,
    required this.evidence,
    required this.turns,
    required this.confession,
    required this.rules,
    this.mistakeTurns = const {},
    this.backgroundAsset = 'background/bg_detective_office.png',
    this.cutsceneAsset = 'assets/video/Thief_Heist_Busted_new_detective.mp4',
    this.confessThreshold = 100,
    this.pressureDecayPerTurn = 0,
    this.boss = false,
    this.spriteAssets,
    this.portraitAssets,
  });

  final String code;
  final String title;
  final String briefing;
  final String alibi;
  final List<Evidence> evidence;

  /// Main path, one question per turn.
  final List<InterrogationTurn> turns;

  /// Alternate question per turn index, used when the previous answer was a
  /// slip (Off-Topic / Wrong). The suspect is smug in these variants.
  final Map<int, InterrogationTurn> mistakeTurns;

  final String confession;
  final List<String> rules;

  /// Background sprite, relative to Flame's image prefix (assets/images/).
  final String backgroundAsset;

  /// Opening video for this case. Null skips the cutscene and opens on the
  /// briefing - useful for cases with a different story.
  final String? cutsceneAsset;

  /// Pressure needed to force a confession. Higher = harder case.
  final int confessThreshold;

  /// Pressure the suspect shakes off at the start of every turn after the
  /// first. Boss cases use this so the detective has to keep pressing instead
  /// of relying on early momentum.
  final int pressureDecayPerTurn;

  /// Marks the level as a boss encounter (harder tuning, boss styling on the
  /// level select and in the briefing).
  final bool boss;

  /// Optional per-case suspect art overrides (relative to assets/images/).
  final Map<SuspectStance, String>? spriteAssets;

  /// Optional per-case portrait overrides (full asset paths for Flutter).
  final Map<SuspectStance, String>? portraitAssets;

  /// Sprite path for [stance], falling back to the shared thief art.
  String spriteAssetFor(SuspectStance stance) =>
      spriteAssets?[stance] ?? stance.spriteAsset;

  /// Portrait path for [stance], falling back to the shared thief art.
  String portraitAssetFor(SuspectStance stance) =>
      portraitAssets?[stance] ?? stance.portraitAsset;
}

/// Outcome of one answer, consumed by the UI for feedback.
@immutable
class AnswerResult {
  const AnswerResult({
    required this.option,
    required this.pressureDelta,
    required this.hpDelta,
    required this.intimidated,
    required this.reaction,
    required this.coach,
    this.criticalBreak = false,
    this.counterPunished = false,
    this.mood = SuspectMood.calm,
    this.evaluation,
    this.trickyPattern,
    this.contextReason,
  });

  final TagOption option;
  final int pressureDelta;
  final int hpDelta;
  final bool intimidated;
  final String reaction;
  final String coach;

  /// The suspect's mood when this answer landed.
  final SuspectMood mood;

  /// True when an optimal Intimidate landed while the Pressure Window was
  /// open: 2.5x damage and a stance advance.
  final bool criticalBreak;

  /// True when a reckless Intimidate was answered with a counter-attack:
  /// double HP loss and the suspect regains composure.
  final bool counterPunished;

  /// Context & Evidence Reading verdict for this answer. Null on grammar-only
  /// levels, or when the option was not tagged.
  final TagEvaluationStatus? evaluation;

  /// Grammar family the chosen option tested.
  final TrickyPatternType? trickyPattern;

  /// Why the answer did or did not hit the active claim.
  final String? contextReason;

  TagGrade get grade => option.grade;

  /// True when the answer is grammatically fine but missed the case context:
  /// either a red-herring chase or a tricky-grammar failure.
  bool get contextMiss =>
      evaluation == TagEvaluationStatus.grammarValidOnly ||
      evaluation == TagEvaluationStatus.trickyTrapFail;
}

/// Why the interrogation ended.
enum EndReason {
  confessed,
  outOfHp,
  outOfQuestions,
}

@immutable
class EndState {
  const EndState({
    required this.won,
    required this.stars,
    required this.reason,
  });

  final bool won;
  final int stars;
  final EndReason reason;
}
