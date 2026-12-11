import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../detective_game.dart';
import '../ui_theme.dart';

/// Opening video, shown before the case briefing.
///
/// The asset is played full-screen; a Skip button and a progress bar keep the
/// player in control. If the platform cannot play the asset (or the file fails
/// to load) the overlay reports back immediately so the case briefing still
/// appears.
class CutsceneOverlay extends StatefulWidget {
  const CutsceneOverlay({super.key, required this.game});

  final DetectiveGame game;

  @override
  State<CutsceneOverlay> createState() => _CutsceneOverlayState();
}

class _CutsceneOverlayState extends State<CutsceneOverlay> {
  late final VideoPlayerController _controller;
  bool _ready = false;
  bool _muted = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _controller =
        VideoPlayerController.asset(widget.game.caseData.cutsceneAsset!);
    _start();
  }

  Future<void> _start() async {
    try {
      await _controller.initialize();
      if (!mounted) return;
      _controller.addListener(_onTick);
      setState(() => _ready = true);
      // Browsers block autoplay with sound until the user interacts, so web
      // starts muted with a "Tap for sound" chip. Native platforms start with
      // audio; if playback is rejected we fall back to muted.
      const startMuted = kIsWeb;
      try {
        await _controller.setVolume(startMuted ? 0 : 1);
        await _controller.play();
        if (startMuted && mounted) setState(() => _muted = true);
      } catch (_) {
        await _controller.setVolume(0);
        await _controller.play();
        if (mounted) setState(() => _muted = true);
      }
    } catch (_) {
      _finish();
    }
  }

  void _onTick() {
    final value = _controller.value;
    if (value.isCompleted) _finish();
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    // Never mutate the overlay stack from inside a build/listener tick.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.game.finishCutscene();
    });
  }

  void _toggleMute() {
    final next = !_muted;
    _controller.setVolume(next ? 0 : 1);
    setState(() => _muted = next);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTick);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = _controller.value;

    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Colors.black),
        if (_ready)
          Center(
            child: AspectRatio(
              aspectRatio: value.aspectRatio == 0 ? 16 / 9 : value.aspectRatio,
              child: VideoPlayer(_controller),
            ),
          ),
        // Vignette so the controls stay readable over bright frames.
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x66000000),
                  Color(0x00000000),
                  Color(0xAA000000)
                ],
                stops: [0, 0.35, 1],
              ),
            ),
          ),
        ),
        if (!_ready)
          const Center(
            child: CircularProgressIndicator(color: UiTheme.parchment),
          ),
        // Skip
        Positioned(
          top: 28,
          right: 40,
          child: _ChipButton(
            icon: Icons.skip_next_rounded,
            label: 'Skip',
            onTap: _finish,
          ),
        ),
        if (_muted)
          Positioned(
            top: 28,
            left: 40,
            child: _ChipButton(
              icon: Icons.volume_off_rounded,
              label: 'Tap for sound',
              onTap: _toggleMute,
            ),
          ),
        // Case title (no progress bar - the cutscene runs uninterrupted).
        if (_ready)
          Positioned(
            left: 60,
            right: 60,
            bottom: 38,
            child: Center(
              child: Text(
                widget.game.caseData.title.toUpperCase(),
                style: UiTheme.outlined(size: 26).copyWith(letterSpacing: 4),
              ),
            ),
          ),
      ],
    );
  }
}

class _ChipButton extends StatefulWidget {
  const _ChipButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  State<_ChipButton> createState() => _ChipButtonState();
}

class _ChipButtonState extends State<_ChipButton> {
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
        scale: _down ? 0.94 : 1,
        duration: const Duration(milliseconds: 90),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xCC1A0E08),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                color: UiTheme.parchment.withValues(alpha: 0.7), width: 2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, color: UiTheme.parchment, size: 26),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: UiTheme.text(
                    size: 22,
                    color: UiTheme.parchment,
                    weight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
