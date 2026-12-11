import 'dart:async';
import 'dart:math' as math;

import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';

import '../app/game_settings.dart';
import '../game/models/case_models.dart';

/// Who is talking. Drives pitch, volume and the typewriter cadence.
enum SpeakerType { detective, suspect }

/// Central audio brain for the interrogation.
///
/// Owns five layers:
///   * looping background music for the whole interrogation
///   * typewriter speech blips (short .wav per 2-3 letters, pitch-modulated)
///   * a per-expression vocal SFX at the start of a line (replaces TTS)
///   * an optional recorded voice-line (asset or URL) with automatic ducking
///   * one-shot impact / error / scoff SFX + adaptive tension BGM
///
/// Every call is best-effort: if a platform has no audio, or an asset is
/// missing, the controller logs once and the game keeps running silently.
class InterrogationAudioController {
  InterrogationAudioController({math.Random? random})
      : _rng = random ?? math.Random();

  /// Pressure share (0..1) at which the tension bed and heartbeat kick in.
  static const double tensionThreshold = 0.65;

  /// Base level of the looping background music, before dialogue ducking.
  static const double musicVolume = 0.32;

  static const List<String> _blipAssets = [
    'sfx/blip_a.wav',
    'sfx/blip_b.wav',
    'sfx/blip_c.wav',
  ];
  static const String _impactAsset = 'sfx/impact.wav';
  static const String _errorAsset = 'sfx/error.wav';
  static const String _scoffAsset = 'sfx/scoff.wav';

  /// Card table SFX (an mp3, so it is also played through a pool).
  static const String _cardAsset = 'sfx/Drawing Playing Cards Sound Effect.mp3';
  static const String _tensionAsset = 'bgm/tension_loop.wav';
  static const String _heartbeatAsset = 'bgm/heartbeat.wav';

  /// Looping main theme, relative to `assets/audio/`.
  static const String _musicAsset = 'backsound/background_music.mp4';

  /// Non-verbal vocal SFX used instead of a text-to-speech engine.
  static String expressionSfx(SpeakerType speaker, SuspectStance stance) {
    if (speaker == SpeakerType.detective) return 'sfx/voice_detective.wav';
    return switch (stance) {
      SuspectStance.calm => 'sfx/voice_calm.wav',
      SuspectStance.laughing => 'sfx/voice_laugh.wav',
      SuspectStance.hesitant => 'sfx/voice_nervous.wav',
      SuspectStance.panicked => 'sfx/voice_panicked.wav',
      SuspectStance.confessed => 'sfx/voice_sad.wav',
    };
  }

  final math.Random _rng;

  final Map<String, List<AudioPlayer>> _blipVoices = {};
  final Map<String, int> _blipCursor = {};

  AudioPool? _impactPool;
  AudioPool? _errorPool;
  AudioPool? _scoffPool;

  AudioPlayer? _voice;
  AudioPlayer? _expression;
  AudioPlayer? _music;
  AudioPlayer? _tension;
  AudioPlayer? _heartbeat;

  /// Dedicated, single-player card hover sample so repeated hovers never stack.
  AudioPlayer? _hoverPlayer;

  /// Soft hover level: present but well under the dialogue / impact SFX.
  static const double _hoverVolume = 0.3;

  /// Bumped whenever a hover is restarted or cancelled, so a slow `play()`
  /// that finishes late can never resurrect an old hover.
  int _hoverGeneration = 0;

  Timer? _expressionDuckTimer;
  Timer? _hoverFadeTimer;
  Timer? _hoverStopTimer;

  Future<void>? _initFuture;
  bool _initialized = false;
  bool _available = true;
  bool _musicWanted = false;

  SpeakerType _speaker = SpeakerType.suspect;
  SuspectStance _stance = SuspectStance.calm;
  bool _lineActive = false;
  bool _userDuck = false;
  bool _voiceDuck = false;
  bool _expressionDuck = false;
  int _blipCountdown = 0;
  double _pressure = 0;

  bool get isInitialized => _initialized;
  bool get isAvailable => _available;

