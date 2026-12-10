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

  Map<String, String>? _bestEnVoice;
  Map<String, String>? _bestHiVoice;

  static const List<String> _roboticBlacklist = [
    'albert',
    'bad',
    'bahh',
    'bells',
    'boing',
    'bubbles',
    'cellos',
    'deranged',
    'eddy',
    'flo',
    'fred',
    'good',
    'grandma',
    'grandpa',
    'hysterical',
    'jester',
    'junior',
    'kathy',
    'organ',
    'princess',
    'ralph',
    'reed',
    'rocko',
    'sandy',
    'shelley',
    'superstar',
    'trinoids',
    'whisper',
    'wobble',
    'zarvox',
    'espeak',
  ];

  Future<PremiumTtsService> init() async {
    await _cloudTts.init();

    try {
      await _fallbackTts.setLanguage("en-US");
      await _fallbackTts.setSpeechRate(0.39);
      await _fallbackTts.setVolume(1.0);
      await _fallbackTts.setPitch(1.02);

      // Rank and cache highest-quality natural voices for English & Hindi
      try {
        final voices = await _fallbackTts.getVoices;
        if (voices is List) {
          _bestEnVoice = _selectBestVoice(voices, isHindi: false);
          _bestHiVoice = _selectBestVoice(voices, isHindi: true);
          debugPrint('PremiumTtsService best EN voice: $_bestEnVoice');
          debugPrint('PremiumTtsService best HI voice: $_bestHiVoice');
          if (_bestEnVoice != null) {
            await _fallbackTts.setVoice(_bestEnVoice!);
          }
        }
      } catch (e) {
        debugPrint("Voice discovery skipped: $e");
      }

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

  Map<String, String>? _selectBestVoice(List<dynamic> voices, {required bool isHindi}) {
    int bestScore = -9999;
    Map<String, String>? best;

    for (final v in voices) {
      if (v is! Map) continue;
      final rawName = (v['name'] ?? '').toString();
      final rawLocale = (v['locale'] ?? '').toString();
      final name = rawName.toLowerCase();
      final locale = rawLocale.toLowerCase();

      if (isHindi) {
        if (!locale.startsWith('hi')) continue;
      } else {
        if (!locale.startsWith('en')) continue;
      }

      if (_roboticBlacklist.any((bad) => name.contains(bad))) continue;

      int score = 0;

      // Quality markers (Android Google HD / iOS Enhanced & Natural Siri)
      if (name.contains('enhanced')) score += 120;
      if (name.contains('premium')) score += 120;
      if (name.contains('neural')) score += 110;
      if (name.contains('natural')) score += 105;
      if (name.contains('studio')) score += 105;
      if (name.contains('network')) score += 90;
      if (name.contains('wavenet')) score += 90;
      if (name.contains('siri')) score += 75;

      // Warm recognizable female/friendly voices on iOS/Android
      const preferred = [
        'ava',
        'zoe',
        'samantha',
        'allison',
        'nicky',
        'karen',
        'serena',
        'lekha',
        'kyra',
        'isha',
        'veena',
        'sfg',
        'tpf',
        'ene',
        'hia',
        'hic',
        'hid',
      ];
      if (preferred.any((p) => name.contains(p))) score += 55;
      if (name.contains('female')) score += 20;

      // Prefer clear US/IN English accents
      if (!isHindi && (locale == 'en-us' || locale == 'en-in' || locale == 'en-gb')) {
        score += 15;
      }

      // Deprioritize robotic compact profiles when higher quality exists
      if (name.contains('compact')) score -= 60;

      if (score > bestScore) {
        bestScore = score;
        best = {'name': rawName, 'locale': rawLocale};
      }
    }

    return best;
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
      await rootBundle.load(candidatePath);
      return candidatePath;
    } catch (_) {
      return null;
    }
  }

  /// Speak text with multi-tier pipeline:
  /// 1. Pre-generated MP3 Asset (Instant, 100% human quality, offline)
  /// 2. Cloud Neural TTS (Google Cloud Neural2 / Studio voice)
  /// 3. Warm-tuned On-Device TTS Fallback (Best natural voice & kid-friendly pacing)
  Future<void> speak(
    String text, {
    String? languageCode,
    String? voiceName,
    double pitch = 1.0,
    double rate = 0.78,
  }) async {
    if (text.trim().isEmpty) return;

    await stop();
    isSpeaking.value = true;

    final bool isHindiText =
        (languageCode != null && languageCode.toLowerCase().startsWith('hi')) ||
            RegExp(r'[\u0900-\u097F]').hasMatch(text);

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
          pitch: (pitch - 1.0) * 3.0,
          rate: isHindiText ? 0.82 : 0.85,
        );

        if (success) {
          isSpeaking.value = false;
          return;
        }
      }

      // --- Priority 3: Warm-Tuned Device TTS ---
      if (isHindiText) {
        if (_bestHiVoice != null) {
          await _fallbackTts.setVoice(_bestHiVoice!);
        } else {
          await _fallbackTts.setLanguage(languageCode ?? 'hi-IN');
        }
      } else {
        if (_bestEnVoice != null && (languageCode == null || languageCode.startsWith('en'))) {
          await _fallbackTts.setVoice(_bestEnVoice!);
        } else {
          await _fallbackTts.setLanguage(languageCode ?? 'en-US');
        }
      }

      // Gentle warm pitch (avoid harsh synthetic pitch shifting)
      final naturalPitch = (pitch * 1.02).clamp(0.88, 1.12);
      await _fallbackTts.setPitch(naturalPitch);

      // Gentle clear teacher cadence (not fast, not dragging too slow)
      final baseRate = rate.clamp(0.4, 1.0);
      final targetRate = isHindiText
          ? (baseRate * 0.47).clamp(0.32, 0.39)
          : (baseRate * 0.50).clamp(0.34, 0.41);
      await _fallbackTts.setSpeechRate(targetRate);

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
