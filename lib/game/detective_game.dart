import 'dart:async';
import 'dart:math' as math;

import 'package:flame/components.dart' hide Timer;
import 'package:flame/effects.dart';
import 'package:flame/extensions.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'dart:ui' show Color, Paint;

import '../audio/interrogation_audio_controller.dart';
import 'components/suspect_component.dart';
import 'data/case_01.dart';
import 'data/evidence_deck.dart';
import 'models/case_models.dart';
import 'models/evidence_models.dart';
import 'models/mastery.dart';

/// UI states of the interrogation loop.
enum GamePhase {
  cutscene, // opening video before the case briefing
  caseIntro, // level briefing before the first question
  suspectDialogue, // State 1
  detectivePrompt, // State 2
  questionChoice, // State 3
  reaction, // suspect answers after your question
  evidencePick, // choose the evidence that backs the active claim
  caseModal, // Case File open (remembers the phase beneath it)
  ended,
}

class DetectiveGame extends FlameGame {
  DetectiveGame({CaseData? caseData})
      : caseData = caseData ?? case01,
        super(
          world: World(),
          // 1920x1080 fixed-resolution viewport (letterboxed on other ratios).
          camera:
              CameraComponent.withFixedResolution(width: 1920, height: 1080),
        );

  // ---- Overlay ids --------------------------------------------------------
  static const String hudOverlay = 'hud';
  static const String dialogueOverlay = 'dialogue';
  static const String caseOverlay = 'case';
  static const String cutsceneOverlay = 'cutscene';
  static const String introOverlay = 'intro';
  static const String resultOverlay = 'result';

  // ---- Tuning ---------------------------------------------------------------
  static final Vector2 resolution = Vector2(1920, 1080);
  static const int maxHp = 3;

  /// Pressure dealt by picking the evidence that backs the active claim.
  static const int evidenceBasePressure = 40;

  /// Extra pressure when the preceding answer was Case-Optimal.
  static const int evidenceOptimalBonus = 10;

  /// Extra pressure for a perfect match (Optimal answer + open Pressure
  /// Window). Reuses the old Critical Break juice.
  static const int evidencePerfectBonus = 25;

  /// A wrong boss pick lets him steady himself and shed this much pressure.
  static const int bossWrongComposure = 10;

  /// The Pressure Window opens from this share of the confession threshold.
  static const double pressureWindowRatio = 0.65;

  /// How long the pick verdict stays up before the next turn starts.
  static const Duration evidenceAdvanceDelay = Duration(milliseconds: 1700);

  final CaseData caseData;

  // ---- Observable state (read by the Flutter overlays) -------------------
  final ValueNotifier<GamePhase> phase =
      ValueNotifier(GamePhase.suspectDialogue);
  final ValueNotifier<int> hp = ValueNotifier(maxHp);
  final ValueNotifier<int> pressure = ValueNotifier(0);
  final ValueNotifier<int> turnIndex = ValueNotifier(0);
  final ValueNotifier<SuspectStance> stance = ValueNotifier(SuspectStance.calm);
  final ValueNotifier<SuspectMood> mood = ValueNotifier(SuspectMood.calm);
  final ValueNotifier<List<TagOption>> displayOptions = ValueNotifier(const []);
  final ValueNotifier<AnswerResult?> lastResult = ValueNotifier(null);
  final ValueNotifier<EndState?> endState = ValueNotifier(null);
  final ValueNotifier<MasteryResult?> mastery = ValueNotifier(null);

  // ---- Evidence table state ----------------------------------------------
  final ValueNotifier<List<EvidenceOption>> evidenceOptions =
      ValueNotifier(const []);
  final ValueNotifier<EvidencePickResult?> evidenceResult = ValueNotifier(null);

  /// Evidence picks that matched the active claim / all evidence picks made.
  final ValueNotifier<int> correctPicks = ValueNotifier(0);
  final ValueNotifier<int> evidencePicks = ValueNotifier(0);

  /// True while the suspect's guard is slipping - a perfect match now deals
  /// the bonus damage and runs the old Critical Break juice.
  final ValueNotifier<bool> pressureWindowOpen = ValueNotifier(false);

  bool _evidenceResolving = false;

  // ---- Audio juice --------------------------------------------------------
  /// Speech blips, voice ducking, impact SFX and adaptive tension BGM.
  final InterrogationAudioController audio = InterrogationAudioController();

  /// Incremented on a perfect match so the HUD can flash the screen.
  final ValueNotifier<int> impactFlash = ValueNotifier(0);

