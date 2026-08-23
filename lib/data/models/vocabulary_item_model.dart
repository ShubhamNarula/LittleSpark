class VocabularyItem {
  final String word;
  final String category;
  final String emoji;
  final String simpleSentence;
  final String? funFact;
  final int colorHex;

  VocabularyItem({
    required this.word,
    required this.category,
    required this.emoji,
    required this.simpleSentence,
    this.funFact,
    this.colorHex = 0xFF8B5CF6,
  });
}
