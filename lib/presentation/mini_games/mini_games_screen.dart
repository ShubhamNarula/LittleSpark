import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../shared/widgets/gradient_app_bar.dart';
import '../shared/widgets/bouncy_button.dart';
import '../../core/utils/haptic_util.dart';
import 'mini_games_controller.dart';
import 'games/listen_choose_game.dart';
import 'games/pattern_logic_game.dart';
import 'games/bubble_pop_game.dart';
import 'games/memory_match_game.dart';
import 'games/color_catcher_game.dart';
import 'games/shape_builder_game.dart';
import 'games/treasure_hunt_game.dart';
import 'games/word_scramble_game.dart';
import 'games/math_wizard_game.dart';
import 'games/spin_wheel_game.dart';
import 'games/pattern_match_game.dart';
import 'games/shadow_match_game.dart';
import 'games/odd_one_out_game.dart';
import 'games/missing_letter_game.dart';
import 'games/missing_number_game.dart';
import 'games/count_tap_game.dart';
import '../word_builder/word_builder_screen.dart';
import 'games/rhyming_match_game.dart';
import 'games/beginning_sound_game.dart';
import 'games/number_line_game.dart';
import 'games/addition_race_game.dart';
import 'games/subtraction_race_game.dart';
import 'games/sorting_game.dart';
import 'games/opposites_game.dart';
import 'games/simon_says_game.dart';
import 'games/difference_game.dart';
import 'games/maze_game.dart';
import 'games/shopkeeper_game.dart';
import 'games/clock_game.dart';
import 'games/money_game.dart';

class MiniGamesScreen extends GetView<MiniGamesController> {
  const MiniGamesScreen({Key? key}) : super(key: key);

  @override
  MiniGamesController get controller => Get.isRegistered<MiniGamesController>()
      ? Get.find<MiniGamesController>()
      : Get.put(MiniGamesController());

  static const List<Color> _accentColors = [
    Color(0xFF8B5CF6), // Purple
    Color(0xFF06B6D4), // Cyan
    Color(0xFFF97316), // Orange
    Color(0xFF10B981), // Emerald
    Color(0xFFEC4899), // Pink
    Color(0xFF3B82F6), // Blue
    Color(0xFFF59E0B), // Amber
    Color(0xFF6366F1), // Indigo
    Color(0xFF14B8A6), // Teal
    Color(0xFFE11D48), // Rose
  ];

