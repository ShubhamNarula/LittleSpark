import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';
import 'audio_service.dart';
import 'pronunciation_dictionary.dart';
import 'web_voice_bridge.dart';

class KidVoiceService extends GetxService {
  static KidVoiceService get to => Get.find();

  final FlutterTts _tts = FlutterTts();
  final RxBool isSpeaking = false.obs;
  final RxString activeVoiceName = ''.obs;

  double _speechRate = kIsWeb ? 0.68 : 0.38;
  double _pitch = 0.95; // Warm, natural human conversational tone
  String _currentLang = "en-US";
  int _currentNarrationSession = 0;
  AudioPlayer? _currentAudioPlayer;

  double get speechRate => _speechRate;
  double get pitch => _pitch;

  Future<KidVoiceService> init() async {
    try {
      if (!kIsWeb) {
        await _tts.setLanguage("en-US");
        _currentLang = "en-US";
        await _tts.setSpeechRate(_speechRate);
        await _tts.setVolume(1.0);
        await _tts.setPitch(_pitch);

        try {
          await _tts.awaitSpeakCompletion(true);
        } catch (_) {}
        await _selectBestVoice();

        _tts.setStartHandler(() {
          isSpeaking.value = true;
          try {
            if (Get.isRegistered<AudioService>()) {
              AudioService.to.duckBgMusic(true);
            }
          } catch (_) {}
        });

        _tts.setCompletionHandler(() {
          isSpeaking.value = false;
          try {
            if (Get.isRegistered<AudioService>()) {
              AudioService.to.duckBgMusic(false);
            }
          } catch (_) {}
        });

        _tts.setCancelHandler(() {
          isSpeaking.value = false;
          try {
            if (Get.isRegistered<AudioService>()) {
              AudioService.to.duckBgMusic(false);
            }
          } catch (_) {}
        });

        _tts.setErrorHandler((msg) {
          isSpeaking.value = false;
          try {
            if (Get.isRegistered<AudioService>()) {
              AudioService.to.duckBgMusic(false);
            }
          } catch (_) {}
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print("KidVoiceService init error: $e");
      }
    }
    return this;
  }

  Future<void> _selectBestVoice() async {
    try {
      final dynamic voices = await _tts.getVoices;
      if (voices is List && voices.isNotEmpty) {
        for (final voice in voices) {
          if (voice is Map) {
            final name = voice['name']?.toString().toLowerCase() ?? '';
            final locale = voice['locale']?.toString().toLowerCase() ?? '';

            if (locale.contains('en-us') || locale.contains('en_us') || locale.contains('en-gb')) {
              if (name.contains('natural') ||
                  name.contains('samantha') ||
                  name.contains('karen') ||
                  name.contains('premium') ||
                  name.contains('child') ||
                  name.contains('neural')) {
                await _tts.setVoice({"name": voice['name'], "locale": voice['locale']});
                activeVoiceName.value = voice['name'].toString();
                return;
              }
            }
          }
        }
      }
    } catch (_) {}
  }

  /// Internal engine stopper
  Future<void> _stopEngine() async {
    try {
      if (_currentAudioPlayer != null) {
        await _currentAudioPlayer!.stop();
        await _currentAudioPlayer!.dispose();
        _currentAudioPlayer = null;
      }
    } catch (_) {}

    if (kIsWeb) {
      stopWebVoice();
    } else {
      try {
        await _tts.stop();
      } catch (_) {}
    }
  }

  /// Play human voice asset if available, otherwise fallback smoothly to natural TTS
  Future<void> playHumanVoiceOrTTS(String text, {String? assetPath}) async {
    await stop();
    final currentSession = ++_currentNarrationSession;

    if (assetPath != null && assetPath.isNotEmpty) {
      try {
        final player = AudioPlayer();
        _currentAudioPlayer = player;
        await player.setAsset(assetPath);
        if (currentSession == _currentNarrationSession) {
          isSpeaking.value = true;
          await player.play();
          isSpeaking.value = false;
          await player.dispose();
          _currentAudioPlayer = null;
          return;
        }
      } catch (_) {
        // Fallback to TTS below
      }
    }

    if (currentSession == _currentNarrationSession) {
      await speak(text);
    }
  }

  /// Speak simple text clearly with a single voice
  Future<void> speak(
    String text, {
    String? languageCode,
    double? pitch,
    double? speechRate,
    String? fallbackText,
    String? fallbackLanguageCode,
  }) async {
    await _stopEngine();
    final currentSession = ++_currentNarrationSession;

    try {
      final normalized = PronunciationDictionary.normalizeForSpeech(text);
      final effectivePitch = pitch ?? _pitch;
      final effectiveRate = speechRate ?? _speechRate;

      if (kIsWeb) {
        if (currentSession == _currentNarrationSession) {
          isSpeaking.value = true;
          speakWebVoice(normalized, effectiveRate, effectivePitch);

          final approxDurationMs = (normalized.length * 90 + 700).clamp(900, 4500);
          Future.delayed(Duration(milliseconds: approxDurationMs), () {
            if (currentSession == _currentNarrationSession) {
              isSpeaking.value = false;
            }
          });
        }
        return;
      }

      String targetLang = languageCode ?? "en-US";
      String targetText = normalized;

      if (languageCode != null) {
        bool isAvailable = false;
        try {
          isAvailable = await _tts.isLanguageAvailable(languageCode);
        } catch (_) {}

        if (!isAvailable && fallbackText != null) {
          targetText = fallbackText;
          targetLang = fallbackLanguageCode ?? "en-US";
        }
      }

      if (_currentLang != targetLang) {
        await _tts.setLanguage(targetLang);
        _currentLang = targetLang;
      }

      await _tts.setPitch(effectivePitch);
      await _tts.setSpeechRate(effectiveRate);
      await _tts.setVolume(1.0);

      if (currentSession == _currentNarrationSession) {
        isSpeaking.value = true;
        await _tts.speak(targetText);
      }
    } catch (e) {
      isSpeaking.value = false;
      if (kDebugMode) {
        print("KidVoiceService speak error: $e");
      }
    }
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
    _currentNarrationSession++;
    await _stopEngine();
    isSpeaking.value = false;
    try {
      if (Get.isRegistered<AudioService>()) {
        AudioService.to.duckBgMusic(false);
      }
    } catch (_) {}
  }

  void updateSettings({double? speechRate, double? pitch}) {
    if (speechRate != null) _speechRate = speechRate.clamp(0.2, 1.5);
    if (pitch != null) _pitch = pitch.clamp(0.5, 2.0);
  }

  @override
  void onClose() {
    stop();
    super.onClose();
  }
}
