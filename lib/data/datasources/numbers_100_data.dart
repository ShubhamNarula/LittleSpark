class NumberItem {
  final int value;
  final String word;
  final String emoji;
  final String funFact;

  const NumberItem({
    required this.value,
    required this.word,
    required this.emoji,
    required this.funFact,
  });
}

class Numbers100Data {
  static final List<NumberItem> numbers = List.generate(100, (index) {
    final num = index + 1;
    return NumberItem(
      value: num,
      word: _toWord(num),
      emoji: _getEmojiForNumber(num),
      funFact: _getFunFact(num),
    );
  });

  static const List<int> skipCountBy2 = [2, 4, 6, 8, 10, 12, 14, 16, 18, 20];
  static const List<int> skipCountBy5 = [5, 10, 15, 20, 25, 30, 35, 40, 45, 50];
  static const List<int> skipCountBy10 = [10, 20, 30, 40, 50, 60, 70, 80, 90, 100];

  static String _toWord(int n) {
    const units = [
      'Zero', 'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight', 'Nine',
      'Ten', 'Eleven', 'Twelve', 'Thirteen', 'Fourteen', 'Fifteen', 'Sixteen', 'Seventeen', 'Eighteen', 'Nineteen'
    ];
    const tens = ['', '', 'Twenty', 'Thirty', 'Forty', 'Fifty', 'Sixty', 'Seventy', 'Eighty', 'Ninety'];

    if (n < 20) return units[n];
    if (n == 100) return 'One Hundred';
    final t = n ~/ 10;
    final u = n % 10;
    return u == 0 ? tens[t] : '${tens[t]} ${units[u]}';
  }

  static String _getEmojiForNumber(int n) {
    const emojis = ['🎈', '⭐', '🍎', '🐱', '🚀', '🌺', '⚽', '🍦', '🐝', '🐬'];
    return emojis[(n - 1) % emojis.length];
  }

  static String _getFunFact(int n) {
    if (n == 1) return 'You have 1 nose and 1 mouth!';
    if (n == 2) return 'You have 2 eyes and 2 ears!';
    if (n == 3) return 'A triangle has 3 sides!';
    if (n == 4) return 'A cute dog has 4 paws!';
    if (n == 5) return 'You have 5 fingers on each hand!';
    if (n == 7) return 'There are 7 colors in a rainbow!';
    if (n == 8) return 'An octopus has 8 arms in the ocean!';
    if (n == 10) return 'You have 10 toes on both feet!';
    if (n == 12) return 'There are 12 months in a whole year!';
    if (n == 24) return 'There are 24 hours in every day!';
    if (n == 50) return '50 is half of 100!';
    if (n == 100) return '100 is 10 groups of 10!';
    return '$n is made of ${n ~/ 10} tens and ${n % 10} ones!';
  }
}