  /// Incremented when the detective takes damage so the HP bar can shake.
  final ValueNotifier<int> hpShake = ValueNotifier(0);

  Timer? _hitstopTimer;
  Timer? _evidenceAdvanceTimer;

  int _answeredTurns = 0;
  int _optimalAnswers = 0;
  int _perfectMatches = 0;
  int _wrongPicks = 0;
  int _windowPicks = 0;

  /// Answers that were grammatically fine but missed the boss's active claim.
  int _contextMisses = 0;

  bool _useMistakeVariant = false;

  /// Phase to restore when the Case File closes.
  GamePhase phaseBeforeCase = GamePhase.suspectDialogue;

  /// Called when the player leaves the game for the menu. Injected by the
  /// app shell so the Flame game stays independent of navigation.
  VoidCallback? onExitToMenu;

  /// Called when a case ends, with the win flag, star rating and mastery
  /// score. The app shell uses it to remember the player's best result.
  void Function(bool won, int stars, int score)? onCaseEnded;

  /// Leaves the interrogation and returns to the menu (result / HUD buttons).
  void exitToMenu() {
    onExitToMenu?.call();
  }

  late SuspectComponent suspect;
  final math.Random _rng = math.Random();

  /// The active question: the main-path turn, or its smug alternate when the
  /// previous answer was a slip.
  InterrogationTurn get currentTurn {
    if (_useMistakeVariant) {
      final alt = caseData.mistakeTurns[turnIndex.value];
      if (alt != null) return alt;
    }
    return caseData.turns[turnIndex.value];
  }

  /// The turn the evidence phase is proving: always the main-path turn, even
  /// when the player is answering a smug mistake variant.
  InterrogationTurn get evidenceTurn => caseData.turns[turnIndex.value];

  /// True while the player is on a "thief is pleased" alternate question.
  bool get onMistakeBranch =>
      _useMistakeVariant && caseData.mistakeTurns.containsKey(turnIndex.value);

  int get totalTurns => caseData.turns.length;

  /// 0..1 share of the confession threshold reached.
  double get pressureRatio =>
      (pressure.value / caseData.confessThreshold).clamp(0.0, 1.0);

  /// The Pressure Window opens once the suspect is visibly rattled
  /// (panicked phase). A perfect evidence match inside it hits hardest.
  bool get isPressureWindowOpen => pressureRatio >= pressureWindowRatio;

  // ---- Lifecycle ------------------------------------------------------------
  @override
  Future<void> onLoad() async {
    camera.viewfinder.anchor = Anchor.topLeft;

    // Background is oversized so screen-shake never reveals the edges, and is
    // cover-scaled so each case's art keeps its own aspect ratio.
    final bg = await loadSprite(caseData.backgroundAsset);
    final viewSize = resolution + Vector2.all(120);
    final bgScale = math.max(
      viewSize.x / bg.srcSize.x,
      viewSize.y / bg.srcSize.y,
    );
    final bgSize = bg.srcSize * bgScale;
    world.add(
      SpriteComponent(
        sprite: bg,
        position: Vector2(
          (resolution.x - bgSize.x) / 2,
          (resolution.y - bgSize.y) / 2,
        ),
        size: bgSize,
        priority: -20,
      ),
    );
    // Noir dimmer - keeps the bright crayon art from fighting the UI.
    world.add(
      RectangleComponent(
        position: Vector2(-60, -60),
        size: resolution + Vector2.all(120),
        paint: Paint()..color = const Color(0x8C140A06),
        priority: -10,
      ),
    );

    final sprites = <SuspectStance, Sprite>{
      for (final s in SuspectStance.values)
        s: await loadSprite(caseData.spriteAssetFor(s)),
    };
    suspect = SuspectComponent(sprites: sprites);
    await world.add(suspect);

    unawaited(audio.initialize());

    // Cases with a cutscene open on the heist; others go straight to the
    // briefing (restart always skips the video either way).
    _beginTurn(0);
    if (caseData.cutsceneAsset != null) {
      phase.value = GamePhase.cutscene;
      overlays.add(cutsceneOverlay);
    } else {
      phase.value = GamePhase.caseIntro;
      overlays.add(introOverlay);
    }
  }

  /// Called by the cutscene overlay when the video ends (or is skipped).
  void finishCutscene() {
    if (overlays.isActive(cutsceneOverlay)) overlays.remove(cutsceneOverlay);
    if (phase.value != GamePhase.cutscene) return;
    phase.value = GamePhase.caseIntro;
    overlays.add(introOverlay);
  }

