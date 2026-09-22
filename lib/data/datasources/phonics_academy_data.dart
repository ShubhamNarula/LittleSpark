class PhonicsWord {
  final String word;
  final String family;
  final String vowel;
  final String emoji;
  final String soundKey;
  final List<String> scrambled;

  const PhonicsWord({
    required this.word,
    required this.family,
    required this.vowel,
    required this.emoji,
    required this.soundKey,
    required this.scrambled,
  });
}

class PhonicsAcademyData {
  static const List<String> shortVowels = ['A', 'E', 'I', 'O', 'U'];

  static const Map<String, List<String>> wordFamilies = {
    '-at': ['CAT', 'BAT', 'HAT', 'MAT', 'RAT', 'FAT'],
    '-an': ['CAN', 'FAN', 'MAN', 'PAN', 'VAN', 'RAN'],
    '-ap': ['CAP', 'MAP', 'TAP', 'NAP', 'GAP'],
    '-en': ['HEN', 'PEN', 'TEN', 'MEN', 'DEN'],
    '-et': ['NET', 'PET', 'JET', 'WET', 'SET'],
    '-in': ['PIN', 'BIN', 'TIN', 'WIN', 'FIN'],
    '-ig': ['PIG', 'BIG', 'DIG', 'FIG', 'WIG'],
    '-op': ['MOP', 'TOP', 'HOP', 'POP', 'COP'],
    '-ot': ['HOT', 'POT', 'DOT', 'COT', 'NOT'],
    '-ug': ['BUG', 'HUG', 'JUG', 'MUG', 'RUG'],
    '-un': ['SUN', 'RUN', 'BUN', 'FUN', 'GUN'],
  };

  static const List<PhonicsWord> cvcWords = [
    PhonicsWord(word: 'CAT', family: '-at', vowel: 'A', emoji: '🐱', soundKey: 'k-ae-t', scrambled: ['T', 'C', 'A']),
    PhonicsWord(word: 'BAT', family: '-at', vowel: 'A', emoji: '🦇', soundKey: 'b-ae-t', scrambled: ['A', 'T', 'B']),
    PhonicsWord(word: 'HAT', family: '-at', vowel: 'A', emoji: '🎩', soundKey: 'h-ae-t', scrambled: ['T', 'H', 'A']),
    PhonicsWord(word: 'PAN', family: '-an', vowel: 'A', emoji: '🍳', soundKey: 'p-ae-n', scrambled: ['N', 'P', 'A']),
    PhonicsWord(word: 'FAN', family: '-an', vowel: 'A', emoji: '🪭', soundKey: 'f-ae-n', scrambled: ['A', 'F', 'N']),
    PhonicsWord(word: 'HEN', family: '-en', vowel: 'E', emoji: '🐔', soundKey: 'h-eh-n', scrambled: ['E', 'N', 'H']),
    PhonicsWord(word: 'PEN', family: '-en', vowel: 'E', emoji: '🖊️', soundKey: 'p-eh-n', scrambled: ['N', 'E', 'P']),
    PhonicsWord(word: 'NET', family: '-et', vowel: 'E', emoji: '🥅', soundKey: 'n-eh-t', scrambled: ['T', 'E', 'N']),
    PhonicsWord(word: 'PIG', family: '-ig', vowel: 'I', emoji: '🐷', soundKey: 'p-ih-g', scrambled: ['G', 'I', 'P']),
    PhonicsWord(word: 'PIN', family: '-in', vowel: 'I', emoji: '📌', soundKey: 'p-ih-n', scrambled: ['I', 'P', 'N']),
    PhonicsWord(word: 'DOG', family: '-og', vowel: 'O', emoji: '🐶', soundKey: 'd-aw-g', scrambled: ['O', 'D', 'G']),
    PhonicsWord(word: 'SUN', family: '-un', vowel: 'U', emoji: '☀️', soundKey: 's-ah-n', scrambled: ['U', 'N', 'S']),
    PhonicsWord(word: 'BUG', family: '-ug', vowel: 'U', emoji: '🐛', soundKey: 'b-ah-g', scrambled: ['G', 'B', 'U']),
    PhonicsWord(word: 'MUG', family: '-ug', vowel: 'U', emoji: '☕', soundKey: 'm-ah-g', scrambled: ['U', 'M', 'G']),
    PhonicsWord(word: 'CUP', family: '-up', vowel: 'U', emoji: '🥛', soundKey: 'k-ah-p', scrambled: ['P', 'C', 'U']),
  ];

  static const List<Map<String, dynamic>> rhymingPairs = [
    {'word1': 'CAT', 'emoji1': '🐱', 'word2': 'HAT', 'emoji2': '🎩'},
    {'word1': 'STAR', 'emoji1': '⭐', 'word2': 'CAR', 'emoji2': '🚗'},
    {'word1': 'SUN', 'emoji1': '☀️', 'word2': 'BUN', 'emoji2': '🥐'},
    {'word1': 'BEAR', 'emoji1': '🐻', 'word2': 'PEAR', 'emoji2': '🍐'},
    {'word1': 'FOX', 'emoji1': '🦊', 'word2': 'BOX', 'emoji2': '📦'},
    {'word1': 'PIG', 'emoji1': '🐷', 'word2': 'WIG', 'emoji2': '🦱'},
    {'word1': 'BEE', 'emoji1': '🐝', 'word2': 'TREE', 'emoji2': '🌳'},
  ];
}
