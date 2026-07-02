// Prefer your real azan: place assets/audio/azan.mp3 then run:
//   dart run tool/sync_adhan_android.dart
//
// This script only generates placeholder WAVs if azan.mp3 is missing.

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

void main() {
  final azan = File('assets/audio/azan.mp3');
  if (azan.existsSync()) {
    stdout.writeln('Found assets/audio/azan.mp3 — syncing to Android…');
    final result = Process.runSync('dart', ['run', 'tool/sync_adhan_android.dart']);
    stdout.write(result.stdout);
    stderr.write(result.stderr);
    exit(result.exitCode);
  }

  stdout.writeln('azan.mp3 not found; generating short placeholder WAVs…');
  _generatePlaceholders();
}

void _generatePlaceholders() {
  const sampleRate = 22050;
  const classic = [
    (440.0, 0.45),
    (523.25, 0.35),
    (587.33, 0.55),
    (659.25, 0.7),
  ];

  final bytes = _buildWav(sampleRate, classic);
  final assetDir = Directory('assets/audio');
  final rawDir = Directory('android/app/src/main/res/raw');
  assetDir.createSync(recursive: true);
  rawDir.createSync(recursive: true);

  for (final dir in [assetDir, rawDir]) {
    File('${dir.path}/adhan_default.wav').writeAsBytesSync(bytes);
  }
  stdout.writeln('Wrote placeholder WAV. Add assets/audio/azan.mp3 and re-run sync.');
}

Uint8List _buildWav(int sampleRate, List<(double freq, double seconds)> notes) {
  final samples = <int>[];
  for (final (freq, seconds) in notes) {
    final count = (sampleRate * seconds).round();
    for (var i = 0; i < count; i++) {
      final t = i / sampleRate;
      final envelope = math.min(1.0, math.min(t * 8, (seconds - t) * 8));
      final v = math.sin(2 * math.pi * freq * t) * envelope * 0.35;
      samples.add((v * 32767).round().clamp(-32768, 32767));
    }
  }

  final dataSize = samples.length * 2;
  final buffer = BytesBuilder();
  void writeStr(String s) => buffer.add(s.codeUnits);
  void write32(int v) => buffer.add([
        v & 0xff,
        (v >> 8) & 0xff,
        (v >> 16) & 0xff,
        (v >> 24) & 0xff,
      ]);
  void write16(int v) => buffer.add([v & 0xff, (v >> 8) & 0xff]);

  writeStr('RIFF');
  write32(36 + dataSize);
  writeStr('WAVE');
  writeStr('fmt ');
  write32(16);
  write16(1);
  write16(1);
  write32(sampleRate);
  write32(sampleRate * 2);
  write16(2);
  write16(16);
  writeStr('data');
  write32(dataSize);
  for (final s in samples) {
    write16(s);
  }
  return buffer.toBytes();
}