  /// Leaves the briefing overlay and starts the first question.
  void startInterrogation() {
    if (overlays.isActive(introOverlay)) overlays.remove(introOverlay);
    if (phase.value != GamePhase.caseIntro) return;
    phase.value = GamePhase.suspectDialogue;
    // A button tap is a user gesture, so the browser allows audio to start
    // here even when the cutscene had to run muted.
    unawaited(audio.startMusic());
  }

  // ---- Flow -------------------------------------------------------------------
  /// Tap handler for dialogue boxes (suspect -> detective -> choices -> ...).
  void advance() {
    switch (phase.value) {
      case GamePhase.suspectDialogue:
        stopCurrentVoice();
        phase.value = GamePhase.detectivePrompt;
      case GamePhase.detectivePrompt:
        phase.value = GamePhase.questionChoice;
      case GamePhase.reaction:
        stopCurrentVoice();
        if (hp.value <= 0) {
          _afterReaction();
        } else {
          _enterEvidencePhase();
        }
      case GamePhase.evidencePick:
        // Evidence is picked by tapping a card; a stray tap only skips the
        // result panel once a card has actually been chosen.
        advanceEvidencePhase();
      case GamePhase.cutscene:
      case GamePhase.caseIntro:
      case GamePhase.questionChoice:
      case GamePhase.caseModal:
      case GamePhase.ended:
        break;
    }
  }

  void _beginTurn(int index) {
    turnIndex.value = index;
    // The boss shakes off some pressure between questions ("composure"), so
    // the player has to keep landing strong tags instead of coasting.
    if (index > 0 && caseData.pressureDecayPerTurn > 0) {
      pressure.value = _clamp(
        pressure.value - caseData.pressureDecayPerTurn,
        0,
        caseData.confessThreshold,
      );
    }
    final turnMood = currentTurn.mood;
    mood.value = turnMood;
    stance.value = turnMood.stance;
    suspect.setStance(turnMood.stance);
    suspect.setTalking(false);
    lastResult.value = null;
    evidenceOptions.value = const [];
    evidenceResult.value = null;
    _evidenceResolving = false;
    displayOptions.value = List<TagOption>.of(currentTurn.options)
      ..shuffle(_rng);
    _refreshPressureWindow();
    audio.setPressure(pressureRatio);
    phase.value = GamePhase.suspectDialogue;
  }

  /// Plays the audio side of a dialogue line. Called by [DialogueBoxOverlay]
  /// when a new line starts typing, so the typewriter, voice and BGM stay in
  /// sync.
  Future<void> beginSpokenLine({
    required String text,
    required SpeakerType speaker,
    required SuspectStance stance,
  }) async {
    // A line can outlive its phase (skip, restart, cutscene): never speak over
    // a screen that is not showing dialogue.
    if (phase.value != GamePhase.suspectDialogue &&
        phase.value != GamePhase.detectivePrompt &&
        phase.value != GamePhase.reaction) {
      return;
    }
    // No TTS: the audio controller plays a short vocal SFX for the current
    // expression, then pitched typewriter blips carry the rest of the line.
    await audio.playLineWithJuice(
      text: text,
      speaker: speaker,
      stance: stance,
    );
  }

  /// Drives the suspect's talking bounce from the typewriter.
  void setSuspectTalking(bool talking) {
    if (suspect.isLoaded) suspect.setTalking(talking);
  }

  /// Stops the current expression/voice line, e.g. when the player skips.
  void stopCurrentVoice() {
    unawaited(audio.stopLine());
    audio.setDucked(false);
  }

  /// Mirrors the Pressure Window onto the sprite's tell.
  void _refreshPressureWindow() {
    final open = isPressureWindowOpen;
    pressureWindowOpen.value = open;
    if (suspect.isLoaded) suspect.setPressureWindow(open: open);
  }

  /// Mood the suspect shifts into after an answer, driven by the answer grade
  /// and the pressure he is under.
  SuspectMood _moodAfterAnswer(TagGrade grade, int currentPressure) {
    final gate = caseData.confessThreshold;
    if (currentPressure >= gate * 0.9) return SuspectMood.desperate;
    if (currentPressure >= gate * 0.7) return SuspectMood.scared;
    return switch (grade) {
      TagGrade.optimal => SuspectMood.nervous,
      TagGrade.partial => SuspectMood.smug,
      TagGrade.offTopic => SuspectMood.angry,
      TagGrade.wrong => SuspectMood.smug,
    };
  }

