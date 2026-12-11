// Generates the small placeholder WAV set used by the interrogation audio
// controller. Replace the files in assets/audio/ with your own recordings at
// any time - the game loads them by path.
//
//   dart run tool/generate_audio.dart
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

const int _rate = 22050;
final math.Random _rng = math.Random(7);

void main() {
  Directory('assets/audio/sfx').createSync(recursive: true);
  Directory('assets/audio/bgm').createSync(recursive: true);

  // Three blip colours so the pool can vary pitch per speaker/emotion.
  _write('assets/audio/sfx/blip_a.wav', _blip(480, 0.045));
  _write('assets/audio/sfx/blip_b.wav', _blip(560, 0.042));
  _write('assets/audio/sfx/blip_c.wav', _blip(640, 0.040));

  _write('assets/audio/sfx/impact.wav', _impact());
  _write('assets/audio/sfx/error.wav', _error());
  _write('assets/audio/sfx/scoff.wav', _scoff());

  // Expression "voices": short non-verbal SFX that stand in for the removed
  // text-to-speech layer. One per stance so the suspect sounds different as
  // his composure breaks.
  _write('assets/audio/sfx/voice_calm.wav', _hum(96, 92, 0.30));
  _write('assets/audio/sfx/voice_detective.wav', _hum(84, 80, 0.24));
  _write(
    'assets/audio/sfx/voice_nervous.wav',
    _hum(148, 176, 0.34, breath: 0.06, wobble: 9),
  );
  _write('assets/audio/sfx/voice_panicked.wav', _gasp());
  _write('assets/audio/sfx/voice_sad.wav', _sigh());
  _write('assets/audio/sfx/voice_laugh.wav', _laugh());

  _write('assets/audio/bgm/heartbeat.wav', _heartbeat());
  _write('assets/audio/bgm/tension_loop.wav', _tensionLoop());

  stdout.writeln('Audio placeholders generated in assets/audio/.');
}

List<double> _blip(double hz, double seconds) {
  final n = (_rate * seconds).round();
  final out = List<double>.filled(n, 0);
  for (var i = 0; i < n; i++) {
    final t = i / _rate;
    final env = math.pow(1 - i / n, 2.2).toDouble();
    out[i] = math.sin(2 * math.pi * hz * t) * env * 0.5;
  }
  return out;
}

List<double> _impact() {
  const seconds = 0.42;
  final n = (_rate * seconds).round();
  final out = List<double>.filled(n, 0);
  for (var i = 0; i < n; i++) {
    final t = i / _rate;
    final env = math.pow(1 - i / n, 2.8).toDouble();
    final thump = math.sin(2 * math.pi * 62 * t) * 0.85;
    final grit = (_rng.nextDouble() * 2 - 1) * 0.25;
    out[i] = ((thump + grit) * env * 0.9).clamp(-1.0, 1.0);
  }
  return out;
}

List<double> _error() {
  const seconds = 0.26;
  final n = (_rate * seconds).round();
  final out = List<double>.filled(n, 0);
  for (var i = 0; i < n; i++) {
    final t = i / _rate;
    final hz = 320 - 150 * (i / n);
    final env = math.pow(1 - i / n, 1.6).toDouble();
    final tone = math.sin(2 * math.pi * hz * t);
    final buzz = (tone >= 0 ? 1.0 : -1.0) * 0.25;
    out[i] = (tone * 0.55 + buzz) * env * 0.8;
  }
  return out;
}

List<double> _scoff() {
  const seconds = 0.30;
  final n = (_rate * seconds).round();
  final out = List<double>.filled(n, 0);
  double last = 0;
  for (var i = 0; i < n; i++) {
    final t = i / _rate;
    final env = math.sin(math.pi * i / n).toDouble() * 0.7;
    // Breathy, slightly voiced noise with a slow downward flutter.
    final noise = (_rng.nextDouble() * 2 - 1);
    last = last * 0.82 + noise * 0.18;
    final voice = math.sin(2 * math.pi * (210 - 90 * t) * t) * 0.25;
    out[i] = ((last + voice) * env).clamp(-1.0, 1.0);
  }
  return out;
}

/// A short voiced "hm" with a soft pitch bend - the calm / detective vocal.
List<double> _hum(
  double startHz,
  double endHz,
  double seconds, {
  double breath = 0.03,
  double wobble = 0,
}) {
  final n = (_rate * seconds).round();
  final out = List<double>.filled(n, 0);
  double noise = 0;
  for (var i = 0; i < n; i++) {
    final t = i / _rate;
    final p = i / n;
    final hz = startHz + (endHz - startHz) * p;
    final env = math.sin(math.pi * p).toDouble();
    final vibrato =
        wobble == 0 ? 0.0 : math.sin(2 * math.pi * wobble * t) * 0.05;
    final tone = math.sin(2 * math.pi * hz * t * (1 + vibrato)) * 0.55 +
        math.sin(4 * math.pi * hz * t) * 0.12;
    final raw = _rng.nextDouble() * 2 - 1;
    noise = noise * 0.9 + raw * 0.1;
    out[i] = ((tone + noise * breath * 3) * env).clamp(-1.0, 1.0);
  }
  return out;
}