  /// Loads every pool once. Safe to call repeatedly; failures are swallowed.
  Future<void> initialize() => _initFuture ??= _initialize();

  Future<void> _initialize() async {
    try {
      _impactPool = await FlameAudio.createPool(_impactAsset, maxPlayers: 2);
      _errorPool = await FlameAudio.createPool(_errorAsset, maxPlayers: 2);
      _scoffPool = await FlameAudio.createPool(_scoffAsset, maxPlayers: 2);
    } catch (error) {
      debugPrint('InterrogationAudioController: SFX pools unavailable. $error');
    }

    try {
      for (final asset in _blipAssets) {
        final voices = <AudioPlayer>[];
        for (var i = 0; i < 3; i++) {
          final player = AudioPlayer()..audioCache = FlameAudio.audioCache;
          await player.setPlayerMode(PlayerMode.lowLatency);
          await player.setReleaseMode(ReleaseMode.stop);
          await player.setSource(AssetSource(asset));
          await player.setVolume(0.45);
          voices.add(player);
        }
        _blipVoices[asset] = voices;
      }
    } catch (error) {
      _available = false;
      debugPrint('InterrogationAudioController: blips unavailable. $error');
    }

    _initialized = true;
    await _applyPressure();
  }

  // ---------------------------------------------------------------------------
  // Voice / dialogue lines
  // ---------------------------------------------------------------------------

  /// Entry point for a spoken line.
  ///
  /// The typewriter widget starts its own animation; this method only primes
  /// the audio layers, so the two stay in sync. A short expression-specific
  /// vocal SFX plays first, then the pitched speech blips take over. When
  /// [voiceAssetOrUrl] is set it replaces the expression SFX and ducks the
  /// blips underneath the recording.
  Future<void> playLineWithJuice({
    required String text,
    required SpeakerType speaker,
    required SuspectStance stance,
    String? voiceAssetOrUrl,
    bool duckBlips = false,
  }) async {
    _speaker = speaker;
    _stance = stance;
    _lineActive = true;
    _blipCountdown = 0;
    if (duckBlips) _userDuck = true;
    await initialize();

    if (voiceAssetOrUrl != null && voiceAssetOrUrl.isNotEmpty) {
      await _playVoice(voiceAssetOrUrl);
    } else {
      await _stopVoice();
      await _playExpression();
    }
    await _applyPressure();
  }

  /// Called by the typewriter for every visible letter. Blips fire every
  /// 2-3 letters, skipping spaces and punctuation.
  void onTypedCharacter() {
    if (!_lineActive) return;
    if (_blipCountdown > 0) {
      _blipCountdown--;
      return;
    }
    _blipCountdown = 1 + _rng.nextInt(2);
    unawaited(_fireBlip());
  }

  /// Ducks the blips (and tension bed) while a voice/expression SFX plays.
  void setDucked(bool ducked) {
    if (_userDuck == ducked) return;
    _userDuck = ducked;
    unawaited(_applyPressure());
  }

  Future<void> stopLine() async {
    _lineActive = false;
    _voiceDuck = false;
    _expressionDuck = false;
    _expressionDuckTimer?.cancel();
    await _stopVoice();
    await _stopExpression();
    await _applyPressure();
  }

  /// Plays the non-verbal vocal for this speaker/stance and ducks the blips
  /// underneath it for the length of the sample.
  Future<void> _playExpression() async {
    if (!GameSettings.instance.sfxEnabled.value) return;
    try {
      _expression ??= AudioPlayer()..audioCache = FlameAudio.audioCache;
      await _expression!.stop();
      _expressionDuck = true;
      _expressionDuckTimer?.cancel();
      _expressionDuckTimer = Timer(const Duration(milliseconds: 750), () {
        _expressionDuck = false;
        unawaited(_applyPressure());
      });
      await _expression!.play(
        AssetSource(expressionSfx(_speaker, _stance)),
        volume: 0.9,
        mode: PlayerMode.lowLatency,
      );
    } catch (error) {
      _expressionDuck = false;
      debugPrint('InterrogationAudioController: expression SFX failed. $error');
    }
  }