  // ---- Evidence table ---------------------------------------------------------
  /// Deals the three evidence cards for the active claim. If a turn has no
  /// evidence data (grammar-only level), the phase is skipped.
  void _enterEvidencePhase() {
    if (phase.value != GamePhase.reaction) return;
    final options = EvidenceDeck.build(
      caseData: caseData,
      turn: evidenceTurn,
      random: _rng,
    );
    evidenceResult.value = null;
    if (options.isEmpty) {
      _afterReaction();
      return;
    }
    evidenceOptions.value = options;
    _evidenceResolving = false;
    phase.value = GamePhase.evidencePick;
  }

  /// Player taps one of the three evidence cards.
  void pickEvidence(int index) {
    if (phase.value != GamePhase.evidencePick || _evidenceResolving) return;
    final options = evidenceOptions.value;
    if (index < 0 || index >= options.length) return;

    _evidenceResolving = true;
    final pick = options[index];

    final grade = lastResult.value?.grade ?? TagGrade.partial;
    final optimal = grade == TagGrade.optimal;
    final windowOpen = pressureWindowOpen.value;
    final correct = pick.correct;

    var dp = 0;
    var hpDelta = 0;
    var perfect = false;
    var composure = false;
    if (correct) {
      dp = evidenceBasePressure;
      if (optimal) dp += evidenceOptimalBonus;
      if (optimal && windowOpen) {
        dp += evidencePerfectBonus;
        perfect = true;
      }
    } else if (caseData.boss) {
      dp = -bossWrongComposure;
      composure = true;
    }

    if (windowOpen) _windowPicks++;
    evidencePicks.value++;
    if (correct) {
      correctPicks.value++;
    } else {
      _wrongPicks++;
    }
    if (perfect) _perfectMatches++;

    pressure.value = _clamp(
      pressure.value + dp,
      0,
      caseData.confessThreshold,
    );
    hp.value = _clamp(hp.value + hpDelta, 0, maxHp);

    final confessed = pressure.value >= caseData.confessThreshold;
    if (confessed) {
      mood.value = SuspectMood.desperate;
    } else if (!correct) {
      mood.value = SuspectMood.smug;
    } else {
      mood.value = _moodAfterAnswer(grade, pressure.value);
    }

    var next = confessed
        ? SuspectStance.confessed
        : SuspectStance.fromPressure(
            pressure.value,
            threshold: caseData.confessThreshold,
          );
    if (!confessed && perfect) {
      next = switch (next) {
        SuspectStance.calm => SuspectStance.hesitant,
        SuspectStance.hesitant => SuspectStance.panicked,
        SuspectStance.panicked ||
        SuspectStance.confessed ||
        SuspectStance.laughing =>
          SuspectStance.confessed,
      };
    }
    stance.value = next;
    suspect.setStance(next);

    if (correct) {
      suspect.hit(heavy: perfect);
    } else {
      suspect.taunt();
    }

    if (perfect) {
      _perfectMatchJuice();
    } else if (dp >= 20) {
      shakeScreen(intensity: 18);
    }
    if (!correct) audio.playScoff();
    audio.setPressure(pressureRatio);

    evidenceResult.value = EvidencePickResult(
      claim: evidenceTurn.targetClaim ?? '',
      chosenTitle: pick.title,
      correctTitle: options.firstWhere((option) => option.correct).title,
      correct: correct,
      pressureDelta: dp,
      hpDelta: hpDelta,
      perfectMatch: perfect,
      bossComposure: composure,
      note: evidenceTurn.evidenceNote ?? evidenceTurn.contextNote ?? '',
      headline: perfect
          ? 'PERFECT MATCH!'
          : correct
              ? 'EVIDENCE MATCHED!'
              : 'WRONG EVIDENCE',
      detail: _evidenceDetail(
        pressureDelta: dp,
        correct: correct,
        perfect: perfect,
        composure: composure,
      ),
    );

    _scheduleEvidenceAdvance();
  }

  void _scheduleEvidenceAdvance() {
    _evidenceAdvanceTimer?.cancel();
    _evidenceAdvanceTimer = Timer(evidenceAdvanceDelay, advanceEvidencePhase);
  }

