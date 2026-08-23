import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/haptic_util.dart';
import '../../services/progress_service.dart';
import '../../services/skill_mastery_service.dart';
import '../shared/widgets/gradient_app_bar.dart';

class MapZone {
  final String title;
  final String description;
  final String emoji;
  final String route;
  final List<Color> colors;
  final double Function() getProgress;

  const MapZone({
    required this.title,
    required this.description,
    required this.emoji,
    required this.route,
    required this.colors,
    required this.getProgress,
  });
}

class LearningMapScreen extends StatelessWidget {
  const LearningMapScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final progress = ProgressService.to;

    final zones = [
      MapZone(
        title: "🔤 Alphabet Garden",
        description: "Explore 26 phonics letters & tracing!",
        emoji: "🔤",
        route: AppRoutes.alphabet,
        colors: AppColors.alphabetGradient,
        getProgress: () => progress.visitedLetters.length / 26.0,
      ),
      MapZone(
        title: "🔢 Number Valley",
        description: "Count 1 to 100 & early math puzzles!",
        emoji: "🔢",
        route: AppRoutes.numbers,
        colors: AppColors.numbersGradient,
        getProgress: () => progress.visitedNumbers.length / 100.0,
      ),
      MapZone(
        title: "🎨 Color & Shape Forest",
        description: "Discover 12 rainbow colors & shapes!",
        emoji: "🎨",
        route: AppRoutes.colorsShapes,
        colors: AppColors.colorsShapesGradient,
        getProgress: () => (progress.visitedColors.length + progress.visitedShapes.length) / 22.0,
      ),
      MapZone(
        title: "🐾 Animal Kingdom Park",
        description: "Listen to 24 wild animal sounds & facts!",
        emoji: "🐾",
        route: AppRoutes.animals,
        colors: AppColors.animalsGradient,
        getProgress: () => progress.visitedAnimals.length / 24.0,
      ),
      MapZone(
        title: "🧠 Logic & Mini-Game Island",
        description: "Play pattern puzzles, memory match & listen games!",
        emoji: "🎮",
        route: AppRoutes.miniGames,
        colors: AppColors.miniGamesGradient,
        getProgress: () => progress.miniGamesPlayed / 20.0,
      ),
      MapZone(
        title: "🪐 Space Explorer Zone",
        description: "Fly across the Solar System planets!",
        emoji: "🚀",
        route: '/space-explorer',
        colors: const [Color(0xFF312E81), Color(0xFF8B5CF6)],
        getProgress: () => 0.7,
      ),
      MapZone(
        title: "📚 Story Haven",
        description: "Read fun interactive talking storybooks!",
        emoji: "📖",
        route: '/story-haven',
        colors: const [Color(0xFF059669), Color(0xFF10B981)],
        getProgress: () => (progress.visitedRhymes.length / 10.0).clamp(0.0, 1.0),
      ),
      MapZone(
        title: "🗣️ First Words Town",
        description: "Learn essential words across 12 categories!",
        emoji: "🏡",
        route: '/first-words',
        colors: const [Color(0xFFEC4899), Color(0xFF8B5CF6)],
        getProgress: () => (progress.voicePracticeCount / 10.0).clamp(0.0, 1.0),
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Column(
        children: [
          GradientAppBar(
            title: "Learning Adventure Map 🗺️",
            gradient: const [Color(0xFF8B5CF6), Color(0xFF3B82F6)],
            showLeading: true,
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
              physics: const BouncingScrollPhysics(),
              itemCount: zones.length,
              itemBuilder: (context, index) {
                final zone = zones[index];
                final zoneProgress = zone.getProgress().clamp(0.0, 1.0);
                final isCompleted = zoneProgress >= 1.0;

                return Column(
                  children: [
                    GestureDetector(
                      onTap: () {
                        HapticUtil.light();
                        Get.toNamed(zone.route);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(18.0),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: zone.colors,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(26.0),
                          boxShadow: [
                            BoxShadow(
                              color: zone.colors.first.withOpacity(0.35),
                              blurRadius: 14.0,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 64.0,
                              height: 64.0,
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(zone.emoji, style: const TextStyle(fontSize: 32.0)),
                              ),
                            ),
                            const SizedBox(width: 16.0),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    zone.title,
                                    style: AppTextStyles.bodyLargeBold.copyWith(
                                      color: Colors.white,
                                      fontSize: 18.0,
                                    ),
                                  ),
                                  const SizedBox(height: 4.0),
                                  Text(
                                    zone.description,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: Colors.white.withOpacity(0.85),
                                    ),
                                  ),
                                  const SizedBox(height: 8.0),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6.0),
                                    child: LinearProgressIndicator(
                                      value: zoneProgress,
                                      backgroundColor: Colors.black26,
                                      valueColor: const AlwaysStoppedAnimation(AppColors.gold),
                                      minHeight: 6.0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10.0),
                            if (isCompleted)
                              const Icon(Icons.stars_rounded, color: AppColors.gold, size: 28.0)
                            else
                              const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 18.0),
                          ],
                        ),
                      ),
                    ).animate(delay: (index * 60).ms).slideY(begin: 0.2, duration: 300.ms),

                    // Connecting Path Dots
                    if (index < zones.length - 1)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Column(
                          children: [
                            Container(width: 6.0, height: 6.0, decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle)),
                            const SizedBox(height: 4.0),
                            Container(width: 6.0, height: 6.0, decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle)),
                            const SizedBox(height: 4.0),
                            Container(width: 6.0, height: 6.0, decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle)),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
