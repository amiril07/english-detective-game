import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../ui/widgets/fullscreen_button.dart';
import '../detective_game.dart';
import '../ui_theme.dart';
import 'stage.dart';

/// Top-left HP + Evidence bars, top-center suspect pressure, top-right Case
/// button.
class HudOverlay extends StatelessWidget {
  const HudOverlay({super.key, required this.game});

  final DetectiveGame game;

  @override
  Widget build(BuildContext context) {
    return Stage(
      children: [
        Positioned(
          left: 44,
          top: 32,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ShakeOnTick(
                tick: game.hpShake,
                child: _HpBar(game: game),
              ),
              const SizedBox(height: 14),
              _EvidenceBar(game: game),
            ],
          ),
        ),
        Positioned(
          top: 34,
          left: 0,
          right: 0,
          child: Center(child: _PressureMeter(game: game)),
        ),
        const Positioned(
            right: 266, top: 26, child: FullscreenButton(size: 60)),
        Positioned(right: 182, top: 30, child: _MenuButton(game: game)),
        Positioned(right: 48, top: 26, child: _CaseButton(game: game)),
        // Critical Break flash, painted above every HUD element.
        Positioned.fill(
          child: IgnorePointer(child: _ImpactFlash(game: game)),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Impact juice: screen flash on a Critical Break and HP-bar shake on damage.
// ---------------------------------------------------------------------------

class _ImpactFlash extends StatefulWidget {
  const _ImpactFlash({required this.game});
  final DetectiveGame game;

  @override
  State<_ImpactFlash> createState() => _ImpactFlashState();
}

class _ImpactFlashState extends State<_ImpactFlash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );
  late int _seen;

  @override
  void initState() {
    super.initState();
    _seen = widget.game.impactFlash.value;
    widget.game.impactFlash.addListener(_onFlash);
  }

  void _onFlash() {
    if (widget.game.impactFlash.value == _seen) return;
    _seen = widget.game.impactFlash.value;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    widget.game.impactFlash.removeListener(_onFlash);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) => ColoredBox(
        color: const Color(0xFFF7E7C2).withValues(
          alpha: _controller.isAnimating ? (1 - _controller.value) * 0.55 : 0,
        ),
      ),
    );
  }
}

class _ShakeOnTick extends StatefulWidget {
  const _ShakeOnTick({required this.tick, required this.child});
  final ValueListenable<int> tick;
  final Widget child;

  @override
  State<_ShakeOnTick> createState() => _ShakeOnTickState();
}

class _ShakeOnTickState extends State<_ShakeOnTick>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late int _seen;

  @override
  void initState() {
    super.initState();
    _seen = widget.tick.value;
    widget.tick.addListener(_onTick);
  }

  void _onTick() {
    if (widget.tick.value == _seen) return;
    _seen = widget.tick.value;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    widget.tick.removeListener(_onTick);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, child) {
        final t = _controller.value;
        return Transform.translate(
          offset: Offset(math.sin(t * 38) * 12 * (1 - t), 0),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

// ---------------------------------------------------------------------------
// HP / Evidence bars - the artwork's parchment slot is filled with live
// indicators.
// ---------------------------------------------------------------------------

class _BarFrame extends StatelessWidget {
  const _BarFrame({
    required this.asset,
    required this.aspect,
    required this.child,
    this.width = defaultWidth,
  });

  final String asset;
  final double aspect; // width / height of the PNG
  final Widget child;

  /// Overall width of the frame. Evidence uses a larger frame than HP.
  final double width;

  static const double defaultWidth = 380;

  @override
  Widget build(BuildContext context) {
    final height = width / aspect;
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          Positioned.fill(child: Image.asset(asset, fit: BoxFit.fill)),
          // Parchment area of the artwork.
          Positioned(
            left: width * 0.335,
            top: height * 0.22,
            width: width * 0.60,
            height: height * 0.56,
            child: child,
          ),
        ],
      ),
    );
  }
}

class _HpBar extends StatelessWidget {
  const _HpBar({required this.game});
  final DetectiveGame game;

