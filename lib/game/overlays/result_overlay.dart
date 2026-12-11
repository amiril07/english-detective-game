import 'package:flutter/material.dart';

import '../detective_game.dart';
import '../models/case_models.dart';
import '../models/mastery.dart';
import '../ui_theme.dart';
import 'stage.dart';

/// Shown when the interrogation ends (confession, 0 HP, or out of questions).
class ResultOverlay extends StatelessWidget {
  const ResultOverlay({super.key, required this.game});

  final DetectiveGame game;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: game.endState,
      builder: (_, end, __) {
        if (end == null) return const SizedBox.shrink();
        final title = end.won ? 'CASE CLOSED!' : 'CASE COLD...';
        final body = switch (end.reason) {
          EndReason.confessed =>
            'He confessed! Your tag questions cracked the ${game.caseData.title}.',
          EndReason.outOfHp =>
            'The suspect wore you down. Review the tag rules in the Case File and try again.',
          EndReason.outOfQuestions =>
            'You ran out of questions and he walked free. Press harder with the right tag!',
        };
        return Stage(
          children: [
            const Positioned.fill(child: ColoredBox(color: Color(0xCC120A06))),
            Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.8, end: 1),
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutBack,
                builder: (_, v, child) => Opacity(
                  opacity: ((v - 0.8) / 0.2).clamp(0.0, 1.0),
                  child: Transform.scale(scale: v, child: child),
                ),
                child: Container(
                  width: 1000,
                  padding: const EdgeInsets.fromLTRB(48, 40, 48, 40),
                  decoration: BoxDecoration(
                    color: UiTheme.parchment,
                    borderRadius: BorderRadius.circular(34),
                    border: Border.all(color: UiTheme.wood, width: 14),
                    boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 30)],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title,
                          style: UiTheme.display(
                            size: 78,
                            color: end.won ? const Color(0xFF2E7D32) : const Color(0xFFB3261E),
                            height: 1,
                          )),
                      const SizedBox(height: 22),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < DetectiveGame.maxHp; i++)
                            Icon(
                              i < end.stars ? Icons.star_rounded : Icons.star_border_rounded,
                              size: 84,
                              color: const Color(0xFFE8A20C),
                            ),
                        ],
                      ),
                      if (game.mastery.value != null) ...[
                        const SizedBox(height: 18),
                        _MasteryPanel(result: game.mastery.value!),
                      ],
                      const SizedBox(height: 18),
                      Text(body,
                          textAlign: TextAlign.center,
                          style: UiTheme.text(size: 36, weight: FontWeight.w600, height: 1.3)),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _ResultButton(
                            label: end.won ? 'Play Again' : 'Try Again',
                            filled: true,
                            onTap: game.restart,
                          ),
                          const SizedBox(width: 18),
                          _ResultButton(
                            label: 'Menu',
                            filled: false,
                            onTap: game.exitToMenu,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ResultButton extends StatefulWidget {
  const _ResultButton({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  State<_ResultButton> createState() => _ResultButtonState();
}

class _ResultButtonState extends State<_ResultButton> {
  bool _down = false;

  void _setDown(bool value) {
    if (_down == value) return;
    setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setDown(true),
      onTapCancel: () => _setDown(false),
      onTapUp: (_) => _setDown(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.95 : 1,
        duration: const Duration(milliseconds: 90),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 46, vertical: 20),
          decoration: BoxDecoration(
            color: widget.filled ? UiTheme.wood : UiTheme.parchmentDeep,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: UiTheme.woodDark, width: 5),
          ),
          child: Text(
            widget.label,
            style: UiTheme.display(
              size: 44,
              color: widget.filled ? Colors.white : UiTheme.ink,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Mastery rank + achievement badges
// ---------------------------------------------------------------------------

class _MasteryPanel extends StatelessWidget {
  const _MasteryPanel({required this.result});
  final MasteryResult result;

  Color get _rankColor => switch (result.rank) {
        MasteryRank.s => const Color(0xFFE8A20C),
        MasteryRank.a => const Color(0xFF2E7D32),
        MasteryRank.b => const Color(0xFFB7791F),
        MasteryRank.c => const Color(0xFF6B4A33),
      };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 82,
              height: 82,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _rankColor,
                border: Border.all(color: UiTheme.woodDark, width: 4),
                boxShadow: const [
                  BoxShadow(color: Colors.black38, blurRadius: 8, offset: Offset(0, 3)),
                ],
              ),
              child: Text(
                result.rank.label,
                style: UiTheme.display(size: 50, color: Colors.white, height: 1),
              ),
            ),
            const SizedBox(width: 18),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MASTERY RANK',
                  style: UiTheme.display(
                    size: 24,
                    color: UiTheme.rust,
                    letterSpacing: 2,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${result.score} pts  •  '
                  '${(result.accuracy * 100).round()}% optimal',
                  style: UiTheme.text(size: 28, height: 1.1),
                ),
              ],
            ),
          ],
        ),
        if (result.badges.isNotEmpty) ...[
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              for (final badge in result.badges) _BadgeChip(badge: badge),
            ],
          ),
        ],
      ],
    );
  }
}

class _BadgeChip extends StatelessWidget {
  const _BadgeChip({required this.badge});
  final MasteryBadge badge;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: badge.description,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF3D9A4),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: UiTheme.wood, width: 2.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.military_tech_rounded,
                size: 26, color: UiTheme.rust),
            const SizedBox(width: 6),
            Text(
              badge.label,
              style: UiTheme.text(size: 22, height: 1),
            ),
          ],
        ),
      ),
    );
  }
}
