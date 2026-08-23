import 'pronunciation_dictionary.dart';

/// Segment of structured speech with customizable delay and pitch
class SpeechSegment {
  final String text;
  final Duration pauseAfter;
  final double? pitch;
  final double? rate;

  SpeechSegment({
    required this.text,
    this.pauseAfter = const Duration(milliseconds: 350),
    this.pitch,
    this.rate,
  });
}

/// Helper to build structured, natural learning narration sequences
class NarrationBuilder {
  /// Builds phonics learning sequence:
  /// 1. "Letter A."
  /// 2. "A says /æ/."
  /// 3. "A... Apple!"
  /// 4. "Can you say Apple?"
  static List<SpeechSegment> buildLetterPhonicsNarration({
    required String letter,
    required String word,
    String? customPhonicSound,
  }) {
    final phonic = customPhonicSound ?? PronunciationDictionary.getPhonicSound(letter.toLowerCase());

    return [
      SpeechSegment(
        text: "Letter $letter.",
        pauseAfter: const Duration(milliseconds: 400),
        pitch: 1.2,
        rate: 0.42,
      ),
      SpeechSegment(
        text: "$letter says $phonic.",
        pauseAfter: const Duration(milliseconds: 500),
        pitch: 1.15,
        rate: 0.40,
      ),
      SpeechSegment(
        text: "$letter... $word!",
        pauseAfter: const Duration(milliseconds: 600),
        pitch: 1.25,
        rate: 0.43,
      ),
      SpeechSegment(
        text: "Can you say $word?",
        pauseAfter: const Duration(milliseconds: 200),
        pitch: 1.2,
        rate: 0.44,
      ),
    ];
  }

  /// Builds counting narration for numbers:
  /// "Number 5." -> "Let's count to 5!" -> "1, 2, 3, 4, 5!" -> "Great job!"
  static List<SpeechSegment> buildNumberNarration(int number) {
    return [
      SpeechSegment(
        text: "Number $number.",
        pauseAfter: const Duration(milliseconds: 400),
        pitch: 1.2,
        rate: 0.42,
      ),
      SpeechSegment(
        text: "Let's count together!",
        pauseAfter: const Duration(milliseconds: 300),
        pitch: 1.2,
        rate: 0.44,
      ),
    ];
  }

  /// Word vocabulary narration:
  /// "Apple." -> "An apple is a sweet and crunchy fruit!"
  static List<SpeechSegment> buildVocabularyNarration({
    required String word,
    required String sentence,
  }) {
    return [
      SpeechSegment(
        text: word,
        pauseAfter: const Duration(milliseconds: 450),
        pitch: 1.25,
        rate: 0.42,
      ),
      SpeechSegment(
        text: sentence,
        pauseAfter: const Duration(milliseconds: 300),
        pitch: 1.18,
        rate: 0.43,
      ),
    ];
  }
}
