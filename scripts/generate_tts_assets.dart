import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

const voiceEn = 'en-US-Neural2-F';
const voiceHi = 'hi-IN-Neural2-A';

const List<Map<String, String>> phrases = [
  // 🔤 Alphabets
  {'text': 'A is for Apple', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'B is for Ball', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'C is for Cat', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'D is for Dog', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'E is for Elephant', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'F is for Fish', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'G is for Giraffe', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'H is for Horse', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'I is for Ice Cream', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'J is for Juice', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'K is for Kangaroo', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'L is for Lion', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'M is for Monkey', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'N is for Nest', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'O is for Owl', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'P is for Panda', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Q is for Queen', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'R is for Rabbit', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'S is for Star', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'T is for Tiger', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'U is for Umbrella', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'V is for Violin', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'W is for Watch', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'X is for Xylophone', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Y is for Yacht', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Z is for Zebra', 'lang': 'en-US', 'voice': voiceEn},

  // 🔢 Numbers
  {'text': 'Number 1', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Number 2', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Number 3', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Number 4', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Number 5', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Number 6', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Number 7', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Number 8', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Number 9', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Number 10', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Number 11', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Number 12', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Number 13', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Number 14', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Number 15', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Number 16', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Number 17', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Number 18', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Number 19', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Number 20', 'lang': 'en-US', 'voice': voiceEn},

  // 🎉 Praises & Celebrations
  {'text': 'Great job!', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Awesome!', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Super star!', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'You did it!', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Try again!', 'lang': 'en-US', 'voice': voiceEn},
  {'text': 'Keep going!', 'lang': 'en-US', 'voice': voiceEn},

  // 🇮🇳 Hindi Phrases
  {'text': 'बहुत बढ़िया!', 'lang': 'hi-IN', 'voice': voiceHi},
  {'text': 'शानदार!', 'lang': 'hi-IN', 'voice': voiceHi},
  {'text': 'फिर से कोशिश करो!', 'lang': 'hi-IN', 'voice': voiceHi},
];

String sanitize(String text) {
  final cleaned = text.trim().toLowerCase().replaceAll(RegExp(r'[^a-zA-Z0-9\u0900-\u097F]+'), '_');
  return '${cleaned.replaceAll(RegExp(r'^_+|_+$'), '')}.mp3';
}

String loadApiKey() {
  final envFile = File('.env');
  if (envFile.existsSync()) {
    final lines = envFile.readAsLinesSync();
    for (final line in lines) {
      if (line.startsWith('GOOGLE_CLOUD_TTS_API_KEY=')) {
        final val = line.split('=')[1].trim().replaceAll('"', '').replaceAll("'", '');
        if (val.isNotEmpty && !val.startsWith('your_')) {
          return val;
        }
      }
    }
  }
  return '';
}

void main(List<String> args) async {
  String apiKey = loadApiKey();
  for (final arg in args) {
    if (arg.startsWith('--key=')) {
      apiKey = arg.substring(6).trim();
    }
  }

  if (apiKey.isEmpty) {
    print('\n❌ Error: Google Cloud TTS API key not found in .env or arguments.');
    print('Usage: dart run scripts/generate_tts_assets.dart --key="YOUR_API_KEY"\n');
    exit(1);
  }

  final outDir = Directory('assets/audio/tts_cache');
  if (!outDir.existsSync()) {
    outDir.createSync(recursive: true);
  }

  print('\n🚀 Generating ${phrases.length} human-like TTS audio assets...');

  int success = 0;
  for (int i = 0; i < phrases.length; i++) {
    final item = phrases[i];
    final filename = sanitize(item['text']!);
    final outFile = File('${outDir.path}/$filename');

    if (outFile.existsSync()) {
      print('[${i + 1}/${phrases.length}] ⚡ Skipped (already exists): $filename');
      success++;
      continue;
    }

    try {
      final url = Uri.parse('https://texttospeech.googleapis.com/v1/text:synthesize?key=$apiKey');
      final resp = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'input': {'text': item['text']},
          'voice': {'languageCode': item['lang'], 'name': item['voice']},
          'audioConfig': {
            'audioEncoding': 'MP3',
            'speakingRate': 0.95,
            'pitch': 0.0,
            'effectsProfileId': ['small-bluetooth-speaker-class-device']
          }
        }),
      );

      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        final base64Audio = data['audioContent'] as String?;
        if (base64Audio != null) {
          await outFile.writeAsBytes(base64Decode(base64Audio));
          print('[${i + 1}/${phrases.length}] ✅ Generated: $filename ("${item['text']}")');
          success++;
        }
      } else {
        print('[${i + 1}/${phrases.length}] ❌ Failed (${resp.statusCode}): ${resp.body}');
      }
    } catch (e) {
      print('[${i + 1}/${phrases.length}] ❌ Error: $e');
    }
  }

  print('\n✨ Complete! Generated $success/${phrases.length} assets.\n');
}
