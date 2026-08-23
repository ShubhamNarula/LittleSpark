import 'package:get/get.dart';
import 'kid_voice_service.dart';

/// Legacy TTS service wrapper maintained for backward compatibility.
/// Delegates all voice requests to the centralized [KidVoiceService].
class TtsService extends GetxService {
  static TtsService get to => Get.find();

  KidVoiceService get _kidVoice => KidVoiceService.to;

  Future<TtsService> init() async {
    // KidVoiceService handles initialization
    return this;
  }

  Future<void> speak(
    String text, {
    String? languageCode,
    double? pitch,
    double? speechRate,
    String? fallbackText,
    String? fallbackLanguageCode,
  }) async {
    await _kidVoice.speak(
      text,
      languageCode: languageCode,
      pitch: pitch,
      speechRate: speechRate,
      fallbackText: fallbackText,
      fallbackLanguageCode: fallbackLanguageCode,
    );
  }

  Future<void> stop() async {
    await _kidVoice.stop();
  }

  @override
  void onClose() {
    _kidVoice.stop();
    super.onClose();
  }
}