/// Sharp inhale for the panicked phase.
List<double> _gasp() {
  const seconds = 0.34;
  final n = (_rate * seconds).round();
  final out = List<double>.filled(n, 0);
  double noise = 0;
  for (var i = 0; i < n; i++) {
    final t = i / _rate;
    final p = i / n;
    final env = math.sin(math.pi * p).toDouble();
    final hz = 220 + 180 * p;
    final raw = _rng.nextDouble() * 2 - 1;
    noise = noise * 0.6 + raw * 0.4;
    final tone = math.sin(2 * math.pi * hz * t) * 0.28;
    out[i] = ((tone + noise * 0.32) * env).clamp(-1.0, 1.0);
  }
  return out;
}

/// Falling, breathy exhale for the confession.
List<double> _sigh() {
  const seconds = 0.55;
  final n = (_rate * seconds).round();
  final out = List<double>.filled(n, 0);
  double noise = 0;
  for (var i = 0; i < n; i++) {
    final t = i / _rate;
    final p = i / n;
    final env = math.pow(1 - p, 1.4).toDouble() * math.min(1.0, p * 10);
    final hz = 170 - 80 * p;
    final raw = _rng.nextDouble() * 2 - 1;
    noise = noise * 0.85 + raw * 0.15;
    final tone = math.sin(2 * math.pi * hz * t) * 0.42;
    out[i] = ((tone + noise * 0.20) * env).clamp(-1.0, 1.0);
  }
  return out;
}

/// Three quick "ha" pulses for the laughing branch.
List<double> _laugh() {
  const seconds = 0.52;
  final n = (_rate * seconds).round();
  final out = List<double>.filled(n, 0);
  const starts = [0.02, 0.17, 0.32];
  const lengths = [0.12, 0.12, 0.16];
  for (var pulse = 0; pulse < starts.length; pulse++) {
    final start = (starts[pulse] * _rate).round();
    final length = (lengths[pulse] * _rate).round();
    for (var i = 0; i < length && start + i < n; i++) {
      final t = i / _rate;
      final p = i / length;
      final env = math.sin(math.pi * p).toDouble();
      final hz = 190 + 35 * p;
      final tone = math.sin(2 * math.pi * hz * t) * 0.5 +
          math.sin(4 * math.pi * hz * t) * 0.15;
      final breath = (_rng.nextDouble() * 2 - 1) * 0.08;
      out[start + i] += (tone + breath) * env;
    }
  }
  for (var i = 0; i < n; i++) {
    out[i] = out[i].clamp(-1.0, 1.0);
  }
  return out;
}

List<double> _heartbeat() {
  const seconds = 1.5;
  final n = (_rate * seconds).round();
  final out = List<double>.filled(n, 0);
  void thump(double start, double gain) {
    final s = (start * _rate).round();
    const len = 0.16;
    final m = (_rate * len).round();
    for (var i = 0; i < m && s + i < n; i++) {
      final t = i / _rate;
      final env = math.pow(1 - i / m, 2.5).toDouble();
      out[s + i] += math.sin(2 * math.pi * 52 * t) * env * gain;
    }
  }

  thump(0.02, 0.85);
  thump(0.24, 0.55);
  return out;
}

List<double> _tensionLoop() {
  const seconds = 8.0;
  final n = (_rate * seconds).round();
  final out = List<double>.filled(n, 0);
  double last = 0;
  for (var i = 0; i < n; i++) {
    final t = i / _rate;
    final lfo = 0.75 + 0.25 * math.sin(2 * math.pi * 0.11 * t);
    final drone = math.sin(2 * math.pi * 55 * t) * 0.34 +
        math.sin(2 * math.pi * 82.5 * t) * 0.16 +
        math.sin(2 * math.pi * 110 * t) * 0.07;
    final noise = (_rng.nextDouble() * 2 - 1);
    last = last * 0.985 + noise * 0.015;
    out[i] = ((drone * lfo + last) * 0.32).clamp(-1.0, 1.0);
  }
  return out;
}

void _write(String path, List<double> samples) {
  final dataBytes = samples.length * 2;
  final bytes = ByteData(44 + dataBytes);
  void ascii(int offset, String value) {
    for (var i = 0; i < value.length; i++) {
      bytes.setUint8(offset + i, value.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  bytes.setUint32(4, 36 + dataBytes, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  bytes.setUint32(16, 16, Endian.little);
  bytes.setUint16(20, 1, Endian.little); // PCM
  bytes.setUint16(22, 1, Endian.little); // mono
  bytes.setUint32(24, _rate, Endian.little);
  bytes.setUint32(28, _rate * 2, Endian.little);
  bytes.setUint16(32, 2, Endian.little);
  bytes.setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  bytes.setUint32(40, dataBytes, Endian.little);

  for (var i = 0; i < samples.length; i++) {
    final v = (samples[i].clamp(-1.0, 1.0) * 32767).round();
    bytes.setInt16(44 + i * 2, v, Endian.little);
  }
  File(path).writeAsBytesSync(bytes.buffer.asUint8List());
}
