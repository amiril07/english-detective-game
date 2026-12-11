import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/animation.dart' show Curves;
import 'dart:ui' show Color;

import '../models/case_models.dart';

/// The suspect standing behind the lower UI.
///
/// Structure (so independent animations never fight each other):
///   SuspectComponent (fixed position at the suspect's feet)
///     └─ _pivot  -> scale "pop" effects on stance change / taunt
///          └─ _body -> sprite; per-frame breathing, tremble and slump
class SuspectComponent extends PositionComponent {
  SuspectComponent({required Map<SuspectStance, Sprite> sprites})
      : _sprites = sprites,
        super(position: Vector2(960, 1105));

  /// Rendered height of the sprite in the 1920x1080 world.
  static const double spriteHeight = 1010;

  final Map<SuspectStance, Sprite> _sprites;
  final math.Random _rng = math.Random();

  late final PositionComponent _pivot;
  late final SpriteComponent _body;

  SuspectStance _stance = SuspectStance.calm;
  double _time = 0;
  double _kick = 0; // extra tremble amplitude after a hit, decays quickly
  double _slump = 0; // current vertical droop
  double _slumpTarget = 0;

  bool _pressureWindow = false;
  bool _talking = false;

  SuspectStance get stance => _stance;

  /// His guard is slipping: an optimal Intimidate here is a Critical Break.
  bool get isPressureWindowOpen => _pressureWindow;

  /// Mirrors the round state onto the sprite so the visual tell follows the
  /// same flags the combat logic reads.
  void setPressureWindow({required bool open}) {
    _pressureWindow = open;
  }

  /// Called while the dialogue typewriter is revealing characters, so the
  /// stage sprite bobs in sync with the portrait.
  void setTalking(bool talking) {
    _talking = talking;
  }

  @override
  Future<void> onLoad() async {
    _pivot = PositionComponent();
    _body = SpriteComponent(
      sprite: _sprites[_stance],
      anchor: Anchor.bottomCenter,
    );
    _applySpriteSize();
    _pivot.add(_body);
    await add(_pivot);
  }

  void _applySpriteSize() {
    final sprite = _sprites[_stance]!;
    final aspect = sprite.srcSize.x / sprite.srcSize.y;
    _body
      ..sprite = sprite
      ..size = Vector2(spriteHeight * aspect, spriteHeight);
  }

  /// Swap expression. Safe to call before the component has loaded.
  void setStance(SuspectStance next, {bool instant = false}) {
    final changed = next != _stance;
    _stance = next;
    _slumpTarget = next == SuspectStance.confessed ? 38 : 0;
    if (!isLoaded) return;
    _applySpriteSize();
    if (instant) {
      _slump = _slumpTarget;
      _pivot.scale = Vector2.all(1);
    } else if (changed) {
      _pop(1.07);
    }
  }

  /// Red flash + tremble when the detective lands a good question.
  void hit({bool heavy = false}) {
    if (!isLoaded) return;
    _kick = heavy ? 24 : 11;
    _body.add(
      ColorEffect(
        const Color(0xFFFF3B30),
        EffectController(duration: 0.09, reverseDuration: 0.18),
        opacityTo: heavy ? 0.72 : 0.45,
      ),
    );
    _pop(heavy ? 1.09 : 1.04);
  }

  /// The suspect puffs up when the detective fumbles.
  void taunt() {
    if (!isLoaded) return;
    _pop(1.045);
  }

  void _pop(double peak) {
    for (final e in _pivot.children.whereType<Effect>().toList()) {
      e.removeFromParent();
    }
    _pivot.scale = Vector2.all(1);
    _pivot.add(
      SequenceEffect([
        ScaleEffect.to(
          Vector2.all(peak),
          EffectController(duration: 0.07, curve: Curves.easeOut),
        ),
        ScaleEffect.to(
          Vector2.all(1),
          EffectController(duration: 0.24, curve: Curves.easeOutBack),
        ),
      ]),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!isLoaded) return;
    _time += dt;
    _kick = math.max(0, _kick - 42 * dt);
    _slump += (_slumpTarget - _slump) * math.min(1.0, dt * 6);

    final panicked = _stance == SuspectStance.panicked;
    final tremble = switch (_stance) {
      SuspectStance.calm => 0.0,
      SuspectStance.hesitant => 1.2,
      SuspectStance.panicked => 3.5,
      SuspectStance.confessed => 0.0,
      SuspectStance.laughing => 0.0,
    };
    // Pressure Window tell: a faint, fast shimmer on top of the normal
    // tremble - subtle enough to reward players who watch the suspect.
    final windowTremble = _pressureWindow ? 0.9 : 0.0;
    final amp = tremble + _kick + windowTremble;
    final dx = amp == 0 ? 0.0 : (_rng.nextDouble() * 2 - 1) * amp;
    final dy = amp == 0 ? 0.0 : (_rng.nextDouble() * 2 - 1) * amp * 0.5;

    // A cheeky little bounce while he laughs at the player's slip.
    final laughBob = _stance == SuspectStance.laughing
        ? math.sin(_time * 7).abs() * 12
        : 0.0;
    // Talking bounce: 2-4 px micro-bobbing while a line is being typed.
    final talkBob = _talking ? math.sin(_time * 16).abs() * 3.0 : 0.0;
    _body.position.setValues(dx, dy + _slump - laughBob - talkBob);
    // Breathing: faster and shallower when panicked.
    final speed = panicked ? 9.0 : 2.2;
    final depth = panicked ? 0.008 : 0.006;
    final shimmer =
        _pressureWindow ? math.sin(_time * 9) * 0.004 : 0.0;
    _body.scale.y = 1 + math.sin(_time * speed) * depth + shimmer;
  }
}
