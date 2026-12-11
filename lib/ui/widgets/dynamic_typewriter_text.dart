import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../audio/interrogation_audio_controller.dart';
import '../../game/models/case_models.dart';
import '../../game/ui_theme.dart';

/// Typing cadence for one emotional state.
///
/// The four profiles mirror the design spec:
///   skeptical - 42 ms, steady, no shake
///   nervous   - 35 ms, 180 ms pause on punctuation, 0.8 px jitter on emphasis
///   panicked  - 22 ms, short breath pauses, 1.5 px jitter on text
///   sad       - 65 ms, 320 ms pause at the end of a sentence
enum TypewriterCadence {
  skeptical(
    characterMs: 42,
    punctuationMs: 90,
    sentenceMs: 120,
    jitterPx: 0,
  ),
  nervous(
    characterMs: 35,
    punctuationMs: 180,
    sentenceMs: 180,
    jitterPx: 0.8,
  ),
  panicked(
    characterMs: 22,
    punctuationMs: 60,
    sentenceMs: 90,
    jitterPx: 1.5,
  ),
  sad(
    characterMs: 65,
    punctuationMs: 140,
    sentenceMs: 320,
    jitterPx: 0,
  );

  const TypewriterCadence({
    required this.characterMs,
    required this.punctuationMs,
    required this.sentenceMs,
    required this.jitterPx,
  });

  final int characterMs;
  final int punctuationMs;
  final int sentenceMs;
  final double jitterPx;

  /// The detective always types calmly; the suspect follows his stance.
  static TypewriterCadence forSpeaker(
    SpeakerType speaker,
    SuspectStance stance,
  ) {
    if (speaker == SpeakerType.detective) return TypewriterCadence.skeptical;
    return switch (stance) {
      SuspectStance.calm ||
      SuspectStance.laughing =>
        TypewriterCadence.skeptical,
      SuspectStance.hesitant => TypewriterCadence.nervous,
      SuspectStance.panicked => TypewriterCadence.panicked,
      SuspectStance.confessed => TypewriterCadence.sad,
    };
  }
}

/// External handle so the dialogue box can skip to the end without touching
/// the answer buttons underneath.
class DynamicTypewriterController extends ChangeNotifier {
  int _skipCount = 0;
  bool _typing = false;
  bool _done = true;

  int get skipCount => _skipCount;
  bool get isTyping => _typing;
  bool get isDone => _done;

  /// Reveals the rest of the line immediately. Never selects an answer.
  void skipToEnd() {
    _skipCount++;
    notifyListeners();
  }

  /// Called by the text widget to publish its state to listeners.
  void reportState({required bool typing}) {
    if (_typing == typing && _done == !typing) return;
    _typing = typing;
    _done = !typing;
    notifyListeners();
  }
}

/// A Ticker-driven typewriter that reacts to the suspect's pressure.
class DynamicTypewriterText extends StatefulWidget {
  const DynamicTypewriterText({
    super.key,
    required this.text,
    required this.speaker,
    required this.stance,
    this.style,
    this.controller,
    this.onCharacterTyped,
    this.onTypingChanged,
    this.onFinished,
    this.textAlign = TextAlign.left,
    this.maxLines,
  });

  final String text;
  final SpeakerType speaker;
  final SuspectStance stance;
  final TextStyle? style;
  final DynamicTypewriterController? controller;

  /// Fired for every visible letter (spaces/punctuation are skipped), which is
  /// what the audio controller uses to schedule speech blips.
  final VoidCallback? onCharacterTyped;

  final ValueChanged<bool>? onTypingChanged;
  final VoidCallback? onFinished;
  final TextAlign textAlign;
  final int? maxLines;

  @override
  State<DynamicTypewriterText> createState() => _DynamicTypewriterTextState();
}

