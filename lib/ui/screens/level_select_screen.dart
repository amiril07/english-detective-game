import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/level_progress.dart';
import '../../game/overlays/stage.dart';
import '../../game/ui_theme.dart';
import '../widgets/fullscreen_button.dart';

/// Level select: the world-map parchment with the Level 1/2/3 plaques placed
/// on different continents, linked by a dashed "case trail".
///
/// All three levels launch their built-in cases; Level 3 is the boss case and
/// is flagged with a red "PLAY BOSS" plaque.
class LevelSelectScreen extends StatelessWidget {
  const LevelSelectScreen({
    super.key,
    required this.onBack,
    required this.onSelectLevel,
  });

  final VoidCallback onBack;

  /// Called with the chosen level number when a playable level is tapped.
  final ValueChanged<int> onSelectLevel;

  static const String _bg = 'assets/images/level ui/level background.png';

  // Design canvas used by [Stage]; fractions below are relative to this.
  static const double _stageWidth = 1920;
  static const double _stageHeight = 1080;

  static const List<_LevelInfo> _levels = [
    // North America
    _LevelInfo(
      number: 1,
      asset: 'assets/images/level ui/level 1.png',
      locked: false,
      boss: false,
      x: 0.18,
      y: 0.30,
    ),
    // Africa
    _LevelInfo(
      number: 2,
      asset: 'assets/images/level ui/Tombol Level 2 Bergaya Parchment.png',
      locked: false,
      boss: false,
      x: 0.51,
      y: 0.57,
    ),
    // Asia - the boss case
    _LevelInfo(
      number: 3,
      asset: 'assets/images/level ui/level 3.png',
      locked: false,
      boss: true,
      x: 0.75,
      y: 0.30,
    ),
  ];