  String _evidenceDetail({
    required int pressureDelta,
    required bool correct,
    required bool perfect,
    required bool composure,
  }) {
    if (correct) {
      if (perfect) {
        return '+$pressureDelta pressure  •  optimal answer + open window';
      }
      return '+$pressureDelta pressure';
    }
    if (composure) {
      return '${-pressureDelta} pressure  •  he regains his composure';
    }
    return 'No pressure gained. The claim needed different evidence.';
  }

  /// Tap / timeout after an evidence pick: continue to the next turn.
  void advanceEvidencePhase() {
    if (phase.value != GamePhase.evidencePick) return;
    if (!_evidenceResolving && evidenceResult.value == null) return;
    _evidenceAdvanceTimer?.cancel();
    _evidenceResolving = false;
    evidenceOptions.value = const [];
    evidenceResult.value = null;
    _afterReaction();
  }

  void _afterReaction() {
    if (hp.value <= 0) {
      _end(false, EndReason.outOfHp);
    } else if (pressure.value >= caseData.confessThreshold) {
      _end(true, EndReason.confessed);
    } else if (turnIndex.value >= caseData.turns.length - 1) {
      _end(false, EndReason.outOfQuestions); // out of questions - he walks
    } else {
      _beginTurn(turnIndex.value + 1);
    }
  }

  void _end(bool won, EndReason reason) {
    final stars = won ? hp.value : 0;
    endState.value = EndState(
      won: won,
      stars: stars,
      reason: reason,
    );
    final result = MasteryCalculator.evaluate(
      MasteryStats(
        won: won,
        optimalAnswers: _optimalAnswers,
        answeredTurns: _answeredTurns,
        hp: hp.value,
        maxHp: maxHp,
        correctPicks: correctPicks.value,
        picks: evidencePicks.value,
        criticalBreaks: _perfectMatches,
        wrongPicks: _wrongPicks,
        windowPicks: _windowPicks,
        perfectMatches: _perfectMatches,
        contextMisses: _contextMisses,
        boss: caseData.boss,
      ),
    );
    mastery.value = result;
    onCaseEnded?.call(won, stars, result.score);
    phase.value = GamePhase.ended;
    overlays.add(resultOverlay);
  }

  void restart() {
    overlays.remove(resultOverlay);
    overlays.remove(caseOverlay);
    if (overlays.isActive(introOverlay)) overlays.remove(introOverlay);
    hp.value = maxHp;
    pressure.value = 0;
    endState.value = null;
    mastery.value = null;
    pressureWindowOpen.value = false;
    stance.value = SuspectStance.calm;
    suspect.setStance(SuspectStance.calm, instant: true);
    suspect.setPressureWindow(open: false);
    _answeredTurns = 0;
    _optimalAnswers = 0;
    _perfectMatches = 0;
    _wrongPicks = 0;
    _windowPicks = 0;
    _contextMisses = 0;
    _useMistakeVariant = false;
    _evidenceResolving = false;
    evidenceOptions.value = const [];
    evidenceResult.value = null;
    correctPicks.value = 0;
    evidencePicks.value = 0;
    _hitstopTimer?.cancel();
    _evidenceAdvanceTimer?.cancel();
    audio.setPressure(0);
    unawaited(audio.stopLine());
    audio.setDucked(false);
    // A restarted level is a new level: replay the case briefing first.
    _beginTurn(0);
    phase.value = GamePhase.caseIntro;
    overlays.add(introOverlay);
  }