  @override
  Widget build(BuildContext context) {
    return _BarFrame(
      asset: UiTheme.img('ui/hud_hp_bar.png'),
      aspect: 1039 / 340,
      child: ValueListenableBuilder<int>(
        valueListenable: game.hp,
        builder: (_, hp, __) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: Color(0x33000000)),
                AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.centerLeft,
                  widthFactor: hp / DetectiveGame.maxHp,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFE8604A), Color(0xFFB3261E)],
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Text(
                    '$hp / ${DetectiveGame.maxHp}',
                    style: UiTheme.display(size: 30, height: 1),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Evidence picks that named the exhibit backing the active claim, one segment
/// per question in the case.
class _EvidenceBar extends StatelessWidget {
  const _EvidenceBar({required this.game});
  final DetectiveGame game;

  @override
  Widget build(BuildContext context) {
    final total = game.totalTurns;
    return _BarFrame(
      asset: UiTheme.img('ui/hud_ap_bar.png'),
      aspect: 2074 / 707,
      width: 500,
      child: ValueListenableBuilder<int>(
        valueListenable: game.correctPicks,
        builder: (_, correct, __) {
          return Row(
            children: [
              for (var i = 0; i < total; i++)
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: UiTheme.woodDark, width: 2.5),
                      gradient: i < correct
                          ? const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xFFB7E4A8), Color(0xFF2E7D32)],
                            )
                          : null,
                      color: i < correct ? null : const Color(0x22000000),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Suspect pressure meter (top-center)
// ---------------------------------------------------------------------------

class _PressureMeter extends StatelessWidget {
  const _PressureMeter({required this.game});
  final DetectiveGame game;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([game.pressure, game.mood]),
      builder: (_, __) {
        final value = (game.pressure.value / game.caseData.confessThreshold)
            .clamp(0.0, 1.0);
        return SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (game.caseData.boss) ...[
                        const Icon(Icons.local_fire_department_rounded,
                            color: Color(0xFFFFD75E), size: 26),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        game.caseData.boss
                            ? 'BOSS PRESSURE'
                            : 'SUSPECT PRESSURE',
                        style: UiTheme.outlined(size: 22)
                            .copyWith(letterSpacing: 2),
                      ),
                    ],
                  ),
                  Text(game.mood.value.label.toUpperCase(),
                      style: UiTheme.outlined(size: 22).copyWith(
                        color: const Color(0xFFFFD75E),
                        letterSpacing: 2,
                      )),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                height: 26,
                decoration: BoxDecoration(
                  color: const Color(0xCC1A0E08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: UiTheme.parchment, width: 3),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: AnimatedFractionallySizedBox(
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.centerLeft,
                    widthFactor: value,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFFFB03B), Color(0xFFD9381E)],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Menu button (leave the interrogation)
// ---------------------------------------------------------------------------

class _MenuButton extends StatefulWidget {
  const _MenuButton({required this.game});
  final DetectiveGame game;

  @override
  State<_MenuButton> createState() => _MenuButtonState();
}

class _MenuButtonState extends State<_MenuButton> {
  bool _down = false;

  Future<void> _confirmExit() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: 540,
          padding: const EdgeInsets.fromLTRB(34, 30, 34, 26),
          decoration: BoxDecoration(
            color: UiTheme.parchment,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: UiTheme.wood, width: 12),
            boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 30)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('RETURN TO MENU?',
                  style:
                      UiTheme.display(size: 40, height: 1, letterSpacing: 2)),
              const SizedBox(height: 14),
              Text('Your current interrogation progress will be lost.',
                  style: UiTheme.text(size: 28, weight: FontWeight.w600)),
              const SizedBox(height: 26),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _HudDialogButton(
                    label: 'Stay',
                    filled: false,
                    onTap: () => Navigator.of(dialogContext).pop(false),
                  ),
                  const SizedBox(width: 14),
                  _HudDialogButton(
                    label: 'Leave',
                    filled: true,
                    onTap: () => Navigator.of(dialogContext).pop(true),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (leave == true && mounted) widget.game.exitToMenu();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: _confirmExit,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedScale(
          scale: _down ? 0.92 : 1,
          duration: const Duration(milliseconds: 90),
          child: Container(
            width: 66,
            height: 66,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xCC1A0E08),
              border: Border.all(color: UiTheme.parchment, width: 3),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black45, blurRadius: 8, offset: Offset(0, 3)),
              ],
            ),
            child: const Icon(Icons.home_rounded,
                color: UiTheme.parchment, size: 34),
          ),
        ),
      ),
    );
  }
}

class _HudDialogButton extends StatelessWidget {
  const _HudDialogButton({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        decoration: BoxDecoration(
          color: filled ? UiTheme.wood : UiTheme.parchmentDeep,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: UiTheme.woodDark, width: 4),
        ),
        child: Text(
          label,
          style: UiTheme.display(
            size: 30,
            color: filled ? Colors.white : UiTheme.ink,
            height: 1,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Case book button
// ---------------------------------------------------------------------------

class _CaseButton extends StatefulWidget {
  const _CaseButton({required this.game});
  final DetectiveGame game;

  @override
  State<_CaseButton> createState() => _CaseButtonState();
}

class _CaseButtonState extends State<_CaseButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.game.openCase,
      child: AnimatedScale(
        scale: _down ? 0.92 : 1,
        duration: const Duration(milliseconds: 90),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(UiTheme.img('ui/btn_case_book.png'), width: 118),
            const SizedBox(height: 2),
            Text('Case', style: UiTheme.outlined(size: 34)),
          ],
        ),
      ),
    );
  }
}
