import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';
import 'cloud_tts_service.dart';

class PremiumTtsService extends GetxService {
  static PremiumTtsService get to => Get.find();

  final CloudTtsService _cloudTts = CloudTtsService.instance;
  final FlutterTts _fallbackTts = FlutterTts();
  final AudioPlayer _assetAudioPlayer = AudioPlayer();

  final RxBool isSpeaking = false.obs;
  final RxBool isCloudEnabled = true.obs;

  Future<PremiumTtsService> init() async {
    // Initialize Cloud TTS Cache
    await _cloudTts.init();

    // Initialize Fallback Flutter TTS with Natural Human Voice
    try {
      await _fallbackTts.setLanguage("en-US");
      await _fallbackTts.setSpeechRate(0.48);
      await _fallbackTts.setVolume(1.0);
      await _fallbackTts.setPitch(1.20);

      // Attempt to pick a premium natural/human voice on iOS / Android / macOS
      try {
        final voices = await _fallbackTts.getVoices;
        if (voices is List) {
          for (final v in voices) {
            if (v is Map) {
              final name = (v['name'] ?? '').toString().toLowerCase();
              final locale = (v['locale'] ?? '').toString().toLowerCase();
              if (locale.contains('en') &&
                  (name.contains('samantha') ||
                   name.contains('siri') ||
                   name.contains('female') ||
                   name.contains('natural') ||
                   name.contains('neural') ||
                   name.contains('en-us-x-sfg'))) {
                await _fallbackTts.setVoice({'name': v['name'], 'locale': v['locale']});
                break;
              }
            }
          }
        }
      } catch (_) {}

      _fallbackTts.setStartHandler(() {
        isSpeaking.value = true;
      });

      _fallbackTts.setCompletionHandler(() {
        isSpeaking.value = false;
      });

      _fallbackTts.setErrorHandler((msg) {
        isSpeaking.value = false;
        debugPrint("Fallback TTS error: $msg");
      });
    } catch (e) {
      debugPrint("PremiumTtsService fallback init error: $e");
    }

    _assetAudioPlayer.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        isSpeaking.value = false;
      }
    });

    return this;
  }

  String _sanitizeForAsset(String text) {
    return text
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }

  /// Check if a pre-generated asset MP3 exists in assets/audio/tts_cache/
  Future<String?> _findMatchingAssetPath(String text) async {
    final slug = _sanitizeForAsset(text);
    if (slug.isEmpty) return null;

    final candidatePath = 'assets/audio/tts_cache/$slug.mp3';
    try {
      // Test if asset exists in bundle
      await rootBundle.load(candidatePath);
      return candidatePath;
    } catch (_) {
      // Not in assets
      return null;
    }
  }

  /// Speak text with multi-tier pipeline:
  /// 1. Pre-generated MP3 Asset (Instant, 100% human quality, offline)
  /// 2. Cloud Neural TTS (Google Cloud Neural2 / Studio voice)
  /// 3. Device TTS Fallback (Offline backup)
  Future<void> speak(
    String text, {
    String? languageCode,
    String? voiceName,
    double pitch = 1.0,
    double rate = 0.95,
  }) async {
    if (text.trim().isEmpty) return;

    await stop();
    isSpeaking.value = true;

    try {
      // --- Priority 1: Check Pre-generated Assets ---
      final assetPath = await _findMatchingAssetPath(text);
      if (assetPath != null) {
        await _assetAudioPlayer.setAsset(assetPath);
        await _assetAudioPlayer.play();
        return;
      }

      // --- Priority 2: Cloud Neural TTS (Google Cloud API) ---
      if (isCloudEnabled.value && _cloudTts.isConfigured) {
        final success = await _cloudTts.speak(
          text,
          languageCode: languageCode,
          voiceName: voiceName,
          pitch: (pitch - 1.0) * 4.0, // Scale to semitones
          rate: rate,
        );

        if (success) {
          isSpeaking.value = false;
          return;
        }
      }

      // --- Priority 3: Fallback Device TTS ---
      debugPrint('PremiumTtsService: Falling back to on-device TTS for "$text"');
      if (languageCode != null) {
        await _fallbackTts.setLanguage(languageCode);
      } else if (RegExp(r'[\u0900-\u097F]').hasMatch(text)) {
        await _fallbackTts.setLanguage('hi-IN');
      } else {
        await _fallbackTts.setLanguage('en-US');
      }

      await _fallbackTts.setPitch(pitch.clamp(0.5, 2.0));
      await _fallbackTts.setSpeechRate(rate.clamp(0.1, 1.0) * 0.5);
      await _fallbackTts.speak(text);
    } catch (e) {
      debugPrint('PremiumTtsService speak error: $e');
      isSpeaking.value = false;
    }
  }

  Future<void> stop() async {
    isSpeaking.value = false;
    try {
      await _assetAudioPlayer.stop();
      await _cloudTts.stop();
      await _fallbackTts.stop();
    } catch (_) {}
  }

  Future<void> pause() async {
    try {
      await _assetAudioPlayer.pause();
      await _cloudTts.pause();
      await _fallbackTts.pause();
    } catch (_) {}
  }

  Future<void> resume() async {
    try {
      await _assetAudioPlayer.play();
      await _cloudTts.resume();
    } catch (_) {}
  }
}
