import '../models/vocabulary_item_model.dart';

class VocabularyData {
  static const List<String> categories = [
    'Family',
    'Home',
    'School',
    'Food',
    'Animals',
    'Vehicles',
    'Nature',
    'Body Parts',
    'Clothes',
    'Toys',
    'Space',
    'Weather',
  ];

  static final List<VocabularyItem> items = [
    // Family
    VocabularyItem(
      word: 'Mother',
      category: 'Family',
      emoji: '👩',
      simpleSentence: 'Mom gives warm and loving hugs.',
      colorHex: 0xFFEC4899,
    ),
    VocabularyItem(
      word: 'Father',
      category: 'Family',
      emoji: '👨',
      simpleSentence: 'Dad reads funny bedtime stories.',
      colorHex: 0xFF3B82F6,
    ),
    VocabularyItem(
      word: 'Baby',
      category: 'Family',
      emoji: '👶',
      simpleSentence: 'The cute baby giggles with joy.',
      colorHex: 0xFFF59E0B,
    ),
    VocabularyItem(
      word: 'Grandma',
      category: 'Family',
      emoji: '👵',
      simpleSentence: 'Grandma bakes delicious sweet cookies.',
      colorHex: 0xFF10B981,
    ),

    // Home
    VocabularyItem(
      word: 'Bed',
      category: 'Home',
      emoji: '🛏️',
      simpleSentence: 'A soft cozy bed for peaceful dreams.',
      colorHex: 0xFF8B5CF6,
    ),
    VocabularyItem(
      word: 'Door',
      category: 'Home',
      emoji: '🚪',
      simpleSentence: 'Open the door to welcome friends.',
      colorHex: 0xFF6366F1,
    ),
    VocabularyItem(
      word: 'Window',
      category: 'Home',
      emoji: '🪟',
      simpleSentence: 'Sunshine shines through the big window.',
      colorHex: 0xFF06B6D4,
    ),
    VocabularyItem(
      word: 'Clock',
      category: 'Home',
      emoji: '⏰',
      simpleSentence: 'The clock ticks tick-tock all day long.',
      colorHex: 0xFFF43F5E,
    ),

    // School
    VocabularyItem(
      word: 'Book',
      category: 'School',
      emoji: '📚',
      simpleSentence: 'Books take us on magical story adventures.',
      colorHex: 0xFF3B82F6,
    ),
    VocabularyItem(
      word: 'Pencil',
      category: 'School',
      emoji: '✏️',
      simpleSentence: 'We write and draw with a sharp pencil.',
      colorHex: 0xFFF59E0B,
    ),
    VocabularyItem(
      word: 'Backpack',
      category: 'School',
      emoji: '🎒',
      simpleSentence: 'Pack your favorite books into the backpack.',
      colorHex: 0xFFEC4899,
    ),
    VocabularyItem(
      word: 'Crayons',
      category: 'School',
      emoji: '🖍️',
      simpleSentence: 'Color the rainbow with bright crayons.',
      colorHex: 0xFF10B981,
    ),

    // Food
    VocabularyItem(
      word: 'Milk',
      category: 'Food',
      emoji: '🥛',
      simpleSentence: 'Milk makes our bones strong and healthy.',
      colorHex: 0xFF06B6D4,
    ),
    VocabularyItem(
      word: 'Bread',
      category: 'Food',
      emoji: '🍞',
      simpleSentence: 'Warm toasted bread with sweet butter.',
      colorHex: 0xFFF59E0B,
    ),
    VocabularyItem(
      word: 'Apple',
      category: 'Food',
      emoji: '🍎',
      simpleSentence: 'An apple is a crispy red fruit.',
      colorHex: 0xFFEF4444,
    ),
    VocabularyItem(
      word: 'Carrot',
      category: 'Food',
      emoji: '🥕',
      simpleSentence: 'Crunchy orange carrots are good for eyes.',
      colorHex: 0xFFF97316,
    ),

    // Vehicles
    VocabularyItem(
      word: 'Car',
      category: 'Vehicles',
      emoji: '🚗',
      simpleSentence: 'The red car drives smoothly down the road.',
      funFact: 'Beep beep! Cars have four rubber wheels.',
      colorHex: 0xFFEF4444,
    ),
    VocabularyItem(
      word: 'Bus',
      category: 'Vehicles',
      emoji: '🚌',
      simpleSentence: 'The yellow bus carries students to school.',
      funFact: 'The wheels on the bus go round and round!',
      colorHex: 0xFFF59E0B,
    ),
    VocabularyItem(
      word: 'Train',
      category: 'Vehicles',
      emoji: '🚂',
      simpleSentence: 'The train chugs chugga-chugga on the track.',
      funFact: 'Choo choo! Trains can carry many passenger cars.',
      colorHex: 0xFF10B981,
    ),
    VocabularyItem(
      word: 'Airplane',
      category: 'Vehicles',
      emoji: '✈️',
      simpleSentence: 'The airplane soars high above the fluffy clouds.',
      funFact: 'Airplanes can fly across big blue oceans.',
      colorHex: 0xFF3B82F6,
    ),
    VocabularyItem(
      word: 'Boat',
      category: 'Vehicles',
      emoji: '⛵',
      simpleSentence: 'The sailboat glides gently on blue waves.',
      funFact: 'Boats float on water using buoyant force.',
      colorHex: 0xFF06B6D4,
    ),
    VocabularyItem(
      word: 'Rocket',
      category: 'Vehicles',
      emoji: '🚀',
      simpleSentence: 'The rocket blasts 3-2-1 into outer space!',
      funFact: 'Rockets travel faster than sound to reach orbit.',
      colorHex: 0xFF8B5CF6,
    ),

    // Body Parts
    VocabularyItem(
      word: 'Head',
      category: 'Body Parts',
      emoji: '👦',
      simpleSentence: 'Nod your head up and down to say yes.',
      colorHex: 0xFFEC4899,
    ),
    VocabularyItem(
      word: 'Eyes',
      category: 'Body Parts',
      emoji: '👀',
      simpleSentence: 'We see all the beautiful rainbow colors with our eyes.',
      colorHex: 0xFF3B82F6,
    ),
    VocabularyItem(
      word: 'Ears',
      category: 'Body Parts',
      emoji: '👂',
      simpleSentence: 'Our ears listen to sweet music and bird songs.',
      colorHex: 0xFFF59E0B,
    ),
    VocabularyItem(
      word: 'Nose',
      category: 'Body Parts',
      emoji: '👃',
      simpleSentence: 'Smell lovely flowers with your nose.',
      colorHex: 0xFF10B981,
    ),
    VocabularyItem(
      word: 'Mouth',
      category: 'Body Parts',
      emoji: '👄',
      simpleSentence: 'Smile wide and sing happy songs with your mouth.',
      colorHex: 0xFFEF4444,
    ),
    VocabularyItem(
      word: 'Hands',
      category: 'Body Parts',
      emoji: '✋',
      simpleSentence: 'Clap your hands together when you are happy!',
      colorHex: 0xFFF97316,
    ),
    VocabularyItem(
      word: 'Feet',
      category: 'Body Parts',
      emoji: '🦶',
      simpleSentence: 'Our feet help us walk, run and dance.',
      colorHex: 0xFF8B5CF6,
    ),

    // Space
    VocabularyItem(
      word: 'Sun',
      category: 'Space',
      emoji: '☀️',
      simpleSentence: 'The Sun gives warmth and golden light to Earth.',
      colorHex: 0xFFF59E0B,
    ),
    VocabularyItem(
      word: 'Earth',
      category: 'Space',
      emoji: '🌍',
      simpleSentence: 'Earth is our beautiful blue and green home planet.',
      colorHex: 0xFF10B981,
    ),
    VocabularyItem(
      word: 'Moon',
      category: 'Space',
      emoji: '🌙',
      simpleSentence: 'The glowing Moon shines in the night sky.',
      colorHex: 0xFF94A3B8,
    ),
    VocabularyItem(
      word: 'Saturn',
      category: 'Space',
      emoji: '🪐',
      simpleSentence: 'Saturn has stunning rings made of ice and dust.',
      colorHex: 0xFFD97706,
    ),

    // Weather
    VocabularyItem(
      word: 'Sunny',
      category: 'Weather',
      emoji: '☀️',
      simpleSentence: 'A bright sunny day is perfect for playing outside.',
      colorHex: 0xFFF59E0B,
    ),
    VocabularyItem(
      word: 'Rainy',
      category: 'Weather',
      emoji: '🌧️',
      simpleSentence: 'Raindrops water the green trees and flowers.',
      colorHex: 0xFF06B6D4,
    ),
    VocabularyItem(
      word: 'Rainbow',
      category: 'Weather',
      emoji: '🌈',
      simpleSentence: 'A magical rainbow shines after rainy showers.',
      colorHex: 0xFFEC4899,
    ),
    VocabularyItem(
      word: 'Snowy',
      category: 'Weather',
      emoji: '❄️',
      simpleSentence: 'Soft white snowflakes fall in winter.',
      colorHex: 0xFF38BDF8,
    ),
  ];

  static List<VocabularyItem> getByCategory(String category) {
    return items.where((i) => i.category == category).toList();
  }
}
