import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../shared/widgets/gradient_app_bar.dart';
import '../shared/widgets/bouncy_button.dart';
import '../shared/widgets/ad_banner_widget.dart';
import '../../core/utils/haptic_util.dart';
import '../../services/ad_service.dart';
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

class MiniGamesScreen extends GetView<MiniGamesController> {
  const MiniGamesScreen({Key? key}) : super(key: key);

  static const List<List<Color>> _cardGradients = [
    [Color(0xFF8B5CF6), Color(0xFFEC4899)],
    [Color(0xFF3B82F6), Color(0xFF10B981)],
    [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
    [Color(0xFF4ECDC4), Color(0xFF44A08D)],
    [Color(0xFFC084FC), Color(0xFF818CF8)],
    [Color(0xFF60A5FA), Color(0xFF3B82F6)],
    [Color(0xFFFFD700), Color(0xFFF59E0B)],
    [Color(0xFFF472B6), Color(0xFFEC4899)],
  ];

  void _launchGame(String gameId) async {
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
      default:
        return;
    }
    await Get.to(() => gameScreen, transition: Transition.zoom);
    if (Get.isRegistered<AdService>()) {
      AdService.to.showInterstitialAd();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Column(
        children: [
          // App Bar
          GradientAppBar(
            title: "Mini Games 🎮",
            gradient: AppColors.miniGamesGradient,
          ),

          // Stats bar
          Obx(() => Container(
                margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatBadge("🎮", "${controller.miniGamesPlayed.value}", "Played"),
                    _buildStatBadge("🪙", "${controller.coins.value}", "Coins"),
                  ],
                ),
              )),

          // Game Cards List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(
                left: 16.0,
                right: 16.0,
                top: 8.0,
                bottom: 12.0,
              ),
              physics: const BouncingScrollPhysics(),
              itemCount: controller.games.length,
              itemBuilder: (ctx, i) {
                final game = controller.games[i];
                final gradient = _cardGradients[i % _cardGradients.length];
                final highScore = controller.getHighScore(game.gameId);

                return _buildGameCard(game, gradient, highScore)
                    .animate(delay: Duration(milliseconds: i * 60))
                    .slideX(begin: 0.2, end: 0.0, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic)
                    .fadeIn(duration: const Duration(milliseconds: 300));
              },
            ),
          ),

          // AdMob Banner
          const SafeArea(
            top: false,
            child: AdBannerWidget(
              margin: EdgeInsets.only(bottom: 4.0, top: 2.0),
            ),
          ),
        ],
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
                color: AppColors.gold,
                fontSize: 16.0,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2.0),
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: Colors.white38,
            fontSize: 12.0,
          ),
        ),
      ],
    );
  }

  Widget _buildGameCard(MiniGameInfo game, List<Color> gradient, int highScore) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14.0),
      child: BouncyButton(
        onTap: () => _launchGame(game.gameId),
        child: Container(
          padding: const EdgeInsets.all(18.0),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24.0),
            boxShadow: [
              BoxShadow(
                color: gradient[0].withOpacity(0.35),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 70.0,
                height: 70.0,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20.0),
                ),
                child: Center(
                  child: Text(
                    game.emoji,
                    style: const TextStyle(fontSize: 38.0),
                  ),
                ),
              ),
              const SizedBox(width: 16.0),

              // Game info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game.name,
                      style: AppTextStyles.bodyLargeBold.copyWith(
                        color: Colors.white,
                        fontSize: 18.0,
                      ),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      game.description,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 13.0,
                      ),
                    ),
                    const SizedBox(height: 6.0),
                    Row(
                      children: [
                        ...List.generate(3, (si) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 2.0),
                            child: Icon(
                              si < game.difficultyStars ? Icons.star_rounded : Icons.star_outline_rounded,
                              size: 16.0,
                              color: si < game.difficultyStars ? AppColors.gold : Colors.white38,
                            ),
                          );
                        }),
                        const Spacer(),
                        if (highScore > 0)
                          Text(
                            "Best: $highScore",
                            style: AppTextStyles.bodySmall.copyWith(
                              color: Colors.white70,
                              fontSize: 12.0,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              Container(
                width: 42.0,
                height: 42.0,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 28.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
