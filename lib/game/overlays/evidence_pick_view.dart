import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../detective_game.dart';
import '../models/case_models.dart';
import '../models/evidence_models.dart';
import '../ui_theme.dart';

/// Evidence pick shown after every answer.
///
/// The player is handed three exhibits: exactly one proves the claim the
/// detective just pressed. The claim banner lives in the band below the
/// suspect's face, and the three cards sit lower still, so nothing covers the
/// character art.
class EvidencePickView extends StatefulWidget {
  const EvidencePickView({super.key, required this.game});

  final DetectiveGame game;

  @override
  State<EvidencePickView> createState() => _EvidencePickViewState();
}

class _EvidencePickViewState extends State<EvidencePickView> {
  static const double _cardW = 250;
  static const double _cardH = 360;
  static const double _spacing = 300;
  static const double _fanW = 1100;

  int? _hovered;

  DetectiveGame get game => widget.game;

  @override
  void initState() {
    super.initState();
    // A freshly dealt spread always starts un-hovered.
    widget.game.evidenceOptions.addListener(_clearHover);
  }

  @override
  void dispose() {
    widget.game.evidenceOptions.removeListener(_clearHover);
    widget.game.audio.stopCardHover();
    super.dispose();
  }

  void _clearHover() {
    if (_hovered == null) return;
    game.audio.stopCardHover();
    setState(() => _hovered = null);
  }

