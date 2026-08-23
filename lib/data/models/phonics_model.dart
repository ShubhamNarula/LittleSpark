class PhonicsModel {
  final String letter;
  final String uppercase;
  final String lowercase;
  final String phonicSound;
  final String phoneticSpelling;
  final String word;
  final String emoji;
  final String funFact;
  final String exampleSentence;
  final int colorHex;
  final List<String> quizOptions;
  final int correctQuizIndex;

  PhonicsModel({
    required this.letter,
    required this.uppercase,
    required this.lowercase,
    required this.phonicSound,
    required this.phoneticSpelling,
    required this.word,
    required this.emoji,
    required this.funFact,
    required this.exampleSentence,
    required this.colorHex,
    required this.quizOptions,
    required this.correctQuizIndex,
  });
}
