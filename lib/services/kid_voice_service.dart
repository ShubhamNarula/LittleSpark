import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';
import 'audio_service.dart';
import 'premium_tts_service.dart';
import 'pronunciation_dictionary.dart';

class KidVoiceService extends GetxService {
  static KidVoiceService get to => Get.find();

  final RxBool isSpeaking = false.obs;
  AudioPlayer? _directPlayer;

  double _speechRate = 0.95;
  double _pitch = 1.0;

  double get speechRate => _speechRate;
  double get pitch => _pitch;

  Future<KidVoiceService> init() async {
    return this;
  }

  /// Play human voice asset if available, otherwise fallback smoothly to Premium TTS
  Future<void> playHumanVoiceOrTTS(String text, {String? assetPath}) async {
    await stop();

    if (assetPath != null && assetPath.isNotEmpty) {
      try {
        _directPlayer = AudioPlayer();
        await _directPlayer!.setAsset(assetPath);
        _duckBg(true);
        isSpeaking.value = true;
        await _directPlayer!.play();
        isSpeaking.value = false;
        _duckBg(false);
        await _directPlayer!.dispose();
        _directPlayer = null;
        return;
      } catch (_) {
        // Fallback to Premium TTS below
      }
    }

    await speak(text);
  }

  /// Speaks text with multi-tier Premium TTS (pre-rendered MP3 -> Google Cloud Neural2 -> Fallback)
  Future<void> speak(
    String text, {
    String? languageCode,
    double? pitch,
    double? speechRate,
    String? fallbackText,
    String? fallbackLanguageCode,
  }) async {
    await stop();

    try {
      final normalized = PronunciationDictionary.normalizeForSpeech(text);
      final effectivePitch = pitch ?? _pitch;
      final effectiveRate = speechRate ?? _speechRate;

      _duckBg(true);
      isSpeaking.value = true;

      if (Get.isRegistered<PremiumTtsService>()) {
        await PremiumTtsService.to.speak(
          normalized,
          languageCode: languageCode,
          pitch: effectivePitch,
          rate: effectiveRate,
        );
      }
    } catch (e) {
      debugPrint("KidVoiceService.speak error: $e");
    } finally {
      isSpeaking.value = false;
      _duckBg(false);
    }
  }

  void _duckBg(bool duck) {
    try {
      if (Get.isRegistered<AudioService>()) {
        AudioService.to.duckBgMusic(duck);
      }
    } catch (_) {}
  }

  /// Specialized clean phonics narration: speaks one concise phrase
  Future<void> speakPhonics(String letter, String word, {String? customPhonicSound, String? assetPath}) async {
    await playHumanVoiceOrTTS("$letter for $word.", assetPath: assetPath);
  }

  /// Specialized counting narration helper
  Future<void> speakNumber(int number, {String? assetPath}) async {
    await playHumanVoiceOrTTS("Number $number.", assetPath: assetPath);
  }

  /// Specialized vocabulary narration helper
  Future<void> speakWord(String word, [String? sentence, String? assetPath]) async {
    final text = (sentence != null && sentence.isNotEmpty) ? "$word. $sentence" : word;
    await playHumanVoiceOrTTS(text, assetPath: assetPath);
  }

  /// Stop any ongoing speech immediately
  Future<void> stop() async {
    try {
      if (_directPlayer != null) {
        await _directPlayer!.stop();
        await _directPlayer!.dispose();
        _directPlayer = null;
      }
    } catch (_) {}

    try {
      if (Get.isRegistered<PremiumTtsService>()) {
        await PremiumTtsService.to.stop();
      }
    } catch (_) {}

    isSpeaking.value = false;
    _duckBg(false);
  }

  void updateSettings({double? speechRate, double? pitch}) {
    if (speechRate != null) _speechRate = speechRate;
    if (pitch != null) _pitch = pitch;
  }

  @override
  void onClose() {
    stop();
    super.onClose();
  }
}
