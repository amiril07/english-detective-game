import 'package:flutter/material.dart';

import '../detective_game.dart';
import '../models/case_models.dart';
import '../ui_theme.dart';
import 'stage.dart';

/// Pop-up opened by the "Case" button: briefing, alibi, evidence, tag rules
/// and a contextual hint for the current question.
class CaseFileModal extends StatelessWidget {
  const CaseFileModal({super.key, required this.game});

  final DetectiveGame game;

  @override
  Widget build(BuildContext context) {
    return Stage(
      children: [
        // Scrim - tap outside to close.
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: game.closeCase,
            child: const ColoredBox(color: Color(0xB3120A06)),
          ),
        ),
        Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.85, end: 1),
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutBack,
            builder: (_, v, child) => Opacity(
              opacity: ((v - 0.85) / 0.15).clamp(0.0, 1.0),
              child: Transform.scale(scale: v, child: child),
            ),
            // Swallow taps on the panel itself.
            child: GestureDetector(onTap: () {}, child: _Panel(game: game)),
          ),
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.game});
  final DetectiveGame game;

  @override
  Widget build(BuildContext context) {
    final c = game.caseData;
    return Container(
      width: 1400,
      height: 880,
      padding: const EdgeInsets.fromLTRB(44, 30, 44, 34),
      decoration: BoxDecoration(
        color: UiTheme.parchment,
        borderRadius: BorderRadius.circular(34),
        border: Border.all(color: UiTheme.wood, width: 14),
        boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 30)],
      ),
      child: Column(
        children: [
          // Header
          Row(
            children: [
              Image.asset(UiTheme.img('ui/btn_case_book.png'), height: 110),
              const SizedBox(width: 22),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.code,
                        style: UiTheme.display(
                            size: 26,
                            color: UiTheme.rust,
                            letterSpacing: 4,
                            height: 1)),
                    const SizedBox(height: 6),
                    Text(c.title,
                        style: UiTheme.display(size: 48, height: 1.05)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: game.closeCase,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  decoration: BoxDecoration(
                    color: UiTheme.wood,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: UiTheme.woodDark, width: 4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.close_rounded,
                          color: Colors.white, size: 36),
                      const SizedBox(width: 6),
                      Text('Close',
                          style: UiTheme.display(
                              size: 32, color: Colors.white, height: 1)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 36, thickness: 4, color: UiTheme.parchmentDeep),
          // Body
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 11,
                  child: _Scroll(
                    children: [
                      const _Heading('BRIEFING'),
                      Text(c.briefing,
                          style: UiTheme.text(
                              size: 30, weight: FontWeight.w600, height: 1.3)),
                      const SizedBox(height: 26),
                      const _Heading('SUSPECT\'S ALIBI'),
                      _Note(text: c.alibi, italic: true),
                      const SizedBox(height: 26),
                      const _Heading('TAG QUESTION RULES'),
                      for (final r in c.rules)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('•  ',
                                  style: UiTheme.text(
                                      size: 28, color: UiTheme.rust)),
                              Expanded(
                                  child: Text(r,
                                      style: UiTheme.text(
                                          size: 28,
                                          weight: FontWeight.w600,
                                          height: 1.25))),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 40),
                Expanded(
                  flex: 10,
                  child: ListenableBuilder(
                    listenable: Listenable.merge([game.turnIndex, game.phase]),
                    builder: (_, __) {
                      final turn = game.currentTurn;
                      return _Scroll(
                        children: [
                          if (turn.hasContext) ...[
                            const _Heading('ACTIVE TARGET'),
                            _ActiveTargetNote(turn: turn),
                            const SizedBox(height: 26),
                          ],
                          const _Heading('EVIDENCE'),
                          for (final e in c.evidence)
                            _EvidenceCard(
                              evidence: e,
                              unlocked: e.unlockTurn <= game.turnIndex.value,
                              active: e.title == turn.targetEvidence &&
                                  e.unlockTurn <= game.turnIndex.value,
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Scroll extends StatelessWidget {
  const _Scroll({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.only(right: 8),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text,
            style: UiTheme.display(
                size: 24, color: UiTheme.rust, letterSpacing: 3, height: 1)),
      );
}

class _Note extends StatelessWidget {
  const _Note({required this.text, this.italic = false});
  final String text;
  final bool italic;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: UiTheme.parchmentDeep.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(16),
          border:
              Border.all(color: UiTheme.wood.withValues(alpha: 0.6), width: 3),
        ),
        child: Text(
          text,
          style: UiTheme.text(size: 30, weight: FontWeight.w600, height: 1.3)
              .copyWith(
            fontStyle: italic ? FontStyle.italic : FontStyle.normal,
          ),
        ),
      );
}

class _ActiveTargetNote extends StatelessWidget {
  const _ActiveTargetNote({required this.turn});
  final InterrogationTurn turn;

  @override
  Widget build(BuildContext context) {
    final type = turn.targetType;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: UiTheme.rust.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: UiTheme.rust, width: 4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (type != null)
            Text(
              type.label.toUpperCase(),
              style: UiTheme.display(
                  size: 20, color: UiTheme.rust, letterSpacing: 2, height: 1),
            ),
          if (type != null) const SizedBox(height: 8),
          Text(
            turn.targetClaim ?? '',
            style:
                UiTheme.text(size: 28, weight: FontWeight.w700, height: 1.25),
          ),
          if (turn.contextNote != null) ...[
            const SizedBox(height: 8),
            Text(
              turn.contextNote!,
              style: UiTheme.text(
                size: 24,
                weight: FontWeight.w600,
                color: UiTheme.inkSoft,
                style: FontStyle.italic,
                height: 1.25,
              ),
            ),
          ],
          if (turn.targetEvidence != null) ...[
            const SizedBox(height: 10),
            Text(
              'BACKING EVIDENCE: ${turn.targetEvidence!.toUpperCase()}',
              style: UiTheme.display(
                size: 20,
                color: UiTheme.woodDark,
                letterSpacing: 1.5,
                height: 1.1,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EvidenceCard extends StatelessWidget {
  const _EvidenceCard({
    required this.evidence,
    required this.unlocked,
    this.active = false,
  });
  final Evidence evidence;
  final bool unlocked;

  /// True when this is the evidence backing the current turn's claim.
  final bool active;

  @override
  Widget build(BuildContext context) {
    final borderColor = active
        ? UiTheme.rust
        : UiTheme.woodDark.withValues(alpha: unlocked ? 0.8 : 0.3);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: !unlocked
            ? const Color(0x22000000)
            : active
                ? UiTheme.rust.withValues(alpha: 0.14)
                : Colors.white.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: active ? 5 : 3),
        boxShadow: active
            ? const [
                BoxShadow(
                    color: Color(0x66B5481C), blurRadius: 16, spreadRadius: 1),
              ]
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
              active
                  ? Icons.my_location_rounded
                  : (unlocked
                      ? Icons.search_rounded
                      : Icons.lock_outline_rounded),
              size: 44,
              color: unlocked ? UiTheme.rust : UiTheme.inkSoft),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(unlocked ? evidence.title : '???',
                          style: UiTheme.display(size: 32, height: 1.1)),
                    ),
                    if (active)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: UiTheme.rust,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'ACTIVE',
                          style: UiTheme.display(
                              size: 18,
                              color: Colors.white,
                              letterSpacing: 2,
                              height: 1),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  unlocked
                      ? evidence.description
                      : 'Keep questioning to uncover this clue.',
                  style: UiTheme.text(
                      size: 26,
                      weight: FontWeight.w600,
                      height: 1.25,
                      color: UiTheme.inkSoft),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
