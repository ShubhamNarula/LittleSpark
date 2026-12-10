import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/ad_service.dart';
import '../../../services/audio_service.dart';
import '../../../services/progress_service.dart';
import '../../shared/widgets/ad_banner_widget.dart';
import '../../mini_games/games/bubble_pop_game.dart';
import '../../mini_games/games/color_catcher_game.dart';
import '../../mini_games/games/math_wizard_game.dart';
import '../../mini_games/games/memory_match_game.dart';
import '../../mini_games/games/shape_builder_game.dart';
import '../../mini_games/games/spin_wheel_game.dart';
import '../../mini_games/games/treasure_hunt_game.dart';
import '../../mini_games/games/word_scramble_game.dart';
import '../home_controller.dart';

class _GameItem {
  final String title;
  final String subtitle;
  final String emoji;
  final Color pastelBg;
  final Color accent;
  final String tag;
  final List<String> ageGroups;
  final VoidCallback onOpen;

  const _GameItem({
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.pastelBg,
    required this.accent,
    required this.tag,
    required this.ageGroups,
    required this.onOpen,
  });
}

class GamesTabView extends StatelessWidget {
  final HomeController controller;
  const GamesTabView({super.key, required this.controller});

  void _launchRoute(String route) {
    HapticUtil.light();
    AudioService.to.playTap();
    AdService.to.beginActivity();
    Get.toNamed(route);
  }

  void _launchScreen(Widget screen) {
    HapticUtil.light();
    AudioService.to.playTap();
    AdService.to.beginActivity();
    Get.to(() => screen);
  }

