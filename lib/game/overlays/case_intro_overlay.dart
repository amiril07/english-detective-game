import 'package:flutter/material.dart';

import '../detective_game.dart';
import '../ui_theme.dart';
import 'stage.dart';

/// Level briefing shown before the first question. Only the case briefing and
/// the suspect's alibi - no tag rules, evidence or hints. Boss cases get a
/// one-time trap warning between the briefing and the first question.
class CaseIntroOverlay extends StatefulWidget {
  const CaseIntroOverlay({super.key, required this.game});

  final DetectiveGame game;

  @override
  State<CaseIntroOverlay> createState() => _CaseIntroOverlayState();
}

class _CaseIntroOverlayState extends State<CaseIntroOverlay> {
  /// Boss cases show this after the briefing so the player knows some answer
  /// tags are deliberate bait.
  bool _showTrapWarning = false;

  void _start() {
    if (widget.game.caseData.boss) {
      setState(() => _showTrapWarning = true);
      return;
    }
    widget.game.startInterrogation();
  }

  @override
  Widget build(BuildContext context) {
    return Stage(
      children: [
        const Positioned.fill(child: ColoredBox(color: Color(0xE0120A06))),
        Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.86, end: 1),
            duration: const Duration(milliseconds: 360),
            curve: Curves.easeOutBack,
            builder: (_, v, child) => Opacity(
              opacity: ((v - 0.86) / 0.14).clamp(0.0, 1.0),
              child: Transform.scale(scale: v, child: child),
            ),
            child: _showTrapWarning
                ? _TrapWarningPanel(
                    game: widget.game,
                    onBack: () => setState(() => _showTrapWarning = false),
                  )
                : _Panel(game: widget.game, onStart: _start),
          ),
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.game, required this.onStart});
  final DetectiveGame game;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final c = game.caseData;
    return ConstrainedBox(
      // Keep the briefing inside the 1080-high stage even for the long boss
      // briefing; the middle block scrolls only if the text still overflows.
      constraints: const BoxConstraints(maxHeight: 1020),
      child: Container(
        width: 1360,
        padding: const EdgeInsets.fromLTRB(48, 34, 48, 34),
        decoration: BoxDecoration(
          color: UiTheme.parchment,
          borderRadius: BorderRadius.circular(34),
          border: Border.all(color: UiTheme.wood, width: 14),
          boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 30)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Image.asset(UiTheme.img('ui/btn_case_book.png'), height: 120),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            c.code,
                            style: UiTheme.display(
                              size: 28,
                              color: UiTheme.rust,
                              letterSpacing: 5,
                              height: 1,
                            ),
                          ),
                          if (c.boss) ...[
                            const SizedBox(width: 16),
                            const _BossChip(),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(c.title,
                          style: UiTheme.display(size: 54, height: 1.05)),
                      if (c.boss) ...[
                        const SizedBox(height: 10),
                        Text(
                          'BOSS - he shakes off ${c.pressureDecayPerTurn} '
                          'pressure at the start of every turn.',
                          style: UiTheme.text(
                            size: 24,
                            weight: FontWeight.w700,
                            color: UiTheme.rust,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Heading('BRIEFING'),
                    _Note(text: c.briefing),
                    const SizedBox(height: 18),
                    const _Heading('SUSPECT\'S ALIBI'),
                    _Note(text: c.alibi, italic: true),
                    const SizedBox(height: 18),
                    const _Heading('EVIDENCE'),
                    const _Note(
                      text: 'After every answer you are shown three pieces of '
                          'evidence. Pick the ONE exhibit that proves the '
                          'claim you just pressed. The right pick deals '
                          'pressure; the wrong pick gains nothing. Land a '
                          'perfect match while the Pressure Window is open '
                          'and the blow hits hardest.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                _MenuButton(onTap: game.exitToMenu),
                const Spacer(),
                _StartButton(onTap: onStart),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One-time boss warning between the briefing and the first question. It
/// explains the trap tags and the claim/evidence reading rule before the
/// player can answer anything.
class _TrapWarningPanel extends StatelessWidget {
  const _TrapWarningPanel({required this.game, required this.onBack});
  final DetectiveGame game;
  final VoidCallback onBack;

  static const Color _warn = Color(0xFFB3261E);

  @override
  Widget build(BuildContext context) {
    final c = game.caseData;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 1020),
      child: Container(
        width: 1360,
        padding: const EdgeInsets.fromLTRB(48, 34, 48, 34),
        decoration: BoxDecoration(
          color: UiTheme.parchment,
          borderRadius: BorderRadius.circular(34),
          border: Border.all(color: UiTheme.wood, width: 14),
          boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 30)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: _warn,
                    shape: BoxShape.circle,
                    border: Border.all(color: UiTheme.parchmentDeep, width: 4),
                  ),
                  child: const Icon(Icons.warning_amber_rounded,
                      color: Colors.white, size: 64),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            c.code,
                            style: UiTheme.display(
                              size: 28,
                              color: UiTheme.rust,
                              letterSpacing: 5,
                              height: 1,
                            ),
                          ),
                          const SizedBox(width: 16),
                          const _BossChip(),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('TRAP WARNING',
                          style: UiTheme.display(
                              size: 54, color: _warn, height: 1.05)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _WarningCard(
                      icon: Icons.psychology_alt_rounded,
                      title: 'THE SUSPECT BAITS YOUR TAGS',
                      body:
                          'Some answer tags are traps. They look correct, but '
                          'they break the auxiliary, polarity, pronoun, or tense '
                          'of the sentence. Pick one and you lose pressure, and '
                          'the next question gets harder.',
                    ),
                    SizedBox(height: 16),
                    _WarningCard(
                      icon: Icons.visibility_rounded,
                      title: 'READ THE CLAIM, NOT JUST THE LAST WORD',
                      body: 'A tag can be grammatically perfect and still be '
                          'wrong in this case. If it attacks a side issue instead '
                          'of the claim and evidence in the Case File, it only '
                          'earns partial pressure.',
                    ),
                    SizedBox(height: 16),
                    _WarningCard(
                      icon: Icons.checklist_rounded,
                      title: 'CHECK BEFORE YOU CHOOSE',
                      body:
                          'Match the auxiliary or modal, flip the polarity, keep '
                          'the right pronoun, and keep the tense. A trap costs '
                          'pressure; a real polarity or auxiliary error costs HP.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                _MenuButton(onTap: game.exitToMenu),
                const SizedBox(width: 18),
                _BackButton(onTap: onBack),
                const Spacer(),
                _StartButton(
                  onTap: game.startInterrogation,
                  label: 'Understood',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WarningCard extends StatelessWidget {
  const _WarningCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _TrapWarningPanel._warn.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: _TrapWarningPanel._warn.withValues(alpha: 0.75), width: 3),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: _TrapWarningPanel._warn, size: 42),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: UiTheme.display(
                      size: 26,
                      color: _TrapWarningPanel._warn,
                      letterSpacing: 2,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    body,
                    style: UiTheme.text(
                        size: 28, weight: FontWeight.w600, height: 1.3),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

/// Red "BOSS CASE" tag shown next to the case code on boss briefings.
class _BossChip extends StatelessWidget {
  const _BossChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF8E1B12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFFD75E), width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.local_fire_department_rounded,
              color: Color(0xFFFFD75E), size: 26),
          const SizedBox(width: 4),
          Text(
            'BOSS CASE',
            style: UiTheme.display(
              size: 20,
              color: Colors.white,
              letterSpacing: 2,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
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
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: UiTheme.parchmentDeep.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(16),
          border:
              Border.all(color: UiTheme.wood.withValues(alpha: 0.6), width: 3),
        ),
        child: Text(
          text,
          style: UiTheme.text(size: 32, weight: FontWeight.w600, height: 1.3)
              .copyWith(
                  fontStyle: italic ? FontStyle.italic : FontStyle.normal),
        ),
      );
}

class _MenuButton extends StatefulWidget {
  const _MenuButton({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_MenuButton> createState() => _MenuButtonState();
}

class _MenuButtonState extends State<_MenuButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.95 : 1,
        duration: const Duration(milliseconds: 90),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 18),
          decoration: BoxDecoration(
            color: UiTheme.parchmentDeep,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: UiTheme.woodDark, width: 4),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.home_rounded, color: UiTheme.ink, size: 34),
              const SizedBox(width: 10),
              Text('Menu',
                  style:
                      UiTheme.display(size: 34, color: UiTheme.ink, height: 1)),
            ],
          ),
        ),
      ),
    );
  }
}