  Future<void> _stopExpression() async {
    try {
      await _expression?.stop();
    } catch (error) {
      debugPrint(
          'InterrogationAudioController: stop expression failed. $error');
    }
  }

  ({double base, double jitter}) _rateProfile() {
    if (_speaker == SpeakerType.detective) {
      return (base: 0.95, jitter: 0.0);
    }
    return switch (_stance) {
      SuspectStance.calm || SuspectStance.laughing => (base: 0.90, jitter: 0.0),
      SuspectStance.hesitant => (base: 1.02, jitter: 0.04),
      SuspectStance.panicked => (base: 1.15, jitter: 0.06),
      SuspectStance.confessed => (base: 0.80, jitter: 0.0),
    };
  }

  Future<void> _fireBlip() async {
    if (!GameSettings.instance.sfxEnabled.value) return;
    final asset = _blipAssets[_rng.nextInt(_blipAssets.length)];
    final voices = _blipVoices[asset];
    if (voices == null || voices.isEmpty) return;

    final profile = _rateProfile();
    final rate = (profile.base + (_rng.nextDouble() * 2 - 1) * profile.jitter)
        .clamp(0.5, 1.8);
    final volume =
        _ducked ? 0.14 : (_speaker == SpeakerType.detective ? 0.38 : 0.46);

    final index = (_blipCursor[asset] ?? 0) % voices.length;
    _blipCursor[asset] = index + 1;
    final player = voices[index];
    try {
      await player.setPlaybackRate(rate);
    } catch (error) {
      // A platform without rate control still gets an (unpitched) blip.
      debugPrint('InterrogationAudioController: rate failed. $error');
    }
    try {
      await player.play(
        AssetSource(asset),
        volume: volume,
        mode: PlayerMode.lowLatency,
      );
    } catch (error) {
      debugPrint('InterrogationAudioController: blip failed. $error');
    }
  }

  bool get _ducked => _userDuck || _voiceDuck || _expressionDuck;

  Future<void> _playVoice(String source) async {
    try {
      _voice ??= AudioPlayer()..audioCache = FlameAudio.audioCache;
      await _voice!.stop();
      _voiceDuck = true;
      _voice!.onPlayerComplete.first.then((_) {
        if (_voiceDuck) {
          _voiceDuck = false;
          unawaited(_applyPressure());
        }
      });
      if (source.startsWith('http://') || source.startsWith('https://')) {
        await _voice!.play(UrlSource(source), volume: 1);
      } else {
        await _voice!.play(AssetSource(_audioRelative(source)), volume: 1);
      }
    } catch (error) {
      _voiceDuck = false;
      debugPrint('InterrogationAudioController: voice line failed. $error');
    }
  }

  Future<void> _stopVoice() async {
    _voiceDuck = false;
    try {
      await _voice?.stop();
    } catch (error) {
      debugPrint('InterrogationAudioController: stop voice failed. $error');
    }
  }

  /// Accepts `assets/audio/x.wav`, `assets/x.wav` or Flame-relative `x.wav`.
  String _audioRelative(String source) {
    var path = source;
    if (path.startsWith('assets/audio/')) {
      path = path.substring('assets/audio/'.length);
    } else if (path.startsWith('assets/')) {
      path = path.substring('assets/'.length);
    }
    return path;
  }

  // ---------------------------------------------------------------------------
  // One-shot SFX
  // ---------------------------------------------------------------------------

  void playImpact() => unawaited(_playSfx(_impactPool, _impactAsset, 1.0));

  void playError() => unawaited(_playSfx(_errorPool, _errorAsset, 0.9));

  void playScoff() => unawaited(_playSfx(_scoffPool, _scoffAsset, 0.85));

  /// Soft flourish played when the pointer lands on an evidence card. Only a
  /// single player is used, so a new hover restarts the sample instead of
  /// stacking on top of the previous one.
  void playCardHover() => unawaited(_playCardHover());