  List<_GameItem> get _games => [
        _GameItem(
          title: "Surprise Eggs",
          subtitle: "Crack 6 eggs for toys & stickers",
          emoji: "🥚",
          pastelBg: AppColors.pastelYellow,
          accent: const Color(0xFFD97706),
          tag: "POPULAR",
          ageGroups: const ['toddler', 'preschool', 'explorer'],
          onOpen: () => _launchRoute(AppRoutes.surpriseEggs),
        ),
        _GameItem(
          title: "Balloon Pop",
          subtitle: "Free-Pop, ABC, 1-20 & Colors",
          emoji: "🎈",
          pastelBg: AppColors.pastelRose,
          accent: const Color(0xFFDB2777),
          tag: "TODDLER",
          ageGroups: const ['toddler', 'preschool'],
          onOpen: () => _launchScreen(const BubblePopGame()),
        ),
        _GameItem(
          title: "Shadow Match",
          subtitle: "Match animals & space shadows",
          emoji: "🔍",
          pastelBg: AppColors.pastelMint,
          accent: const Color(0xFF059669),
          tag: "BIMI BOO",
          ageGroups: const ['toddler', 'preschool'],
          onOpen: () => _launchRoute(AppRoutes.shadowMatch),
        ),
        _GameItem(
          title: "Sorting Mania",
          subtitle: "Sort by Colors, Sizes & Groups",
          emoji: "📦",
          pastelBg: AppColors.pastelSky,
          accent: const Color(0xFF0284C7),
          tag: "BIMI BOO",
          ageGroups: const ['toddler', 'preschool', 'explorer'],
          onOpen: () => _launchRoute(AppRoutes.sortingMania),
        ),
        _GameItem(
          title: "Shape Builder",
          subtitle: "Assemble Rockets, Houses & Bots",
          emoji: "🔷",
          pastelBg: AppColors.pastelPeach,
          accent: const Color(0xFFEA580C),
          tag: "PUZZLE",
          ageGroups: const ['toddler', 'preschool'],
          onOpen: () => _launchScreen(const ShapeBuilderGame()),
        ),
        _GameItem(
          title: "Music Studio",
          subtitle: "Xylophone, songs & animal band",
          emoji: "🎹",
          pastelBg: AppColors.pastelLavender,
          accent: const Color(0xFF7C3AED),
          tag: "MUSIC",
          ageGroups: const ['toddler', 'preschool', 'explorer'],
          onOpen: () => _launchRoute(AppRoutes.musicStudio),
        ),
        _GameItem(
          title: "Pattern & Logic",
          subtitle: "Odd one out & pattern trains",
          emoji: "🧩",
          pastelBg: AppColors.pastelMint,
          accent: const Color(0xFF0D9488),
          tag: "BRAIN",
          ageGroups: const ['preschool', 'explorer'],
          onOpen: () => _launchRoute(AppRoutes.patternLogic),
        ),
        _GameItem(
          title: "Memory Match",
          subtitle: "Flip cards & match fun pairs",
          emoji: "🃏",
          pastelBg: AppColors.pastelSky,
          accent: const Color(0xFF2563EB),
          tag: "FOCUS",
          ageGroups: const ['preschool', 'explorer'],
          onOpen: () => _launchScreen(const MemoryMatchGame()),
        ),
        _GameItem(
          title: "Color Catcher",
          subtitle: "Catch falling rainbow colors",
          emoji: "🌈",
          pastelBg: AppColors.pastelRose,
          accent: const Color(0xFFE11D48),
          tag: "ARCADE",
          ageGroups: const ['toddler', 'preschool'],
          onOpen: () => _launchScreen(const ColorCatcherGame()),
        ),
        _GameItem(
          title: "Math Wizard",
          subtitle: "Fun addition & speed sums",
          emoji: "🧙‍♂️",
          pastelBg: AppColors.pastelLavender,
          accent: const Color(0xFF6D28D9),
          tag: "5–8 YRS",
          ageGroups: const ['explorer'],
          onOpen: () => _launchScreen(const MathWizardGame()),
        ),
        _GameItem(
          title: "Word Scramble",
          subtitle: "Unscramble letters into words",
          emoji: "🔠",
          pastelBg: AppColors.pastelYellow,
          accent: const Color(0xFFCA8A04),
          tag: "SPELLING",
          ageGroups: const ['explorer'],
          onOpen: () => _launchScreen(const WordScrambleGame()),
        ),
        _GameItem(
          title: "Treasure Hunt",
          subtitle: "Find hidden clues & pirate gold",
          emoji: "🏴‍☠️",
          pastelBg: AppColors.pastelPeach,
          accent: const Color(0xFFC2410C),
          tag: "QUEST",
          ageGroups: const ['preschool', 'explorer'],
          onOpen: () => _launchScreen(const TreasureHuntGame()),
        ),
        _GameItem(
          title: "Listen & Choose",
          subtitle: "Audio ear training challenge",
          emoji: "🔊",
          pastelBg: AppColors.pastelSky,
          accent: const Color(0xFF0369A1),
          tag: "AUDIO",
          ageGroups: const ['toddler', 'preschool', 'explorer'],
          onOpen: () => _launchRoute(AppRoutes.listenChoose),
        ),
        _GameItem(
          title: "Spin & Win",
          subtitle: "Spin wheel for fun surprises",
          emoji: "🎡",
          pastelBg: AppColors.pastelYellow,
          accent: const Color(0xFFD97706),
          tag: "BONUS",
          ageGroups: const ['toddler', 'preschool', 'explorer'],
          onOpen: () => _launchScreen(const SpinWheelGame()),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Arcade & Games 🎮",
                          maxLines: 1,
                          style: TextStyle(
                            fontFamily: 'FredokaOne',
                            fontSize: 28,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Obx(() => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: AppColors.softShadow,
                          ),
                          child: Text(
                            "🕹️ ${ProgressService.to.miniGamesPlayedRx.value} Played",
                            style: const TextStyle(
                              fontFamily: 'FredokaOne',
                              fontSize: 12,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        )),
                  ],
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Obx(() {
            final age = ProgressService.to.selectedAgeGroupRx.value;
            final list = age == 'all'
                ? _games
                : _games.where((g) => g.ageGroups.contains(age)).toList();

            return GridView.builder(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.90,
              ),
              itemCount: list.length,
              itemBuilder: (context, index) => _buildGameCard(list[index]),
            );
          }),
        ),

        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: AdBannerWidget(),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 110)),
      ],
    );
  }

  Widget _buildGameCard(_GameItem game) {
    return GestureDetector(
      onTap: game.onOpen,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: AppColors.clayShadow,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: game.pastelBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  game.tag,
                  style: TextStyle(
                    fontFamily: 'FredokaOne',
                    fontSize: 9,
                    color: game.accent,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: game.pastelBg,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(game.emoji, style: const TextStyle(fontSize: 30)),
            ),
            const SizedBox(height: 8),
            Text(
              game.title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'FredokaOne',
                fontSize: 15,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              game.subtitle,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w700,
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
