import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';

/// Pure-Dart offline PCM WAV synthesizer for xylophone/piano notes, bubbles & game SFX.
/// Eliminates external audio dependency so musical play works 100% offline with zero latency.
class SoundSynth {
  SoundSynth._();

  static const int _sampleRate = 22050;

  /// Musical frequencies (Hz) for C Major octave (C4..C5)
  static const Map<String, double> notesHz = {
    'C4': 261.63,
    'D4': 293.66,
    'E4': 329.63,
    'F4': 349.23,
    'G4': 392.00,
    'A4': 440.00,
    'B4': 493.88,
    'C5': 523.25,
  };

  /// Ensures all xylophone notes & SFX .wav files exist in cache directory and returns map of paths.
  static Future<Map<String, String>> prepareOfflineSounds() async {
    final Map<String, String> paths = {};
    final dir = await getTemporaryDirectory();
    final synthDir = Directory('${dir.path}/littlespark_synth_v1');
    if (!await synthDir.exists()) {
      await synthDir.create(recursive: true);
    }

    // Generate clean warm marimba/xylophone notes for C4..C5
    for (final entry in notesHz.entries) {
      final file = File('${synthDir.path}/note_${entry.key}.wav');
      if (!await file.exists()) {
        final bytes = _generateToneWav(
          frequency: entry.value,
          durationSec: 0.55,
          harmonics: const [1.0, 0.35, 0.12],
          decayRate: 5.5,
        );
        await file.writeAsBytes(bytes, flush: true);
      }
      paths[entry.key] = file.path;
    }

    // Cheerful ascending bubble pop chirp
    final popFile = File('${synthDir.path}/sfx_bubble_pop.wav');
    if (!await popFile.exists()) {
      await popFile.writeAsBytes(_generateChirpWav(startHz: 480, endHz: 960, durationSec: 0.12), flush: true);
    }
    paths['bubble_pop'] = popFile.path;

    // Gentle low marimba "try again" thud (non-scary for toddlers)
    final softOopsFile = File('${synthDir.path}/sfx_soft_oops.wav');
    if (!await softOopsFile.exists()) {
      await softOopsFile.writeAsBytes(_generateChirpWav(startHz: 260, endHz: 180, durationSec: 0.22), flush: true);
    }
    paths['soft_oops'] = softOopsFile.path;

    // Egg crack tap
    final crackFile = File('${synthDir.path}/sfx_egg_crack.wav');
    if (!await crackFile.exists()) {
      await crackFile.writeAsBytes(_generateToneWav(frequency: 360, durationSec: 0.16, harmonics: const [1.0, 0.5], decayRate: 14.0), flush: true);
    }
    paths['egg_crack'] = crackFile.path;

    return paths;
  }

  static Uint8List _generateToneWav({
    required double frequency,
    required double durationSec,
    required List<double> harmonics,
    required double decayRate,
  }) {
    final int numSamples = (_sampleRate * durationSec).toInt();
    final Int16List samples = Int16List(numSamples);

    for (int i = 0; i < numSamples; i++) {
      final double t = i / _sampleRate;
      // Fast attack (5ms) + exponential decay for crisp percussive xylophone envelope
      final double attack = t < 0.005 ? (t / 0.005) : 1.0;
      final double env = attack * math.exp(-decayRate * t);

      double wave = 0.0;
      for (int h = 0; h < harmonics.length; h++) {
        wave += harmonics[h] * math.sin(2.0 * math.pi * frequency * (h + 1) * t);
      }
      wave /= harmonics.reduce((a, b) => a + b);

      samples[i] = (wave * env * 22000).clamp(-32767.0, 32767.0).toInt();
    }

    return _encodeWav16BitMono(samples);
  }

  static Uint8List _generateChirpWav({
    required double startHz,
    required double endHz,
    required double durationSec,
  }) {
    final int numSamples = (_sampleRate * durationSec).toInt();
    final Int16List samples = Int16List(numSamples);
    double phase = 0.0;

    for (int i = 0; i < numSamples; i++) {
      final double progress = i / numSamples;
      final double freq = startHz + (endHz - startHz) * progress;
      final double attack = i < 120 ? (i / 120.0) : 1.0;
      final double env = attack * (1.0 - progress);

      phase += (2.0 * math.pi * freq) / _sampleRate;
      final double val = math.sin(phase) * env * 22000;
      samples[i] = val.clamp(-32767.0, 32767.0).toInt();
    }

    return _encodeWav16BitMono(samples);
  }

  static Uint8List _encodeWav16BitMono(Int16List samples) {
    final int dataSize = samples.length * 2;
    final ByteData buffer = ByteData(44 + dataSize);

    // RIFF header
    buffer.setUint8(0, 0x52); // R
    buffer.setUint8(1, 0x49); // I
    buffer.setUint8(2, 0x46); // F
    buffer.setUint8(3, 0x46); // F
    buffer.setUint32(4, 36 + dataSize, Endian.little);
    buffer.setUint8(8, 0x57); // W
    buffer.setUint8(9, 0x41); // A
    buffer.setUint8(10, 0x56); // V
    buffer.setUint8(11, 0x45); // E

    // fmt chunk
    buffer.setUint8(12, 0x66); // f
    buffer.setUint8(13, 0x6D); // m
    buffer.setUint8(14, 0x74); // t
    buffer.setUint8(15, 0x20); // ' '
    buffer.setUint32(16, 16, Endian.little); // PCM header size
    buffer.setUint16(20, 1, Endian.little); // Linear PCM
    buffer.setUint16(22, 1, Endian.little); // Mono
    buffer.setUint32(24, _sampleRate, Endian.little);
    buffer.setUint32(28, _sampleRate * 2, Endian.little);
    buffer.setUint16(32, 2, Endian.little);
    buffer.setUint16(34, 16, Endian.little);

    // data chunk
    buffer.setUint8(36, 0x64); // d
    buffer.setUint8(37, 0x61); // a
    buffer.setUint8(38, 0x74); // t
    buffer.setUint8(39, 0x61); // a
    buffer.setUint32(40, dataSize, Endian.little);

    for (int i = 0; i < samples.length; i++) {
      buffer.setInt16(44 + (i * 2), samples[i], Endian.little);
    }

    return buffer.buffer.asUint8List();
  }
}