class _DynamicTypewriterTextState extends State<DynamicTypewriterText>
    with SingleTickerProviderStateMixin {
  final math.Random _rng = math.Random();

  Ticker? _ticker;
  List<_Glyph> _glyphs = const [];
  TypewriterCadence _cadence = TypewriterCadence.skeptical;

  int _revealed = 0;
  double _nextAtMs = 0;
  bool _typing = false;
  bool _finishedNotified = false;
  int _skipSeen = 0;

  static final RegExp _wordChar = RegExp(r'[A-Za-z0-9]');

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_onController);
    _start();
  }

  @override
  void didUpdateWidget(covariant DynamicTypewriterText old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller?.removeListener(_onController);
      widget.controller?.addListener(_onController);
    }
    if (old.text != widget.text ||
        old.speaker != widget.speaker ||
        old.stance != widget.stance) {
      _start();
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onController);
    _ticker?.dispose();
    super.dispose();
  }

  void _start() {
    _ticker?.dispose();
    _ticker = null;
    _cadence = TypewriterCadence.forSpeaker(widget.speaker, widget.stance);
    _glyphs = _parse(widget.text, _cadence);
    _revealed = 0;
    _nextAtMs = 0;
    _finishedNotified = false;
    _skipSeen = widget.controller?.skipCount ?? 0;
    _typing = _glyphs.isNotEmpty;

    if (!_typing) {
      _finishedNotified = true;
      _syncController();
      widget.onTypingChanged?.call(false);
      if (mounted) setState(() {});
      return;
    }

    _ticker = createTicker(_onTick)..start();
    widget.onTypingChanged?.call(true);
    _syncController();
    if (mounted) setState(() {});
  }

  List<_Glyph> _parse(String text, TypewriterCadence cadence) {
    final glyphs = <_Glyph>[];
    var emphasis = false;
    for (var i = 0; i < text.length; i++) {
      final char = text[i];
      if (char == '*') {
        emphasis = !emphasis;
        continue;
      }
      glyphs.add(
        _Glyph(
          char,
          emphasis: emphasis,
          pauseMs: _pauseAfter(text, i, cadence),
        ),
      );
    }
    return glyphs;
  }

  int _pauseAfter(String text, int index, TypewriterCadence cadence) {
    final char = text[index];
    if (char == '.' || char == '!' || char == '?') {
      // Keep the inner dots of an ellipsis quick; pause after the last one.
      if (char == '.' && index + 1 < text.length && text[index + 1] == '.') {
        return 0;
      }
      return cadence.sentenceMs;
    }
    if (char == ',' || char == ';' || char == ':') {
      return cadence.punctuationMs;
    }
    return 0;
  }

  void _onTick(Duration elapsed) {
    final controller = widget.controller;
    if (controller != null && controller.skipCount != _skipSeen) {
      _skipSeen = controller.skipCount;
      _revealAll();
      return;
    }

    final nowMs = elapsed.inMicroseconds / 1000.0;
    var changed = false;
    while (_revealed < _glyphs.length && nowMs >= _nextAtMs) {
      final glyph = _glyphs[_revealed];
      _revealed++;
      changed = true;
      if (_wordChar.hasMatch(glyph.char)) {
        widget.onCharacterTyped?.call();
      }
      _nextAtMs += _cadence.characterMs + glyph.pauseMs;
      if (_revealed >= _glyphs.length) break;
    }

    if (_revealed >= _glyphs.length) {
      _finishTyping();
      return;
    }

    if (changed || _cadence.jitterPx > 0) {
      setState(() {});
    }
  }

  void _onController() {
    final controller = widget.controller;
    if (controller == null) return;
    if (controller.skipCount == _skipSeen) return;
    _skipSeen = controller.skipCount;
    _revealAll();
  }

  void _revealAll() {
    if (!_typing) return;
    if (mounted) {
      setState(() => _revealed = _glyphs.length);
    } else {
      _revealed = _glyphs.length;
    }
    _finishTyping();
  }

  void _finishTyping() {
    _typing = false;
    _ticker?.stop();
    _syncController();
    widget.onTypingChanged?.call(false);
    if (!_finishedNotified) {
      _finishedNotified = true;
      widget.onFinished?.call();
    }
    if (mounted) setState(() {});
  }

  void _syncController() {
    final controller = widget.controller;
    if (controller == null) return;
    final typing = _typing;
    // Never notify listeners in the middle of a build.
    scheduleMicrotask(() {
      if (mounted) controller.reportState(typing: typing);
    });
  }

  Offset _jitterOffset() {
    if (!_typing || _cadence.jitterPx == 0) return Offset.zero;
    final current = _revealed > 0 && _revealed <= _glyphs.length
        ? _glyphs[_revealed - 1]
        : null;
    final active =
        _cadence == TypewriterCadence.panicked || (current?.emphasis ?? false);
    if (!active) return Offset.zero;
    final amp = _cadence.jitterPx;
    return Offset(
      (_rng.nextDouble() * 2 - 1) * amp,
      (_rng.nextDouble() * 2 - 1) * amp,
    );
  }

  List<InlineSpan> _spans(TextStyle base) {
    final spans = <InlineSpan>[];
    final buffer = StringBuffer();
    bool? emphasis;

    void flush() {
      if (buffer.isEmpty) return;
      final isEmphasis = emphasis ?? false;
      spans.add(
        TextSpan(
          text: buffer.toString(),
          style: isEmphasis
              ? base.copyWith(
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w900,
                  color: UiTheme.rust,
                )
              : base,
        ),
      );
      buffer.clear();
    }

    for (var i = 0; i < _revealed && i < _glyphs.length; i++) {
      final glyph = _glyphs[i];
      if (emphasis != null && glyph.emphasis != emphasis) flush();
      emphasis = glyph.emphasis;
      buffer.write(glyph.char);
    }
    flush();
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final base = widget.style ??
        UiTheme.text(
          size: 42,
          weight: FontWeight.w700,
          height: 1.28,
          color: const Color(0xFF2B1D14),
        );

    return Transform.translate(
      offset: _jitterOffset(),
      child: Text.rich(
        TextSpan(style: base, children: _spans(base)),
        textAlign: widget.textAlign,
        maxLines: widget.maxLines,
        overflow: TextOverflow.clip,
      ),
    );
  }
}

class _Glyph {
  const _Glyph(this.char, {required this.emphasis, required this.pauseMs});

  final String char;
  final bool emphasis;
  final int pauseMs;
}