  // ---- Answers ----------------------------------------------------------------
  /// Player picks one of the four tag questions.
  void submitAnswer(int index) {
    if (phase.value != GamePhase.questionChoice) return;
    if (index < 0 || index >= displayOptions.value.length) return;

    final option = displayOptions.value[index];
    final status = option.evaluationStatus;
    // Context rules decide the pressure tier: a grammar-valid answer that
    // chases a red herring only scores Partial, and a tricky-trap failure is
    // Off-Topic even though its tag "looks" right.
    final grade = status.grade;

    // A good answer no longer deals its pressure directly. Slips still cost
    // pressure/HP, and the evidence pick is what actually presses him.
    var dp = 0;
    var dh = 0;
    switch (grade) {
      case TagGrade.optimal:
      case TagGrade.partial:
        dp = 0;
      case TagGrade.offTopic:
        dp = -5;
      case TagGrade.wrong:
        dp = -10;
        dh = -1;
    }

    pressure.value = _clamp(pressure.value + dp, 0, caseData.confessThreshold);
    hp.value = _clamp(hp.value + dh, 0, maxHp);

    final confessed = pressure.value >= caseData.confessThreshold;
    mood.value = confessed
        ? SuspectMood.desperate
        : option.mood ?? _moodAfterAnswer(grade, pressure.value);
    var next = confessed
        ? SuspectStance.confessed
        : option.stance ??
            SuspectStance.fromPressure(
              pressure.value,
              threshold: caseData.confessThreshold,
            );
    stance.value = next;
    suspect.setStance(next);

    if (grade == TagGrade.optimal || grade == TagGrade.partial) {
      suspect.hit(heavy: false);
    } else if (dp < 0) {
      suspect.taunt();
    }

    if (dh < 0) {
      hpShake.value++;
      shakeScreen(intensity: 12.0 * -dh);
    }
    if (grade == TagGrade.offTopic || grade == TagGrade.wrong) {
      audio.playScoff();
    }
    audio.setPressure(pressureRatio);

    lastResult.value = AnswerResult(
      option: option,
      pressureDelta: dp,
      hpDelta: dh,
      intimidated: false,
      reaction: confessed ? caseData.confession : option.reaction,
      coach: option.coach,
      mood: mood.value,
      evaluation: option.evaluation,
      trickyPattern: option.trickyPattern,
      contextReason: option.contextReason,
    );

    _answeredTurns++;
    if (option.evaluation != null &&
        (status == TagEvaluationStatus.grammarValidOnly ||
            status == TagEvaluationStatus.trickyTrapFail)) {
      _contextMisses++;
    }

    // Case-Optimal + grammar-valid keeps the main path; tricky traps and
    // polarity errors send the next question down the "thief is pleased"
    // alternate.
    final slip = grade == TagGrade.offTopic || grade == TagGrade.wrong;
    _useMistakeVariant = slip;

    if (grade == TagGrade.optimal) _optimalAnswers++;

    phase.value = GamePhase.reaction;
  }

  // ---- Case file ----------------------------------------------------------------
  void openCase() {
    if (phase.value == GamePhase.caseModal ||
        phase.value == GamePhase.ended ||
        phase.value == GamePhase.caseIntro ||
        phase.value == GamePhase.cutscene) {
      return;
    }
    phaseBeforeCase = phase.value;
    // The evidence verdict must not advance to the next turn behind the modal.
    if (phase.value == GamePhase.evidencePick) _evidenceAdvanceTimer?.cancel();
    phase.value = GamePhase.caseModal;
    overlays.add(caseOverlay);
  }

  void closeCase() {
    if (phase.value != GamePhase.caseModal) return;
    phase.value = phaseBeforeCase;
    overlays.remove(caseOverlay);
    // Resume the verdict timer only if a pick is still being shown.
    if (phaseBeforeCase == GamePhase.evidencePick &&
        evidenceResult.value != null) {
      _scheduleEvidenceAdvance();
    }
  }

  // ---- Effects ------------------------------------------------------------------
  /// Shakes the whole world. Offsets sum to zero, so the camera always ends
  /// exactly where it started (even when shakes overlap).
  void shakeScreen({double intensity = 14, int steps = 8}) {
    final effects = <Effect>[];
    var sum = Vector2.zero();
    for (var i = 0; i < steps; i++) {
      final decay = 1 - i / steps;
      final offset = Vector2(
        (_rng.nextDouble() * 2 - 1) * intensity * decay,
        (_rng.nextDouble() * 2 - 1) * intensity * decay,
      );
      sum += offset;
      effects.add(MoveEffect.by(offset, LinearEffectController(0.035)));
    }
    effects.add(MoveEffect.by(-sum, LinearEffectController(0.035)));
    camera.viewfinder.add(SequenceEffect(effects));
  }

  /// Perfect-match impact: 60 ms hitstop, ~300 ms camera shake, a staggered
  /// sting, a screen flash and the sprite's scale pop (already triggered by
  /// [SuspectComponent.setStance]).
  void _perfectMatchJuice() {
    audio.playImpact();
    impactFlash.value++;
    shakeScreen(intensity: 30, steps: 9);
    if (_hitstopTimer?.isActive ?? false) return;
    pauseEngine();
    _hitstopTimer = Timer(const Duration(milliseconds: 60), resumeEngine);
  }

  @override
  void onRemove() {
    _hitstopTimer?.cancel();
    _evidenceAdvanceTimer?.cancel();
    unawaited(audio.dispose());
    super.onRemove();
  }

  static int _clamp(int v, int lo, int hi) => math.min(hi, math.max(lo, v));
}
