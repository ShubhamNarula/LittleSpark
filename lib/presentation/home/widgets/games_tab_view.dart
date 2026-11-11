import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/ad_service.dart';
import '../../../services/audio_service.dart';
import '../../shared/widgets/bouncy_tap_widget.dart';
import '../../mini_games/games/listen_choose_game.dart';
import '../../mini_games/games/pattern_logic_game.dart';
import '../../mini_games/games/bubble_pop_game.dart';
import '../../mini_games/games/memory_match_game.dart';
import '../../mini_games/games/color_catcher_game.dart';
import '../../mini_games/games/shape_builder_game.dart';
import '../../mini_games/games/treasure_hunt_game.dart';
import '../../mini_games/games/word_scramble_game.dart';
import '../../mini_games/games/math_wizard_game.dart';
import '../../mini_games/games/spin_wheel_game.dart';
import '../home_controller.dart';

class GamesTabView extends StatelessWidget {
  final HomeController controller;

  const GamesTabView({super.key, required this.controller});

  void _launchGame(String gameId) async {
    HapticUtil.medium();
    AudioService.to.playTap();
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
    final games = [
      {
        'id': 'bubble_pop',
        'title': 'Bubble Pop 🫧',
        'desc': 'Pop letters & numbers in the air',
        'emoji': '🫧',
        'bg': AppColors.pastelSky,
      },
      {
        'id': 'listen_choose',
        'title': 'Listen & Choose 🎧',
        'desc': 'Listen to word sounds and pick the match',
        'emoji': '🎧',
        'bg': AppColors.pastelLavender,
      },
      {
        'id': 'pattern_logic',
        'title': 'Pattern Logic 🧩',
        'desc': 'Complete fun logic patterns & puzzles',
        'emoji': '🧩',
        'bg': AppColors.pastelPeach,
      },
      {
        'id': 'memory_match',
        'title': 'Memory Match 🃏',
        'desc': 'Flip and match pairs of cards',
        'emoji': '🃏',
        'bg': AppColors.pastelMint,
      },
      {
        'id': 'math_wizard',
        'title': 'Math Wizard 🧙',
        'desc': 'Cast math spells and solve puzzles',
        'emoji': '🧙',
        'bg': AppColors.pastelYellow,
      },
      {
        'id': 'spin_wheel',
        'title': 'Spin & Win 🎡',
        'desc': 'Spin the magical lucky reward wheel',
        'emoji': '🎡',
        'bg': AppColors.pastelRose,
      },
      {
        'id': 'color_catcher',
        'title': 'Color Catcher 🎨',
        'desc': 'Catch falling colored stars in buckets',
        'emoji': '🎨',
        'bg': AppColors.pastelSky,
      },
      {
        'id': 'shape_builder',
        'title': 'Shape Builder 📐',
        'desc': 'Connect dots and assemble 2D shapes',
        'emoji': '📐',
        'bg': AppColors.pastelMint,
      },
      {
        'id': 'treasure_hunt',
        'title': 'Treasure Hunt 🏴‍☠️',
        'desc': 'Follow clues to uncover secret chests',
        'emoji': '🏴‍☠️',
        'bg': AppColors.pastelPeach,
      },
      {
        'id': 'word_scramble',
        'title': 'Word Scramble 🔠',
        'desc': 'Unscramble letters to spell secret words',
        'emoji': '🔠',
        'bg': AppColors.pastelLavender,
      },
    ];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Top Bar ──────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  HapticUtil.light();
                  controller.changeTab(0);
                },
                child: Container(
                  width: 44.0,
                  height: 44.0,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14.0),
                    border: Border.all(color: AppColors.cardBorder, width: 1.0),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0A000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: AppColors.textPrimary,
                    size: 20.0,
                  ),
                ),
              ),
              Text(
                "Mini Games Arcade 🎮",
                style: AppTextStyles.headingMedium.copyWith(
                  fontSize: 20.0,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 44.0),
            ],
          ),
          const SizedBox(height: 12.0),

          // ── Adventure Banner ─────────────────────────────────────
          GestureDetector(
            onTap: () {
              HapticUtil.medium();
              Get.toNamed(AppRoutes.learningAdventure);
            },
            child: Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: AppColors.purpleGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22.0),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x337C5CFC),
                    blurRadius: 14,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Text("🗺️", style: TextStyle(fontSize: 34.0)),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Learning Adventure RPG 🏰",
                          style: TextStyle(
                            fontFamily: 'FredokaOne',
                            fontSize: 16.0,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2.0),
                        Text(
                          "Travel across magical worlds & boss stages!",
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 12.0,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withOpacity(0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: Colors.white,
                    size: 18.0,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16.0),

          // ── Games Grid ───────────────────────────────────────────
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: games.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10.0),
            itemBuilder: (context, i) {
              final g = games[i];
              final id = g['id'] as String;
              final title = g['title'] as String;
              final desc = g['desc'] as String;
              final emoji = g['emoji'] as String;
              final bg = g['bg'] as Color;

              return BouncyTapWidget(
                onTap: () => _launchGame(id),
                child: Container(
                  padding: const EdgeInsets.all(12.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22.0),
                    border: Border.all(color: AppColors.cardBorder, width: 1.0),
                    boxShadow: AppColors.clayShadow,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 52.0,
                        height: 52.0,
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                        child: Center(
                          child: Text(emoji, style: const TextStyle(fontSize: 26.0))
                              .animate(onPlay: (c) => c.repeat(reverse: true))
                              .scale(
                                begin: const Offset(0.92, 0.92),
                                end: const Offset(1.08, 1.08),
                                duration: (1200 + (i % 3) * 200).ms,
                                curve: Curves.easeInOut,
                              ),
                        ),
                      ),
                      const SizedBox(width: 14.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                fontFamily: 'FredokaOne',
                                fontSize: 15.0,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2.0),
                            Text(
                              desc,
                              style: const TextStyle(
                                fontFamily: 'Nunito',
                                fontSize: 12.0,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Container(
                        width: 36.0,
                        height: 36.0,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 22.0,
                        ),
                      ),
                    ],
                  ),
                ),
              )
                  .animate()
                  .fadeIn(delay: (i * 60).ms, duration: 320.ms)
                  .slideX(begin: 0.1, curve: Curves.easeOutBack);
            },
          ),
          const SizedBox(height: 16.0),
        ],
      ),
    );
  }
}
