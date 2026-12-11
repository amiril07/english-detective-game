import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../audio/interrogation_audio_controller.dart';
import '../../game/models/case_models.dart';
import '../../game/ui_theme.dart';
import '../widgets/dynamic_typewriter_text.dart';

/// The crayon wooden dialogue frame at the bottom of the screen.
///
/// Layout matches the art: speaker portrait in the left slot, speaker label and
/// the animated line on the parchment. Tapping while the line is typing skips
/// to the end; tapping again advances the interrogation.
class DialogueBoxOverlay extends StatefulWidget {
  const DialogueBoxOverlay({
    super.key,
    required this.speaker,
    required this.speakerType,
    required this.text,
    required this.stance,
    required this.portraitAsset,
    required this.onAdvance,
    this.audio,
    this.onLineStart,
    this.onSkip,
    this.onTypingChanged,
    this.boxWidth = 1200,
    this.boxHeight = 348,
  });

  /// Display label: "SUSPECT" / "DETECTIVE".
  final String speaker;
  final SpeakerType speakerType;

  /// The line to type out. `*word*` marks an emphasised word.
  final String text;
  final SuspectStance stance;
  final String portraitAsset;

  /// Called on the second tap, once the line has fully typed.
  final VoidCallback onAdvance;

  final InterrogationAudioController? audio;

  /// Called once when the box appears, before typing starts.
  final VoidCallback? onLineStart;

  /// Called when the player skips the animation, so the voice can stop too.
  final VoidCallback? onSkip;

  /// Publishes typewriter activity so the stage sprite can bob in sync.
  final ValueChanged<bool>? onTypingChanged;

  final double boxWidth;
  final double boxHeight;

  @override
  State<DialogueBoxOverlay> createState() => _DialogueBoxOverlayState();
}

class _DialogueBoxOverlayState extends State<DialogueBoxOverlay>
    with SingleTickerProviderStateMixin {
  final DynamicTypewriterController _typewriter = DynamicTypewriterController();
  final ValueNotifier<int> _portraitTick = ValueNotifier(0);

  /// Subtle ±1.5 px shake of the whole frame while a panicked line types.
  late final AnimationController _boxShake = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  @override
  void initState() {
    super.initState();
    _typewriter.addListener(_syncBoxShake);
    // Start in "typing" state so a very early tap skips the line instead of
    // accidentally selecting/finishing it before the first frame.
    _typewriter.reportState(typing: widget.text.isNotEmpty);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onLineStart?.call();
    });
  }

  @override
  void didUpdateWidget(covariant DialogueBoxOverlay old) {
    super.didUpdateWidget(old);
    if (old.stance != widget.stance) _syncBoxShake();
  }

  void _syncBoxShake() {
    final shake =
        _typewriter.isTyping && widget.stance == SuspectStance.panicked;
    if (shake && !_boxShake.isAnimating) {
      _boxShake.repeat();
    } else if (!shake && _boxShake.isAnimating) {
      _boxShake.stop();
      _boxShake.value = 0;
    }
  }

  @override
  void dispose() {
    _typewriter.removeListener(_syncBoxShake);
    _boxShake.dispose();
    _typewriter.dispose();
    _portraitTick.dispose();
    super.dispose();
  }

  void _onTap() {
    if (!_typewriter.isDone) {
      // Skip the animation only - never falls through to an answer button.
      _typewriter.skipToEnd();
      widget.onSkip?.call();
      return;
    }
    widget.onAdvance();
  }

  void _onCharacterTyped() {
    widget.audio?.onTypedCharacter();
    _portraitTick.value++;
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.boxWidth;
    final h = widget.boxHeight;

    return AnimatedBuilder(
      animation: _boxShake,
      builder: (_, child) {
        final t = _boxShake.value * math.pi * 2;
        return Transform.translate(
          offset: Offset(
            math.sin(t * 7) * 1.5,
            math.sin(t * 9) * 1.2,
          ),
          child: child,
        );
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _onTap,
        child: Stack(
          children: [
            // Crayon frame with the portrait slot on the LEFT.
            Positioned.fill(
              child: Image.asset(
                UiTheme.img('ui/frame_dialogue.png'),
                fit: BoxFit.fill,
              ),
            ),
            // Portrait slot - bobs on every typed character.
            Positioned(
              left: w * 0.045,
              top: h * 0.278,
              width: w * 0.150,
              height: h * 0.450,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: _BouncingPortrait(
                  tick: _portraitTick,
                  child: Image.asset(
                    widget.portraitAsset,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                ),
              ),
            ),
            // Speaker label + typewriter line on the parchment.
            Positioned(
              left: w * 0.255,
              right: w * 0.065,
              top: h * 0.24,
              bottom: h * 0.24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.speaker,
                    style: UiTheme.display(
                      size: 26,
                      color: UiTheme.rust,
                      letterSpacing: 3,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.topLeft,
                      child: SizedBox(
                        width: w * (0.955 - 0.255),
                        child: DynamicTypewriterText(
                          text: widget.text,
                          speaker: widget.speakerType,
                          stance: widget.stance,
                          controller: _typewriter,
                          onCharacterTyped: _onCharacterTyped,
                          onTypingChanged: widget.onTypingChanged,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // "Tap to continue" arrow, only once the line has finished.
            Positioned(
              right: w * 0.085,
              bottom: h * 0.20,
              child: AnimatedBuilder(
                animation: _typewriter,
                builder: (_, __) => IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: _typewriter.isDone ? 1 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: const _BouncingArrow(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Portrait micro-bobbing: each typed character pushes the portrait up 3 px
/// and eases it back down, so it feels like the suspect is talking.
class _BouncingPortrait extends StatefulWidget {
  const _BouncingPortrait({required this.tick, required this.child});

  final ValueListenable<int> tick;
  final Widget child;

  @override
  State<_BouncingPortrait> createState() => _BouncingPortraitState();
}

class _BouncingPortraitState extends State<_BouncingPortrait>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 130),
  );
  late int _seen;

  @override
  void initState() {
    super.initState();
    _seen = widget.tick.value;
    widget.tick.addListener(_onTick);
  }

  @override
  void didUpdateWidget(covariant _BouncingPortrait old) {
    super.didUpdateWidget(old);
    if (old.tick != widget.tick) {
      old.tick.removeListener(_onTick);
      _seen = widget.tick.value;
      widget.tick.addListener(_onTick);
    }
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
      builder: (_, child) => Transform.translate(
        offset: Offset(0, -3.0 * math.sin(math.pi * _controller.value)),
        child: child,
      ),
      child: widget.child,
    );
  }
}

class _BouncingArrow extends StatefulWidget {
  const _BouncingArrow();

  @override
  State<_BouncingArrow> createState() => _BouncingArrowState();
}

class _BouncingArrowState extends State<_BouncingArrow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Transform.translate(
        offset: Offset(0, 6 * _c.value),
        child: const Icon(
          Icons.arrow_drop_down_rounded,
          size: 56,
          color: UiTheme.rust,
        ),
      ),
    );
  }
}