  Future<void> _lockedDialog(BuildContext context, int level) {
    return showDialog<void>(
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
              Row(
                children: [
                  const Icon(Icons.lock_rounded, color: UiTheme.rust, size: 44),
                  const SizedBox(width: 12),
                  Text('LEVEL $level',
                      style: UiTheme.display(
                          size: 40, height: 1, letterSpacing: 2)),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'This case is still being written. Solve the earlier cases '
                'first, then come back for the next interrogation.',
                style: UiTheme.text(
                    size: 28, weight: FontWeight.w600, height: 1.35),
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(dialogContext).pop(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 34, vertical: 14),
                    decoration: BoxDecoration(
                      color: UiTheme.wood,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: UiTheme.woodDark, width: 4),
                    ),
                    child: Text('Got it',
                        style: UiTheme.display(
                            size: 30, color: Colors.white, height: 1)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _select(BuildContext context, _LevelInfo info) {
    if (info.locked) {
      _lockedDialog(context, info.number);
    } else {
      onSelectLevel(info.number);
    }
  }

  @override
  Widget build(BuildContext context) {
    final centers = [
      for (final level in _levels)
        Offset(level.x * _stageWidth, level.y * _stageHeight),
    ];

    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(_bg, fit: BoxFit.cover),
        // Rebuild whenever a new best result is saved so the stars and score
        // appear the moment the player returns from a cleared case.
        ValueListenableBuilder<Map<int, LevelRecord>>(
          valueListenable: LevelProgress.instance.records,
          builder: (context, records, _) {
            return Stage(
              children: [
                // Dashed trail behind the plaques.
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _RoutePainter(centers: centers),
                    ),
                  ),
                ),
                // Header
                Positioned(
                  top: 62,
                  left: 0,
                  right: 0,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'SELECT A LEVEL',
                        style: UiTheme.display(
                          size: 56,
                          color: UiTheme.ink,
                          letterSpacing: 6,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Follow the trail across the map',
                        style: UiTheme.text(
                          size: 26,
                          weight: FontWeight.w600,
                          color: UiTheme.inkSoft,
                          style: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(left: 44, top: 46, child: _BackChip(onTap: onBack)),
                const Positioned(
                  right: 44,
                  top: 46,
                  child: FullscreenButton(size: 64),
                ),
                // One plaque pinned to each continent.
                for (var i = 0; i < _levels.length; i++)
                  Positioned(
                    left: centers[i].dx,
                    top: centers[i].dy,
                    child: FractionalTranslation(
                      translation: const Offset(-0.5, -0.5),
                      child: _LevelTile(
                        info: _levels[i],
                        record: records[_levels[i].number],
                        onTap: () => _select(context, _levels[i]),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _LevelInfo {
  const _LevelInfo({
    required this.number,
    required this.asset,
    required this.locked,
    required this.boss,
    required this.x,
    required this.y,
  });

  final int number;
  final String asset;
  final bool locked;

  /// Boss case: harder tuning plus a red "PLAY BOSS" plaque.
  final bool boss;

  /// Center of the plaque as a fraction of the 1920x1080 stage.
  final double x;
  final double y;
}

class _LevelTile extends StatefulWidget {
  const _LevelTile({
    required this.info,
    required this.onTap,
    this.record,
  });

  final _LevelInfo info;

  /// Best saved result, or null if the level was never cleared.
  final LevelRecord? record;

  final VoidCallback onTap;
  static const double width = 360;

  @override
  State<_LevelTile> createState() => _LevelTileState();
}

class _LevelTileState extends State<_LevelTile> {
  bool _down = false;

  void _setDown(bool value) {
    if (_down == value) return;
    setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    final info = widget.info;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setDown(true),
      onTapCancel: () => _setDown(false),
      onTapUp: (_) => _setDown(false),
      onTap: widget.onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedScale(
          scale: _down ? 0.96 : 1,
          duration: const Duration(milliseconds: 90),
          child: SizedBox(
            width: _LevelTile.width,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Opacity(
                  opacity: info.locked ? 0.58 : 1,
                  child: Image.asset(
                    info.asset,
                    width: _LevelTile.width,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
                Positioned(
                  bottom: 2,
                  child: _Pill(
                    locked: info.locked,
                    boss: info.boss,
                    label: info.locked
                        ? 'COMING SOON'
                        : (info.boss ? 'PLAY BOSS' : 'PLAY'),
                  ),
                ),
                // Best stars + best score, shown once the case is cleared.
                if (widget.record?.cleared ?? false)
                  Positioned(
                    top: -22,
                    child: _StarSash(record: widget.record!),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.locked,
    required this.label,
    this.boss = false,
  });

  final bool locked;
  final String label;
  final bool boss;

  @override
  Widget build(BuildContext context) {
    final color = locked
        ? const Color(0xE6120A06)
        : (boss ? const Color(0xF08E1B12) : UiTheme.rust);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: boss ? const Color(0xFFFFD75E) : UiTheme.parchment,
          width: 2,
        ),
        boxShadow: boss
            ? const [
                BoxShadow(
                    color: Color(0x99D9381E), blurRadius: 14, spreadRadius: 1),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            locked
                ? Icons.lock_rounded
                : (boss
                    ? Icons.local_fire_department_rounded
                    : Icons.play_arrow_rounded),
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: UiTheme.display(
              size: 18,
              color: Colors.white,
              letterSpacing: 1.5,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

/// A small dark ribbon pinned above a cleared level plaque showing the best
/// star rating earned and the player's best mastery score.
class _StarSash extends StatelessWidget {
  const _StarSash({required this.record});

  final LevelRecord record;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xF01A0E08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: UiTheme.parchment, width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < LevelProgress.maxStars; i++)
            Icon(
              i < record.stars ? Icons.star_rounded : Icons.star_border_rounded,
              color: const Color(0xFFE8A20C),
              size: 24,
            ),
          const SizedBox(width: 8),
          Container(
              width: 1,
              height: 20,
              color: UiTheme.parchment.withValues(alpha: 0.35)),
          const SizedBox(width: 8),
          Text(
            'BEST ${record.bestScore}',
            style: UiTheme.display(
              size: 18,
              color: UiTheme.parchment,
              letterSpacing: 1,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Draws a faint dashed trail connecting the continent pins.
class _RoutePainter extends CustomPainter {
  _RoutePainter({required this.centers});

  final List<Offset> centers;

  @override
  void paint(Canvas canvas, Size size) {
    if (centers.length < 2) return;
    final paint = Paint()
      ..color = UiTheme.rust.withValues(alpha: 0.34)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < centers.length - 1; i++) {
      final a = centers[i];
      final b = centers[i + 1];
      // Bow the trail slightly so it feels hand-drawn on the map.
      final mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2 - 46);
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(mid.dx, mid.dy, b.dx, b.dy);

      for (final metric in path.computeMetrics()) {
        var distance = 0.0;
        while (distance < metric.length) {
          final end = math.min(distance + 13, metric.length);
          final startPoint = metric.getTangentForOffset(distance)?.position;
          final endPoint = metric.getTangentForOffset(end)?.position;
          if (startPoint != null && endPoint != null) {
            canvas.drawLine(startPoint, endPoint, paint);
          }
          distance += 26;
        }
      }
    }
  }

  @override
  bool shouldRepaint(_RoutePainter oldDelegate) =>
      !_samePoints(oldDelegate.centers, centers);

  bool _samePoints(List<Offset> a, List<Offset> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

class _BackChip extends StatefulWidget {
  const _BackChip({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_BackChip> createState() => _BackChipState();
}

class _BackChipState extends State<_BackChip> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedScale(
          scale: _down ? 0.94 : 1,
          duration: const Duration(milliseconds: 90),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xE6120A06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: UiTheme.parchment, width: 3),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.arrow_back_rounded,
                    color: UiTheme.parchment, size: 28),
                const SizedBox(width: 6),
                Text('Back',
                    style: UiTheme.display(
                        size: 26, color: UiTheme.parchment, height: 1)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
