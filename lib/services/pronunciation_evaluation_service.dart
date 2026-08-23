import 'dart:math';

enum PronunciationRating {
  excellent,
  good,
  tryAgain,
}

class PronunciationResult {
  final PronunciationRating rating;
  final double scorePercent; // 0 to 100
  final String feedbackText;
  final String targetWord;
  final String recognizedText;

  const PronunciationResult({
    required this.rating,
    required this.scorePercent,
    required this.feedbackText,
    required this.targetWord,
    required this.recognizedText,
  });

  bool get isSuccessful => rating == PronunciationRating.excellent || rating == PronunciationRating.good;
}

class PronunciationEvaluationService {
  /// Normalize text: lowercase, strip punctuation and extra whitespace
  static String normalize(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Calculates Levenshtein similarity distance between two strings
  static double calculateSimilarity(String s1, String s2) {
    final a = normalize(s1);
    final b = normalize(s2);

    if (a.isEmpty && b.isEmpty) return 1.0;
    if (a.isEmpty || b.isEmpty) return 0.0;
    if (a == b) return 1.0;
    if (b.contains(a) || a.contains(b)) return 0.90;

    final distance = _levenshteinDistance(a, b);
    final maxLength = max(a.length, b.length);
    return (1.0 - (distance / maxLength)).clamp(0.0, 1.0);
  }

  static int _levenshteinDistance(String s1, String s2) {
    if (s1 == s2) return 0;
    if (s1.isEmpty) return s2.length;
    if (s2.isEmpty) return s1.length;

    List<int> v0 = List<int>.filled(s2.length + 1, 0);
    List<int> v1 = List<int>.filled(s2.length + 1, 0);

    for (int i = 0; i <= s2.length; i++) {
      v0[i] = i;
    }

    for (int i = 0; i < s1.length; i++) {
      v1[0] = i + 1;
      for (int j = 0; j < s2.length; j++) {
        final cost = (s1[i] == s2[j]) ? 0 : 1;
        v1[j + 1] = min(v1[j] + 1, min(v0[j + 1] + 1, v0[j] + cost));
      }
      for (int j = 0; j <= s2.length; j++) {
        v0[j] = v1[j];
      }
    }

    return v1[s2.length];
  }

  /// Evaluates child pronunciation and returns kid-friendly encouragement
  static PronunciationResult evaluate({
    required String targetWord,
    required String recognizedSpeech,
    double excellentThreshold = 80.0,
    double goodThreshold = 55.0,
  }) {
    final cleanTarget = normalize(targetWord);
    final cleanRecognized = normalize(recognizedSpeech);

    double similarity = 0.0;

    // Check if target is a substring of recognized speech
    if (cleanRecognized.contains(cleanTarget)) {
      similarity = 1.0;
    } else {
      // Split words and compare closest token
      final tokens = cleanRecognized.split(' ');
      for (final token in tokens) {
        final tokenScore = calculateSimilarity(cleanTarget, token);
        if (tokenScore > similarity) {
          similarity = tokenScore;
        }
      }
    }

    final scorePercent = similarity * 100.0;

    PronunciationRating rating;
    String feedback;

    if (scorePercent >= excellentThreshold) {
      rating = PronunciationRating.excellent;
      feedback = "🎉 Wonderful! You said '$targetWord' perfectly!";
    } else if (scorePercent >= goodThreshold) {
      rating = PronunciationRating.good;
      feedback = "🌟 Great try! Let's say '$targetWord' together!";
    } else {
      rating = PronunciationRating.tryAgain;
      feedback = "✨ Almost! Listen once more and give it another try!";
    }

    return PronunciationResult(
      rating: rating,
      scorePercent: scorePercent,
      feedbackText: feedback,
      targetWord: targetWord,
      recognizedText: recognizedSpeech,
    );
  }
}