  /// Cuts the current hover immediately. Called when the pointer leaves the
  /// cards or the spread is replaced.
  void stopCardHover() {
    _hoverGeneration++;
    _cancelHoverTimers();
    unawaited(_hoverPlayer?.stop());
  }

  Future<void> _playCardHover() async {
    if (!GameSettings.instance.sfxEnabled.value) return;
    final generation = ++_hoverGeneration;
    await initialize();
    // A newer hover (or a stop) happened while the pools were loading.
    if (generation != _hoverGeneration) return;
    try {
      final player =
          _hoverPlayer ??= AudioPlayer()..audioCache = FlameAudio.audioCache;
      _cancelHoverTimers();
      await player.stop();
      if (generation != _hoverGeneration) return;
      await player.play(
        AssetSource(_cardAsset),
        volume: _hoverVolume,
        mode: PlayerMode.lowLatency,
      );
      if (generation != _hoverGeneration) {
        await player.stop();
        return;
      }
      // Hold the sample, then fade it out so the one-second cap never clicks.
      _hoverStopTimer = Timer(const Duration(seconds: 1), () {
        unawaited(player.stop());
      });
      _hoverFadeTimer = Timer(const Duration(milliseconds: 700), () {
        _fadeOutHover(player);
      });
    } catch (error) {
      debugPrint('InterrogationAudioController: hover SFX failed. $error');
    }
  }