class _BackButton extends StatefulWidget {
  const _BackButton({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_BackButton> createState() => _BackButtonState();
}

class _BackButtonState extends State<_BackButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.95 : 1,
        duration: const Duration(milliseconds: 90),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
          decoration: BoxDecoration(
            color: UiTheme.parchmentDeep,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: UiTheme.woodDark, width: 4),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.arrow_back_rounded,
                  color: UiTheme.ink, size: 34),
              const SizedBox(width: 10),
              Text('Back',
                  style:
                      UiTheme.display(size: 34, color: UiTheme.ink, height: 1)),
            ],
          ),
        ),
      ),
    );
  }
}

class _StartButton extends StatefulWidget {
  const _StartButton({
    required this.onTap,
    this.label = 'Start Interrogation',
  });
  final VoidCallback onTap;
  final String label;

  @override
  State<_StartButton> createState() => _StartButtonState();
}

class _StartButtonState extends State<_StartButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.95 : 1,
        duration: const Duration(milliseconds: 90),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 52, vertical: 22),
          decoration: BoxDecoration(
            color: UiTheme.wood,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: UiTheme.woodDark, width: 5),
            boxShadow: const [
              BoxShadow(
                  color: Colors.black45, blurRadius: 10, offset: Offset(0, 4)),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.label,
                  style: UiTheme.display(
                      size: 40, color: Colors.white, height: 1)),
              const SizedBox(width: 12),
              const Icon(Icons.play_arrow_rounded,
                  color: Colors.white, size: 46),
            ],
          ),
        ),
      ),
    );
  }
}