  /// Every fresh card entry restarts the soft hover sample; leaving the card
  /// (or the whole spread) cuts it so the next hover starts clean.
  void _hover(int? index) {
    if (index == _hovered) return;
    if (index == null) {
      game.audio.stopCardHover();
    } else {
      game.audio.playCardHover();
    }
    setState(() => _hovered = index);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        game.evidenceOptions,
        game.evidenceResult,
        game.lastResult,
        game.pressureWindowOpen,
      ]),
      builder: (_, __) {
        final options = game.evidenceOptions.value;
        if (options.isEmpty) return const SizedBox.shrink();
        final result = game.evidenceResult.value;
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: result == null ? null : game.advanceEvidencePhase,
          // A stack of positioned children has no intrinsic size, so it must
          // fill the stage or it collapses to 0x0 and stops taking taps.
          child: SizedBox.expand(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: 432,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: result == null
                        ? _ClaimPanel(
                            claim: game.evidenceTurn.targetClaim ?? '',
                            answer: game.lastResult.value,
                            windowOpen: game.pressureWindowOpen.value,
                          )
                        : _VerdictPanel(result: result),
                  ),
                ),
                Positioned(
                  left: (1920 - _fanW) / 2,
                  top: 596,
                  width: _fanW,
                  height: 460,
                  child: MouseRegion(
                    onExit: (_) => _hover(null),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Clearing region behind the cards: the felt between
                        // two cards drops the hover instead of leaving it
                        // stuck.
                        Positioned.fill(
                          child: MouseRegion(
                            onEnter: (_) => _hover(null),
                            child: const SizedBox.expand(),
                          ),
                        ),
                        // Soft table shadow under the spread.
                        Positioned(
                          left: 150,
                          right: 150,
                          bottom: 22,
                          height: 56,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(40),
                              gradient: RadialGradient(
                                colors: [
                                  Colors.black.withValues(alpha: 0.5),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                        for (final i in _fanOrder(options.length))
                          _positionedCard(
                              i, options.length, options[i], result),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Draws the hovered card last so it lifts above its neighbours.
  List<int> _fanOrder(int count) => List<int>.generate(count, (i) => i)
    ..sort((a, b) {
      if (a == _hovered) return 1;
      if (b == _hovered) return -1;
      return a.compareTo(b);
    });

  Widget _positionedCard(
    int index,
    int count,
    EvidenceOption option,
    EvidencePickResult? result,
  ) {
    final center = (count - 1) / 2;
    final t = index - center;
    final hovered = _hovered == index && result == null;
    final lift = hovered ? 26.0 : 0.0;
    final angle = t * 0.03;
    final shownAngle = hovered ? angle * 0.2 : angle;

    return AnimatedPositioned(
      key: ValueKey('evidence-${option.title}'),
      duration: const Duration(milliseconds: 170),
      curve: Curves.easeOutCubic,
      left: _fanW / 2 - _cardW / 2 + t * _spacing,
      top: 44 + t.abs() * 10 - lift,
      width: _cardW,
      height: _cardH,
      child: AnimatedRotation(
        turns: shownAngle / (2 * math.pi),
        alignment: Alignment.bottomCenter,
        duration: const Duration(milliseconds: 170),
        curve: Curves.easeOutCubic,
        child: AnimatedScale(
          scale: hovered ? 1.05 : 1,
          alignment: Alignment.bottomCenter,
          duration: const Duration(milliseconds: 170),
          curve: Curves.easeOutCubic,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: result == null ? (_) => _hover(index) : null,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: result == null
                  ? () {
                      _hover(null);
                      game.pickEvidence(index);
                    }
                  : null,
              child: TweenAnimationBuilder<double>(
                key: ValueKey('evidence-deal-${option.title}'),
                tween: Tween(begin: 0, end: 1),
                duration: Duration(milliseconds: 240 + 80 * index),
                curve: Curves.easeOutCubic,
                builder: (_, v, child) => Opacity(
                  opacity: v.clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, (1 - v) * 70),
                    child: child,
                  ),
                ),
                child: _EvidenceCardFace(
                  option: option,
                  result: result,
                  hovered: hovered,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Claim / verdict banner
// ---------------------------------------------------------------------------

class _ClaimPanel extends StatelessWidget {
  const _ClaimPanel({
    required this.claim,
    required this.answer,
    required this.windowOpen,
  });

  final String claim;
  final AnswerResult? answer;
  final bool windowOpen;

  @override
  Widget build(BuildContext context) {
    final grade = answer?.grade;
    final gradeColor =
        grade == null ? UiTheme.inkSoft : UiTheme.gradeColor(grade);
    return Container(
      width: 1260,
      padding: const EdgeInsets.fromLTRB(26, 18, 26, 18),
      decoration: BoxDecoration(
        color: UiTheme.parchment.withValues(alpha: 0.97),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: UiTheme.woodDark, width: 4),
        boxShadow: const [
          BoxShadow(
              color: Colors.black54, blurRadius: 16, offset: Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: UiTheme.rust.withValues(alpha: 0.14),
              border: Border.all(color: UiTheme.rust, width: 3),
            ),
            child: const Icon(Icons.manage_search_rounded,
                color: UiTheme.rust, size: 44),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PROVE THIS CLAIM',
                  style: UiTheme.display(
                    size: 20,
                    color: UiTheme.rust,
                    letterSpacing: 3,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  claim,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: UiTheme.display(size: 31, height: 1.12),
                ),
                const SizedBox(height: 7),
                Text(
                  'Choose the ONE exhibit that backs it. The right pick deals '
                  'pressure - the wrong pick gains nothing.',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: UiTheme.text(
                    size: 19,
                    weight: FontWeight.w600,
                    color: UiTheme.inkSoft,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: gradeColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: gradeColor, width: 2.5),
                ),
                child: Text(
                  '${grade?.label.toUpperCase() ?? 'ANSWER'} ANSWER',
                  style: UiTheme.display(
                      size: 18,
                      color: gradeColor,
                      height: 1,
                      letterSpacing: 1.5),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.visibility_rounded,
                    size: 20,
                    color: windowOpen ? UiTheme.rust : UiTheme.inkSoft,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    windowOpen ? 'WINDOW OPEN' : 'WINDOW CLOSED',
                    style: UiTheme.text(
                      size: 17,
                      weight: FontWeight.w700,
                      color: windowOpen ? UiTheme.rust : UiTheme.inkSoft,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VerdictPanel extends StatelessWidget {
  const _VerdictPanel({required this.result});

  final EvidencePickResult result;

  @override
  Widget build(BuildContext context) {
    final color =
        result.correct ? const Color(0xFF2E7D32) : const Color(0xFFB3261E);
    return Container(
      width: 1260,
      padding: const EdgeInsets.fromLTRB(26, 16, 26, 16),
      decoration: BoxDecoration(
        color: UiTheme.parchment.withValues(alpha: 0.98),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color, width: 5),
        boxShadow: const [
          BoxShadow(
              color: Colors.black54, blurRadius: 16, offset: Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.14),
              border: Border.all(color: color, width: 3),
            ),
            child: Icon(
              result.correct
                  ? Icons.check_circle_rounded
                  : Icons.cancel_rounded,
              color: color,
              size: 46,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.headline,
                  style: UiTheme.display(
                    size: 32,
                    color: color,
                    letterSpacing: 2,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  result.correct
                      ? '"${result.chosenTitle}" proves the claim.'
                      : 'You picked "${result.chosenTitle}" - the claim needed '
                          '"${result.correctTitle}".',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: UiTheme.text(
                    size: 22,
                    weight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
                if (result.note.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    result.note,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: UiTheme.text(
                      size: 19,
                      weight: FontWeight.w600,
                      color: UiTheme.inkSoft,
                      style: FontStyle.italic,
                      height: 1.1,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 300,
            child: Text(
              result.detail,
              textAlign: TextAlign.right,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: UiTheme.display(size: 19, color: color, height: 1.15),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Card face
// ---------------------------------------------------------------------------

class _EvidenceCardFace extends StatelessWidget {
  const _EvidenceCardFace({
    required this.option,
    required this.result,
    required this.hovered,
  });

  final EvidenceOption option;
  final EvidencePickResult? result;
  final bool hovered;

  static const Color _correct = Color(0xFF2E7D32);
  static const Color _wrong = Color(0xFFB3261E);

  @override
  Widget build(BuildContext context) {
    final resolved = result != null;
    final isCorrect = option.correct;
    final chosen = resolved && result!.chosenTitle == option.title;
    final dimmed = resolved && !isCorrect && !chosen;

    final accent = !resolved
        ? UiTheme.rust
        : isCorrect
            ? _correct
            : chosen
                ? _wrong
                : UiTheme.inkSoft;
    final badge = !resolved
        ? 'EVIDENCE'
        : isCorrect
            ? 'THE MATCH'
            : chosen
                ? 'WRONG PICK'
                : 'SET ASIDE';

    return Opacity(
      opacity: dimmed ? 0.46 : 1,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFF5DC), Color(0xFFF0D7A6)],
          ),
          border: Border.all(
            color:
                resolved && (isCorrect || chosen) ? accent : UiTheme.woodDark,
            width: resolved && (isCorrect || chosen) ? 6 : 5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: hovered ? 0.62 : 0.4),
              blurRadius: hovered ? 24 : 12,
              offset: const Offset(0, 8),
            ),
            if (hovered || (resolved && isCorrect))
              BoxShadow(color: accent.withValues(alpha: 0.5), blurRadius: 26),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: accent.withValues(alpha: 0.8),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          badge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: UiTheme.display(
                            size: 15,
                            color: accent,
                            letterSpacing: 2.2,
                            height: 1,
                          ),
                        ),
                      ),
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accent.withValues(alpha: 0.14),
                          border: Border.all(color: accent, width: 2.5),
                        ),
                        child: Icon(
                          isCorrect && resolved
                              ? Icons.check_rounded
                              : chosen
                                  ? Icons.close_rounded
                                  : Icons.description_rounded,
                          size: 23,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          accent.withValues(alpha: 0.22),
                          Colors.transparent,
                        ],
                      ),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.55),
                        width: 3,
                      ),
                    ),
                    child: Icon(Icons.inventory_2_rounded,
                        size: 38, color: accent),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    option.title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: UiTheme.display(size: 25, height: 1.05),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Text(
                      option.description,
                      textAlign: TextAlign.center,
                      maxLines: 5,
                      overflow: TextOverflow.ellipsis,
                      style: UiTheme.text(
                        size: 16,
                        weight: FontWeight.w600,
                        color: UiTheme.inkSoft,
                        height: 1.18,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.7),
                        width: 2,
                      ),
                    ),
                    child: Text(
                      resolved
                          ? (isCorrect
                              ? 'PROVES THE CLAIM'
                              : chosen
                                  ? 'MISSED THE CLAIM'
                                  : 'NOT THE MATCH')
                          : 'TAP TO PRESENT',
                      textAlign: TextAlign.center,
                      style: UiTheme.display(
                        size: 16,
                        color: accent,
                        letterSpacing: 1.6,
                        height: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
