import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:crypto/crypto.dart';

class CloudTtsService {
  static final CloudTtsService instance = CloudTtsService._internal();
  CloudTtsService._internal();

  final AudioPlayer _player = AudioPlayer();
  Directory? _cacheDir;

  String? get apiKey => dotenv.env['GOOGLE_CLOUD_TTS_API_KEY'];
  String get defaultEnVoice => dotenv.env['GOOGLE_TTS_VOICE_NAME'] ?? 'en-US-Neural2-F';
  String get defaultHiVoice => dotenv.env['GOOGLE_TTS_HINDI_VOICE_NAME'] ?? 'hi-IN-Neural2-A';

  bool get isConfigured => apiKey != null && apiKey!.trim().isNotEmpty && !apiKey!.contains('your_google');

  Future<void> init() async {
    try {
      final baseDir = await getApplicationDocumentsDirectory();
      _cacheDir = Directory('${baseDir.path}/cloud_tts_cache');
      if (!await _cacheDir!.exists()) {
        await _cacheDir!.create(recursive: true);
      }
    } catch (e) {
      debugPrint('CloudTtsService init cache dir error: $e');
    }
  }

  String _hashText(String text, String lang, String voice) {
    final bytes = utf8.encode('$text|$lang|$voice');
    return md5.convert(bytes).toString();
  }

  bool _isHindi(String text) {
    // Check if text contains Devanagari Unicode characters (U+0900 to U+097F)
    return RegExp(r'[\u0900-\u097F]').hasMatch(text);
  }

  /// Synthesizes text via Google Cloud TTS and plays it directly via just_audio
  Future<bool> speak(
    String text, {
    String? languageCode,
    String? voiceName,
    double pitch = 0.5,
    double rate = 0.85,
  }) async {
    if (text.trim().isEmpty) return false;

    try {
      final isHindiText = _isHindi(text);
      final lang = languageCode ?? (isHindiText ? 'hi-IN' : 'en-US');
      final voice = voiceName ?? (isHindiText ? defaultHiVoice : defaultEnVoice);

      // Check local file cache first
      final hash = _hashText(text, lang, voice);
      File? cachedFile;
      if (_cacheDir != null) {
        cachedFile = File('${_cacheDir!.path}/$hash.mp3');
      }

      if (cachedFile != null && await cachedFile.exists()) {
        await _player.stop();
        await _player.setFilePath(cachedFile.path);
        await _player.play();
        return true;
      }

      // If not cached, call Google Cloud TTS REST API
      if (!isConfigured) {
        debugPrint('CloudTtsService: API key is not configured in .env');
        return false;
      }

      final url = Uri.parse('https://texttospeech.googleapis.com/v1/text:synthesize?key=$apiKey');

      final body = jsonEncode({
        'input': {'text': text},
        'voice': {
          'languageCode': lang,
          'name': voice,
        },
        'audioConfig': {
          'audioEncoding': 'MP3',
          'speakingRate': rate.clamp(0.25, 4.0),
          'pitch': pitch.clamp(-20.0, 20.0),
          'effectsProfileId': ['small-bluetooth-speaker-class-device'],
        },
      });

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final String? audioBase64 = data['audioContent'];

        if (audioBase64 != null && audioBase64.isNotEmpty) {
          final bytes = base64Decode(audioBase64);

          // Save to local cache
          if (cachedFile != null) {
            await cachedFile.writeAsBytes(bytes);
            await _player.stop();
            await _player.setFilePath(cachedFile.path);
          } else {
            // In-memory fallback
            final tempFile = File('${(await getTemporaryDirectory()).path}/temp_tts.mp3');
            await tempFile.writeAsBytes(bytes);
            await _player.stop();
            await _player.setFilePath(tempFile.path);
          }

          await _player.play();
          return true;
        }
      } else {
        debugPrint('Google Cloud TTS Error (${response.statusCode}): ${response.body}');
      }
    } catch (e) {
      debugPrint('CloudTtsService.speak error: $e');
    }

    return false;
  }

  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {}
  }

  Future<void> pause() async {
    try {
      await _player.pause();
    } catch (_) {}
  }

  Future<void> resume() async {
    try {
      await _player.play();
    } catch (_) {}
  }

  void dispose() {
    _player.dispose();
  }
}
