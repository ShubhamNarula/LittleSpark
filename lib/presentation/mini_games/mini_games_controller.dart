import 'package:get/get.dart';
import '../../services/progress_service.dart';

class MiniGameInfo {
  final String name;
  final String emoji;
  final String description;
  final int difficultyStars;
  final String gameId;
  final String category;

  MiniGameInfo({
    required this.name,
    required this.emoji,
    required this.description,
    required this.difficultyStars,
    required this.gameId,
    this.category = 'All',
  });
}

class MiniGamesController extends GetxController {
  final ProgressService _progress = ProgressService.to;

  RxInt get coins => _progress.coinsRx;
  RxInt get miniGamesPlayed => _progress.miniGamesPlayedRx;

  final List<MiniGameInfo> games = [
    MiniGameInfo(
      name: 'Listen & Choose',
      emoji: '🎧',
      description: 'Listen to the audio cue and tap the match!',
      difficultyStars: 1,
      gameId: 'listen_choose',
      category: 'Audio',
    ),
    MiniGameInfo(
      name: 'Pattern & Logic',
      emoji: '🧩',
      description: 'Solve sequence patterns and odd one out!',
      difficultyStars: 2,
      gameId: 'pattern_logic',
      category: 'Logic',
    ),
    MiniGameInfo(
      name: 'Bubble Pop ABCs',
      emoji: '🫧',
      description: 'Pop the right letter bubbles!',
      difficultyStars: 1,
      gameId: 'bubble_pop',
      category: 'Letters',
    ),
    MiniGameInfo(
      name: 'Memory Match',
      emoji: '🧠',
      description: 'Find matching emoji pairs!',
      difficultyStars: 2,
      gameId: 'memory_match',
      category: 'Memory',
    ),
    MiniGameInfo(
      name: 'Color Catcher',
      emoji: '🎨',
      description: 'Catch the right colored objects!',
      difficultyStars: 2,
      gameId: 'color_catcher',
      category: 'Colors',
    ),
    MiniGameInfo(
      name: 'Shape Builder',
      emoji: '🔷',
      description: 'Build shapes from pieces!',
      difficultyStars: 3,
      gameId: 'shape_builder',
      category: 'Shapes',
    ),
    MiniGameInfo(
      name: 'Treasure Hunt',
      emoji: '💰',
      description: 'Count the treasure items!',
      difficultyStars: 1,
      gameId: 'treasure_hunt',
      category: 'Math',
    ),
    MiniGameInfo(
      name: 'Word Scramble',
      emoji: '🔤',
      description: 'Unscramble the letters to spell!',
      difficultyStars: 3,
      gameId: 'word_scramble',
      category: 'Letters',
    ),
    MiniGameInfo(
      name: 'Math Wizard',
      emoji: '🪄',
      description: 'Solve magical math problems!',
      difficultyStars: 3,
      gameId: 'math_wizard',
      category: 'Math',
    ),
    MiniGameInfo(
      name: 'Daily Spin',
      emoji: '🎡',
      description: 'Spin for daily rewards!',
      difficultyStars: 1,
      gameId: 'spin_wheel',
      category: 'Rewards',
    ),
    MiniGameInfo(
      name: 'Pattern Match',
      emoji: '🎯',
      description: 'Match pairs and patterns!',
      difficultyStars: 2,
      gameId: 'pattern_match',
      category: 'Logic',
    ),
    MiniGameInfo(
      name: 'Shadow Match',
      emoji: '👤',
      description: 'Match black silhouettes to colorful friends!',
      difficultyStars: 1,
      gameId: 'shadow_match',
      category: 'Logic',
    ),
    MiniGameInfo(
      name: 'Odd One Out',
      emoji: '🔍',
      description: 'Spot the item that does not belong!',
      difficultyStars: 2,
      gameId: 'odd_one_out',
      category: 'Logic',
    ),
    MiniGameInfo(
      name: 'Missing Letter',
      emoji: '🔤',
      description: 'Fill in the gap in the alphabet sequence!',
      difficultyStars: 2,
      gameId: 'missing_letter',
      category: 'Letters',
    ),
    MiniGameInfo(
      name: 'Missing Number',
      emoji: '🔢',
      description: 'Find the missing number in order!',
      difficultyStars: 2,
      gameId: 'missing_number',
      category: 'Math',
    ),
    MiniGameInfo(
      name: 'Count & Tap',
      emoji: '👆',
      description: 'Tap the exact target number of times!',
      difficultyStars: 1,
      gameId: 'count_tap',
      category: 'Math',
    ),
    MiniGameInfo(
      name: 'Word Builder',
      emoji: '🧩',
      description: 'Spell cheerful words with letter tiles!',
      difficultyStars: 2,
      gameId: 'word_builder',
      category: 'Letters',
    ),
    MiniGameInfo(
      name: 'Rhyming Match',
      emoji: '🎵',
      description: 'Connect rhyming words and sounds!',
      difficultyStars: 2,
      gameId: 'rhyming_match',
      category: 'Audio',
    ),
    MiniGameInfo(
      name: 'Beginning Sound',
      emoji: '🗣️',
      description: 'Tap the letter for the first sound!',
      difficultyStars: 1,
      gameId: 'beginning_sound',
      category: 'Letters',
    ),
    MiniGameInfo(
      name: 'Number Line',
      emoji: '🐸',
      description: 'Hop the frog to target numbers on the line!',
      difficultyStars: 2,
      gameId: 'number_line',
      category: 'Math',
    ),
    MiniGameInfo(
      name: 'Addition Race',
      emoji: '🏎️',
      description: 'Solve addition sums to boost your race car!',
      difficultyStars: 2,
      gameId: 'addition_race',
      category: 'Math',
    ),
    MiniGameInfo(
      name: 'Subtraction Race',
      emoji: '🚀',
      description: 'Solve subtraction to blast your rocket!',
      difficultyStars: 2,
      gameId: 'subtraction_race',
      category: 'Math',
    ),
    MiniGameInfo(
      name: 'Sorting Game',
      emoji: '🧺',
      description: 'Sort items into the right category bins!',
      difficultyStars: 1,
      gameId: 'sorting_game',
      category: 'Logic',
    ),
    MiniGameInfo(
      name: 'Opposites Challenge',
      emoji: '↔️',
      description: 'Find the exact opposite for each word!',
      difficultyStars: 2,
      gameId: 'opposites_game',
      category: 'Logic',
    ),
    MiniGameInfo(
      name: 'Simon Says',
      emoji: '🔴',
      description: 'Repeat the blinking pattern sequence!',
      difficultyStars: 3,
      gameId: 'simon_says',
      category: 'Memory',
    ),
    MiniGameInfo(
      name: 'Find The Difference',
      emoji: '🔎',
      description: 'Spot what changed between two pictures!',
      difficultyStars: 2,
      gameId: 'difference_game',
      category: 'Logic',
    ),
    MiniGameInfo(
      name: 'Puppy Maze',
      emoji: '🐶',
      description: 'Guide the puppy through the maze to the bone!',
      difficultyStars: 2,
      gameId: 'maze_game',
      category: 'Logic',
    ),
    MiniGameInfo(
      name: 'Shopkeeper',
      emoji: '🛒',
      description: 'Spend your rupee budget on fruit items!',
      difficultyStars: 2,
      gameId: 'shopkeeper_game',
      category: 'Math',
    ),
    MiniGameInfo(
      name: 'Clock Game',
      emoji: '⏰',
      description: 'Read the analog clock and pick the digital time!',
      difficultyStars: 2,
      gameId: 'clock_game',
      category: 'Math',
    ),
    MiniGameInfo(
      name: 'Money Game',
      emoji: '🪙',
      description: 'Add rupee coins together to find the sum!',
      difficultyStars: 2,
      gameId: 'money_game',
      category: 'Math',
    ),
  ];

  int getHighScore(String gameId) {
    return _progress.gameHighScores[gameId] ?? 0;
  }
}
