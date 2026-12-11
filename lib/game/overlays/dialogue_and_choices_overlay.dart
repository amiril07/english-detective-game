import 'package:flutter/material.dart';

import '../../audio/interrogation_audio_controller.dart';
import '../../ui/overlays/dialogue_box_overlay.dart';
import '../detective_game.dart';
import '../models/case_models.dart';
import '../ui_theme.dart';
import 'evidence_pick_view.dart';
import 'stage.dart';

/// Switches between the three screen states:
///   1. Suspect dialogue   2. Detective prompt   3. 2x2 tag-question choices
/// (+ the suspect's reaction after answering).
class DialogueAndChoicesOverlay extends StatelessWidget {
  const DialogueAndChoicesOverlay({super.key, required this.game});

  final DetectiveGame game;

  @override
  Widget build(BuildContext context) {
    return Stage(
      children: [
        Positioned.fill(
          child: ValueListenableBuilder<GamePhase>(
            valueListenable: game.phase,
            builder: (context, phase, _) {
              // While the Case File is open, keep showing what's underneath.
              final shown =
                  phase == GamePhase.caseModal ? game.phaseBeforeCase : phase;
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.05),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                layoutBuilder: (current, previous) => Stack(
                  fit: StackFit.expand,
                  children: [...previous, if (current != null) current],
                ),
                child: _contentFor(shown),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _contentFor(GamePhase shown) {
    final key = ValueKey('${shown.name}-${game.turnIndex.value}');
    switch (shown) {
      case GamePhase.suspectDialogue:
        return _DialoguePage(
          key: key,
          game: game,
          speaker: 'SUSPECT',
          speakerType: SpeakerType.suspect,
          stance: game.stance.value,
          portrait: game.caseData.portraitAssetFor(game.stance.value),
          text: game.currentTurn.suspectLine,
        );
      case GamePhase.detectivePrompt:
        return _DialoguePage(
          key: key,
          game: game,
          speaker: 'DETECTIVE',
          speakerType: SpeakerType.detective,
          stance: SuspectStance.calm,
          portrait: UiTheme.img('characters/portrait_detective.png'),
          text: game.currentTurn.detectivePrompt,
        );
      case GamePhase.reaction:
        final result = game.lastResult.value!;
        return _DialoguePage(
          key: key,
          game: game,
          speaker: 'SUSPECT',
          speakerType: SpeakerType.suspect,
          stance: game.stance.value,
          portrait: game.caseData.portraitAssetFor(game.stance.value),
          text: result.reaction,
          result: result,
        );
      case GamePhase.questionChoice:
        return _ChoicePage(key: key, game: game);
      case GamePhase.evidencePick:
        return EvidencePickView(key: key, game: game);
      case GamePhase.cutscene:
      case GamePhase.caseIntro:
      case GamePhase.caseModal:
      case GamePhase.ended:
        return SizedBox.shrink(key: key);
    }
  }
}

// ===========================================================================
// Dialogue box (States 1 & 2 + reaction)
// ===========================================================================

class _DialoguePage extends StatelessWidget {
  const _DialoguePage({
    super.key,
    required this.game,
    required this.speaker,
    required this.speakerType,
    required this.stance,
    required this.portrait,
    required this.text,
    this.result,
  });

  final DetectiveGame game;
  final String speaker;
  final SpeakerType speakerType;
  final SuspectStance stance;
  final String portrait;
  final String text;
  final AnswerResult? result;

  static const double boxW = 1200;
  static const double boxH = 348;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (result != null)
          Positioned(
            left: (Stage.width - boxW) / 2,
            width: boxW,
            bottom: 28 + boxH + 10,
            child: _FeedbackChip(result: result!),
          ),
        Positioned(
          left: (Stage.width - boxW) / 2,
          bottom: 28,
          width: boxW,
          height: boxH,
          child: DialogueBoxOverlay(
            speaker: speaker,
            speakerType: speakerType,
            text: text,
            stance: stance,
            portraitAsset: portrait,
            onAdvance: game.advance,
            audio: game.audio,
            onLineStart: () => game.beginSpokenLine(
              text: text,
              speaker: speakerType,
              stance: stance,
            ),
            onSkip: game.stopCurrentVoice,
            onTypingChanged: (typing) => game.setSuspectTalking(
              typing && speakerType == SpeakerType.suspect,
            ),
          ),
        ),
      ],
    );
  }
}

class _FeedbackChip extends StatelessWidget {
  const _FeedbackChip({required this.result});
  final AnswerResult result;

  @override
  Widget build(BuildContext context) {
    final status = result.evaluation;
    final color = status != null
        ? UiTheme.evaluationColor(status)
        : UiTheme.gradeColor(result.grade);
    final parts = <String>[
      if (result.pressureDelta != 0)
        '${result.pressureDelta > 0 ? '+' : ''}${result.pressureDelta} pressure',
      if (result.hpDelta != 0) '${result.hpDelta} HP',
    ];
    final headline = [
      (status?.label ?? result.grade.label).toUpperCase(),
      if (result.intimidated) 'INTIMIDATE',
      if (result.criticalBreak) 'CRITICAL BREAK +300',
      if (result.counterPunished) 'COUNTER-PUNISH',
      ...parts,
    ].join('  •  ');

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.6, end: 1),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.scale(
            scale: v, alignment: Alignment.bottomCenter, child: child),
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
          decoration: BoxDecoration(
            color: UiTheme.parchment,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color, width: 5),
            boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 12)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '"${result.option.text}"   $headline',
                textAlign: TextAlign.center,
                style: UiTheme.display(size: 30, color: color, height: 1.1),
              ),
              const SizedBox(height: 6),
              Text(
                result.coach,
                textAlign: TextAlign.center,
                style: UiTheme.text(
                    size: 26, weight: FontWeight.w600, height: 1.2),
              ),
              if (result.contextReason != null) ...[
                const SizedBox(height: 6),
                Text(
                  result.contextReason!,
                  textAlign: TextAlign.center,
                  style: UiTheme.text(
                    size: 24,
                    weight: FontWeight.w600,
                    color: UiTheme.inkSoft,
                    style: FontStyle.italic,
                    height: 1.2,
                  ),
                ),
              ],
              if (result.trickyPattern != null) ...[
                const SizedBox(height: 4),
                Text(
                  'GRAMMAR TRAP: ${result.trickyPattern!.label.toUpperCase()}',
                  textAlign: TextAlign.center,
                  style: UiTheme.display(
                      size: 21, color: color, letterSpacing: 2, height: 1),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ===========================================================================
// State 3: prompt strip + 2x2 grid + tactical pills
// ===========================================================================

class _ChoicePage extends StatelessWidget {
  const _ChoicePage({super.key, required this.game});
  final DetectiveGame game;

  static const double gridLeft = 388;
  static const double btnW = 565;
  static const double btnH = 140;
  static const double gap = 14;

  @override
  Widget build(BuildContext context) {
    final turn = game.currentTurn;
    return Stack(
      children: [
        // Detective's incomplete sentence
        Positioned(
          left: gridLeft,
          width: btnW * 2 + gap,
          top: 560,
          height: 150,
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(UiTheme.img('ui/frame_strip.png'),
                    fit: BoxFit.fill),
              ),
              Positioned(
                left: 70,
                right: 70,
                top: 24,
                bottom: 24,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text.rich(
                    TextSpan(
                      style: UiTheme.text(size: 46, height: 1.1),
                      children: [
                        for (final (i, part)
                            in turn.detectivePrompt.split('____').indexed) ...[
                          if (i > 0)
                            TextSpan(
                              text: '_____',
                              style: UiTheme.display(
                                  size: 46, color: UiTheme.rust),
                            ),
                          TextSpan(text: part),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // 2x2 grid
        ListenableBuilder(
          listenable: game.displayOptions,
          builder: (_, __) {
            final options = game.displayOptions.value;
            return Stack(
              children: [
                for (var i = 0; i < options.length; i++)
                  Positioned(
                    left: gridLeft + (i % 2) * (btnW + gap),
                    top: 726 + (i ~/ 2) * (btnH + gap),
                    width: btnW,
                    height: btnH,
                    child: _ChoiceButton(
                      option: options[i],
                      enterDelayIndex: i,
                      onTap: () => game.submitAnswer(i),
                    ),
                  ),
              ],
            );
          },
        ),
        // Evidence reminder (left)
        const Positioned(
          left: 44,
          top: 726,
          width: 310,
          child: _EvidenceHint(),
        ),
        // Mode note (right)
        Positioned(
          right: 44,
          top: 726,
          width: 310,
          height: btnH * 2 + gap,
          child: _ModeNote(game: game),
        ),
      ],
    );
  }
}

class _ChoiceButton extends StatefulWidget {
  const _ChoiceButton({
    required this.option,
    required this.enterDelayIndex,
    required this.onTap,
  });

  final TagOption option;
  final int enterDelayIndex;
  final VoidCallback onTap;

  @override
  State<_ChoiceButton> createState() => _ChoiceButtonState();
}

class _ChoiceButtonState extends State<_ChoiceButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 260 + 90 * widget.enterDelayIndex),
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.scale(scale: 0.85 + 0.15 * v, child: child),
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? 0.95 : 1,
          duration: const Duration(milliseconds: 80),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(UiTheme.img('ui/frame_choice.png'),
                    fit: BoxFit.fill),
              ),
              Positioned.fill(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 44, vertical: 26),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        widget.option.text,
                        style: UiTheme.display(size: 58, height: 1),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Left-hand reminder that every answer is followed by an evidence pick.
class _EvidenceHint extends StatelessWidget {
  const _EvidenceHint();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        color: UiTheme.parchment.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: UiTheme.woodDark, width: 4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'EVIDENCE',
            style: UiTheme.display(
              size: 22,
              color: UiTheme.rust,
              letterSpacing: 3,
              height: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'After you answer, pick the one exhibit that proves the active '
            'claim. The right pick deals pressure; the wrong pick gains '
            'nothing.',
            style: UiTheme.text(
              size: 18,
              weight: FontWeight.w600,
              color: UiTheme.inkSoft,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.fact_check_rounded,
                  size: 24, color: Color(0xFF2E7D32)),
              const SizedBox(width: 6),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Right pick +40 pressure',
                    style: UiTheme.text(
                      size: 16,
                      weight: FontWeight.w700,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Bottom-right panel: the turn counter plus a small Pressure Window tell.
class _ModeNote extends StatelessWidget {
  const _ModeNote({required this.game});
  final DetectiveGame game;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([game.turnIndex, game.pressureWindowOpen]),
      builder: (_, __) {
        final window = game.pressureWindowOpen.value;
        return Container(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
          decoration: BoxDecoration(
            color: UiTheme.parchment.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: UiTheme.woodDark, width: 4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TURN',
                style: UiTheme.display(
                    size: 24, color: UiTheme.rust, letterSpacing: 3, height: 1),
              ),
              const SizedBox(height: 6),
              Text(
                '${game.turnIndex.value + 1} / ${game.totalTurns}',
                style: UiTheme.display(size: 46, height: 1),
              ),
              const Spacer(),
              AnimatedOpacity(
                opacity: window ? 1 : 0.25,
                duration: const Duration(milliseconds: 220),
                child: Row(
                  children: [
                    _WindowIcon(open: window),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          window ? 'WINDOW OPEN' : 'WINDOW CLOSED',
                          style: UiTheme.text(
                            size: 22,
                            weight: FontWeight.w700,
                            color: window ? UiTheme.rust : UiTheme.inkSoft,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WindowIcon extends StatefulWidget {
  const _WindowIcon({required this.open});
  final bool open;

  @override
  State<_WindowIcon> createState() => _WindowIconState();
}

class _WindowIconState extends State<_WindowIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.open) _c.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant _WindowIcon old) {
    super.didUpdateWidget(old);
    if (widget.open && !_c.isAnimating) {
      _c.repeat(reverse: true);
    } else if (!widget.open) {
      _c.stop();
      _c.value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.open
              ? Color.lerp(UiTheme.rust, const Color(0xFFFFD75E), _c.value)
              : UiTheme.inkSoft.withValues(alpha: 0.35),
          border: Border.all(color: UiTheme.woodDark, width: 2),
        ),
        child: Icon(
          Icons.visibility_rounded,
          size: 20,
          color: widget.open ? Colors.white : UiTheme.inkSoft,
        ),
      ),
    );
  }
}