  /// Fades the hover sample over its last 300 ms instead of cutting it.
  void _fadeOutHover(AudioPlayer player) {
    _hoverFadeTimer?.cancel();
    const steps = 6;
    var tick = 0;
    _hoverFadeTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      tick++;
      final remaining = 1 - tick / steps;
      if (remaining <= 0) {
        timer.cancel();
        unawaited(player.stop());
      } else {
        unawaited(player.setVolume(_hoverVolume * remaining));
      }
    });
  }

  void _cancelHoverTimers() {
    _hoverFadeTimer?.cancel();
    _hoverStopTimer?.cancel();
  }

  /// Counter-Punish: the harsh buzz plus the suspect's little scoff.
  void playCounterPunish() {
    playError();
    unawaited(Future<void>.delayed(
      const Duration(milliseconds: 120),
      () => _playSfx(_scoffPool, _scoffAsset, 0.8),
    ));
  }

  Future<void> _playSfx(
    AudioPool? pool,
    String asset,
    double volume,
  ) async {
    if (!GameSettings.instance.sfxEnabled.value) return;
    await initialize();
    try {
      if (pool != null) {
        await pool.start(volume: volume);
      } else {
        await FlameAudio.play(asset, volume: volume);
      }
    } catch (error) {
      debugPrint('InterrogationAudioController: SFX failed. $error');
    }
  }

  // ---------------------------------------------------------------------------
  // Background music
  // ---------------------------------------------------------------------------

  /// Starts the looping main theme. Safe to call repeatedly: if it is already
  /// playing it only refreshes the volume, so a web autoplay retry (on the
  /// first user gesture) will start it without restarting a running track.
  Future<void> startMusic() async {
    if (!GameSettings.instance.musicEnabled.value) {
      await stopMusic();
      return;
    }
    _musicWanted = true;
    await initialize();
    try {
      _music ??= AudioPlayer()..audioCache = FlameAudio.audioCache;
      await _music!.setReleaseMode(ReleaseMode.loop);
      await _music!.setPlayerMode(PlayerMode.mediaPlayer);
      if (_music!.state == PlayerState.playing) {
        await _music!.setVolume(_musicTargetVolume());
      } else {
        await _music!.play(
          AssetSource(_musicAsset),
          volume: _musicTargetVolume(),
        );
      }
    } catch (error) {
      debugPrint('InterrogationAudioController: music failed. $error');
    }
  }

  /// Stops the background music and remembers that it should stay off.
  Future<void> stopMusic() async {
    _musicWanted = false;
    try {
      await _music?.stop();
    } catch (error) {
      debugPrint('InterrogationAudioController: stop music failed. $error');
    }
  }

  /// Gently dips the music under a dialogue line or voice-over.
  double _musicTargetVolume() => musicVolume * (_ducked ? 0.55 : 1.0);

  // ---------------------------------------------------------------------------
  // Adaptive BGM / tension
  // ---------------------------------------------------------------------------

  /// Mirrors the suspect's pressure (0..1). Past [tensionThreshold] a heartbeat
  /// and tension bed fade in, speeding up as pressure climbs.
  void setPressure(double ratio) {
    final next = ratio.clamp(0.0, 1.0);
    if ((next - _pressure).abs() < 0.001) return;
    _pressure = next;
    unawaited(_applyPressure());
  }

  Future<void> _applyPressure() async {
    if (!_initialized) return;
    final panicked = _pressure >= tensionThreshold;
    final intensity = panicked
        ? ((_pressure - tensionThreshold) / (1 - tensionThreshold))
            .clamp(0.0, 1.0)
        : 0.0;
    final duck = _ducked ? 0.45 : 1.0;

    if (panicked) await _ensureLoops();

    try {
      if (_music != null && _musicWanted) {
        await _music!.setVolume(_musicTargetVolume());
      }
      if (_tension != null) {
        final target = panicked ? (0.14 + 0.20 * intensity) * duck : 0.0;
        await _tension!.setVolume(target);
        await _tension!.setPlaybackRate(1.0 + 0.16 * intensity);
        if (panicked && _tension!.state != PlayerState.playing) {
          await _tension!.resume();
        } else if (!panicked && _tension!.state == PlayerState.playing) {
          await _tension!.pause();
        }
      }
      if (_heartbeat != null) {
        final target = panicked ? (0.22 + 0.32 * intensity) * duck : 0.0;
        await _heartbeat!.setVolume(target);
        await _heartbeat!.setPlaybackRate(1.0 + 0.25 * intensity);
        if (panicked && _heartbeat!.state != PlayerState.playing) {
          await _heartbeat!.resume();
        } else if (!panicked && _heartbeat!.state == PlayerState.playing) {
          await _heartbeat!.pause();
        }
      }
    } catch (error) {
      debugPrint('InterrogationAudioController: tension mix failed. $error');
    }
  }

  Future<void> _ensureLoops() async {
    if (_tension == null) {
      try {
        _tension = await _createLoop(_tensionAsset);
      } catch (error) {
        debugPrint('InterrogationAudioController: tension bed failed. $error');
      }
    }
    if (_heartbeat == null) {
      try {
        _heartbeat = await _createLoop(_heartbeatAsset);
      } catch (error) {
        debugPrint('InterrogationAudioController: heartbeat failed. $error');
      }
    }
  }

  Future<AudioPlayer> _createLoop(String asset) async {
    final player = AudioPlayer()..audioCache = FlameAudio.audioCache;
    await player.setReleaseMode(ReleaseMode.loop);
    await player.setPlayerMode(PlayerMode.mediaPlayer);
    // Start silent; [_applyPressure] fades the volume in.
    await player.play(AssetSource(asset), volume: 0);
    return player;
  }

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  Future<void> dispose() async {
    _lineActive = false;
    _expressionDuckTimer?.cancel();
    _hoverGeneration++;
    _cancelHoverTimers();
    try {
      await _voice?.dispose();
      await _expression?.dispose();
      await _music?.dispose();
      await _tension?.dispose();
      await _heartbeat?.dispose();
      await _hoverPlayer?.dispose();
      await _impactPool?.dispose();
      await _errorPool?.dispose();
      await _scoffPool?.dispose();
      for (final voices in _blipVoices.values) {
        for (final player in voices) {
          await player.dispose();
        }
      }
    } catch (error) {
      debugPrint('InterrogationAudioController: dispose failed. $error');
    } finally {
      _voice = null;
      _expression = null;
      _music = null;
      _tension = null;
      _heartbeat = null;
      _hoverPlayer = null;
      _impactPool = null;
      _errorPool = null;
      _scoffPool = null;
      _blipVoices.clear();
      _blipCursor.clear();
    }
  }
}