  void _launchGame(String gameId) {
    HapticUtil.medium();
    Widget gameScreen;
    switch (gameId) {
      case 'listen_choose':
        gameScreen = const ListenChooseGame();
        break;
      case 'pattern_logic':
        gameScreen = const PatternLogicGame();
        break;
      case 'bubble_pop':
        gameScreen = const BubblePopGame();
        break;
      case 'memory_match':
        gameScreen = const MemoryMatchGame();
        break;
      case 'color_catcher':
        gameScreen = const ColorCatcherGame();
        break;
      case 'shape_builder':
        gameScreen = const ShapeBuilderGame();
        break;
      case 'treasure_hunt':
        gameScreen = const TreasureHuntGame();
        break;
      case 'word_scramble':
        gameScreen = const WordScrambleGame();
        break;
      case 'math_wizard':
        gameScreen = const MathWizardGame();
        break;
      case 'spin_wheel':
        gameScreen = const SpinWheelGame();
        break;
      case 'pattern_match':
        gameScreen = const PatternMatchGame();
        break;
      case 'shadow_match':
        gameScreen = const ShadowMatchGame();
        break;
      case 'odd_one_out':
        gameScreen = const OddOneOutGame();
        break;
      case 'missing_letter':
        gameScreen = const MissingLetterGame();
        break;
      case 'missing_number':
        gameScreen = const MissingNumberGame();
        break;
      case 'count_tap':
        gameScreen = const CountTapGame();
        break;
      case 'word_builder':
        gameScreen = const WordBuilderScreen();
        break;
      case 'rhyming_match':
        gameScreen = const RhymingMatchGame();
        break;
      case 'beginning_sound':
        gameScreen = const BeginningSoundGame();
        break;
      case 'number_line':
        gameScreen = const NumberLineGame();
        break;
      case 'addition_race':
        gameScreen = const AdditionRaceGame();
        break;
      case 'subtraction_race':
        gameScreen = const SubtractionRaceGame();
        break;
      case 'sorting_game':
        gameScreen = const SortingGame();
        break;
      case 'opposites_game':
        gameScreen = const OppositesGame();
        break;
      case 'simon_says':
        gameScreen = const SimonSaysGame();
        break;
      case 'difference_game':
        gameScreen = const DifferenceGame();
        break;
      case 'maze_game':
        gameScreen = const MazeGame();
        break;
      case 'shopkeeper_game':
        gameScreen = const ShopkeeperGame();
        break;
      case 'clock_game':
        gameScreen = const ClockGame();
        break;
      case 'money_game':
        gameScreen = const MoneyGame();
        break;
      default:
        return;
    }
    Get.to(() => gameScreen, transition: Transition.zoom);
  }

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<MiniGamesController>()) {
      Get.put(MiniGamesController());
    }
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  if (Navigator.canPop(context)) ...[
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
                      onPressed: () => Get.back(),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.purplePrimary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text("🎮", style: TextStyle(fontSize: 28)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Play & Learn Arena",
                          style: AppTextStyles.displaySmall.copyWith(
                            color: AppColors.purplePrimary,
                            fontSize: 22,
                          ),
                        ),
                        Text(
                          "Mini games for phonics, logic, math & fun!",
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Stats bar
            Obx(() => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                  decoration: BoxDecoration(
                    color: AppColors.bgMid,
                    borderRadius: BorderRadius.circular(16.0),
                    border: Border.all(color: AppColors.borderLight, width: 1.2),
                    boxShadow: const [
                      BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatBadge("🎮", "${controller.miniGamesPlayed.value}", "Games Played"),
                      Container(height: 24, width: 1, color: AppColors.borderLight),
                      _buildStatBadge("🪙", "${controller.coins.value}", "Coins Earned"),
                    ],
                  ),
                )),

            // Game Cards List
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.only(
                  left: 16.0,
                  right: 16.0,
                  top: 8.0,
                  bottom: 24.0 + (MediaQuery.of(context).padding.bottom > 0 ? MediaQuery.of(context).padding.bottom : 0.0),
                ),
                physics: const BouncingScrollPhysics(),
                itemCount: controller.games.length,
                itemBuilder: (ctx, i) {
                  final game = controller.games[i];
                  final accent = _accentColors[i % _accentColors.length];
                  final highScore = controller.getHighScore(game.gameId);

                  return _buildGameCard(game, accent, highScore)
                      .animate(delay: Duration(milliseconds: i * 40))
                      .slideX(begin: 0.1, end: 0.0, duration: const Duration(milliseconds: 250), curve: Curves.easeOutCubic)
                      .fadeIn(duration: const Duration(milliseconds: 250));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBadge(String icon, String value, String label) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 18.0)),
            const SizedBox(width: 6.0),
            Text(
              value,
              style: AppTextStyles.bodyMediumBold.copyWith(
                color: AppColors.purplePrimary,
                fontSize: 16.0,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2.0),
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
            fontSize: 12.0,
          ),
        ),
      ],
    );
  }

  Widget _buildGameCard(MiniGameInfo game, Color accentColor, int highScore) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      child: BouncyButton(
        onTap: () => _launchGame(game.gameId),
        child: Container(
          padding: const EdgeInsets.all(14.0),
          decoration: BoxDecoration(
            color: AppColors.bgMid,
            borderRadius: BorderRadius.circular(20.0),
            border: Border.all(color: AppColors.borderLight, width: 1.2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x06000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 58.0,
                height: 58.0,
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(color: accentColor.withOpacity(0.25), width: 1),
                ),
                child: Center(
                  child: Text(
                    game.emoji,
                    style: const TextStyle(fontSize: 30.0),
                  ),
                ),
              ),
              const SizedBox(width: 14.0),

              // Game info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game.name,
                      style: AppTextStyles.bodyLargeBold.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 16.0,
                      ),
                    ),
                    const SizedBox(height: 3.0),
                    Text(
                      game.description,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6.0),
                    Row(
                      children: [
                        ...List.generate(3, (si) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 2.0),
                            child: Icon(
                              si < game.difficultyStars ? Icons.star_rounded : Icons.star_outline_rounded,
                              size: 15.0,
                              color: si < game.difficultyStars ? AppColors.gold : const Color(0xFFCBD5E1),
                            ),
                          );
                        }),
                        const Spacer(),
                        if (highScore > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: accentColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              "Best: $highScore",
                              style: AppTextStyles.bodySmall.copyWith(
                                color: accentColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 11.0,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),

              Container(
                width: 38.0,
                height: 38.0,
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: accentColor,
                  size: 24.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
