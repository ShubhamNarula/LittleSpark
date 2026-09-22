class OppositePair {
  final String word1;
  final String emoji1;
  final String word2;
  final String emoji2;
  final String example1;
  final String example2;

  const OppositePair({
    required this.word1,
    required this.emoji1,
    required this.word2,
    required this.emoji2,
    required this.example1,
    required this.example2,
  });
}

class OppositesData {
  static const List<OppositePair> pairs = [
    OppositePair(
      word1: 'Big',
      emoji1: '🐘',
      word2: 'Small',
      emoji2: '🐜',
      example1: 'An elephant is huge and big!',
      example2: 'A tiny ant is very small!',
    ),
    OppositePair(
      word1: 'Hot',
      emoji1: '☀️',
      word2: 'Cold',
      emoji2: '🍦',
      example1: 'The afternoon sun is hot!',
      example2: 'Ice cream is sweet and cold!',
    ),
    OppositePair(
      word1: 'Up',
      emoji1: '🎈',
      word2: 'Down',
      emoji2: '⚓',
      example1: 'The balloon flies up in the sky!',
      example2: 'The anchor sinks down in the sea!',
    ),
    OppositePair(
      word1: 'Fast',
      emoji1: '🐆',
      word2: 'Slow',
      emoji2: '🐢',
      example1: 'A cheetah runs super fast!',
      example2: 'A turtle crawls nice and slow!',
    ),
    OppositePair(
      word1: 'Happy',
      emoji1: '😄',
      word2: 'Sad',
      emoji2: '😢',
      example1: 'Smiling because today is awesome!',
      example2: 'Cheer up with a big warm hug!',
    ),
    OppositePair(
      word1: 'Day',
      emoji1: '🌞',
      word2: 'Night',
      emoji2: '🌙',
      example1: 'The sun shines bright in the day!',
      example2: 'Stars twinkle quietly at night!',
    ),
    OppositePair(
      word1: 'Open',
      emoji1: '📖',
      word2: 'Close',
      emoji2: '📕',
      example1: 'Open the book to read stories!',
      example2: 'Close the door when leaving!',
    ),
    OppositePair(
      word1: 'Full',
      emoji1: '🥛',
      word2: 'Empty',
      emoji2: '🫙',
      example1: 'A glass full of fresh milk!',
      example2: 'An empty jar ready to be filled!',
    ),
    OppositePair(
      word1: 'Light',
      emoji1: '💡',
      word2: 'Dark',
      emoji2: '🌑',
      example1: 'Turn on the lamp for bright light!',
      example2: 'Dark room when sleeping at bedtime!',
    ),
    OppositePair(
      word1: 'Old',
      emoji1: '👴',
      word2: 'Young',
      emoji2: '👶',
      example1: 'Wise grandpa with silver hair!',
      example2: 'Cute little baby taking first steps!',
    ),
    OppositePair(
      word1: 'Near',
      emoji1: '🏠',
      word2: 'Far',
      emoji2: '🛸',
      example1: 'My friend lives near my house!',
      example2: 'The spaceship is far in the galaxy!',
    ),
    OppositePair(
      word1: 'Tall',
      emoji1: '🦒',
      word2: 'Short',
      emoji2: '🦔',
      example1: 'A giraffe is tall with a long neck!',
      example2: 'A little hedgehog is short and spiky!',
    ),
  ];
}
