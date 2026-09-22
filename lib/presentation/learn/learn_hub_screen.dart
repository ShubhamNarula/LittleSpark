import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_routes.dart';
import '../../core/utils/haptic_util.dart';
import '../../services/audio_service.dart';
import '../../services/profile_service.dart';

class LearnHubScreen extends StatelessWidget {
  const LearnHubScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ageGroup = ProfileService.to.currentAgeGroup;
    final childName = ProfileService.to.activeProfile?.name ?? 'Explorer';

    final List<Map<String, dynamic>> modules = [
      {
        'title': 'Alphabet Academy',
        'subtitle': 'Letters, Tracing & Phonics',
        'emoji': '🔤',
        'color': AppColors.coral,
        'route': AppRoutes.alphabetAcademy,
        'tag': 'A–Z',
      },
      {
        'title': 'Phonics Academy',
        'subtitle': 'Sounds, CVC Words & Rhymes',
        'emoji': '🗣️',
        'color': AppColors.lavender,
        'route': AppRoutes.phonicsAcademy,
        'tag': 'Phonics',
      },
      {
        'title': 'Numbers 1–100',
        'subtitle': 'Counting, Tracing & Tens',
        'emoji': '🔢',
        'color': AppColors.warningOrange,
        'route': AppRoutes.numbers100,
        'tag': '1–100',
      },
      {
        'title': 'Math Arena',
        'subtitle': 'Addition, Subtraction & Logic',
        'emoji': '➕',
        'color': AppColors.purplePrimary,
        'route': AppRoutes.mathArena,
        'tag': 'Math',
      },
      {
        'title': 'Word Builder',
        'subtitle': 'Drag & Drop Spelling',
        'emoji': '🧩',
        'color': const Color(0xFF06B6D4),
        'route': AppRoutes.wordBuilder,
        'tag': 'Spelling',
      },
      {
        'title': 'Colors & Shapes',
        'subtitle': '2D, 3D Shapes & Palettes',
        'emoji': '🎨',
        'color': AppColors.pastelPink,
        'route': AppRoutes.colorsShapes,
        'tag': 'Shapes',
      },
      {
        'title': 'Animal World',
        'subtitle': 'Sounds, Facts & Habitats',
        'emoji': '🦁',
        'color': const Color(0xFF10B981),
        'route': AppRoutes.animals,
        'tag': 'Animals',
      },
      {
        'title': 'Fruits & Veggies',
        'subtitle': 'Healthy Food & Spelling',
        'emoji': '🍎',
        'color': const Color(0xFFF59E0B),
        'route': AppRoutes.fruits,
        'tag': 'Food',
      },
      {
        'title': 'Vocabulary World',
        'subtitle': 'Body, Home, Space & Helpers',
        'emoji': '📚',
        'color': const Color(0xFF8B5CF6),
        'route': AppRoutes.firstWords,
        'tag': 'Words',
      },
      {
        'title': 'My World (GK)',
        'subtitle': 'Nature, Space, Vehicles & Flags',
        'emoji': '🌍',
        'color': const Color(0xFF3B82F6),
        'route': AppRoutes.generalKnowledge,
        'tag': 'GK',
      },
      {
        'title': 'Life Skills',
        'subtitle': 'Hygiene, Safety & Habits',
        'emoji': '🧼',
        'color': const Color(0xFF14B8A6),
        'route': AppRoutes.lifeSkills,
        'tag': 'Habits',
      },
      {
        'title': 'Time World',
        'subtitle': 'Interactive Clock & Hours',
        'emoji': '⏰',
        'color': const Color(0xFFEC4899),
        'route': AppRoutes.timeWorld,
        'tag': 'Clock',
      },
      {
        'title': 'Money World',
        'subtitle': 'INR Coins, Notes & Shopkeeper',
        'emoji': '🪙',
        'color': AppColors.gold,
        'route': AppRoutes.moneyWorld,
        'tag': 'Currency',
      },
      {
        'title': 'Opposites',
        'subtitle': 'Big/Small, Hot/Cold & More',
        'emoji': '↔️',
        'color': const Color(0xFF6366F1),
        'route': AppRoutes.opposites,
        'tag': 'Opposites',
      },
      {
        'title': 'Learning Walls',
        'subtitle': '12 Collectible Item Walls',
        'emoji': '🏆',
        'color': const Color(0xFFE11D48),
        'route': AppRoutes.learningWalls,
        'tag': 'Collections',
      },
    ];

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
                      color: AppColors.lavender.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text("📚", style: TextStyle(fontSize: 28)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Learn Academy",
                          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 22),
                        ),
                        Text(
                          "Tailored for $childName (${_getAgeLabel(ageGroup)})",
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Modules Grid
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                physics: const BouncingScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.12,
                ),
                itemCount: modules.length,
                itemBuilder: (context, index) {
                  final m = modules[index];
                  final color = m['color'] as Color;

                  return GestureDetector(
                    onTap: () {
                      HapticUtil.medium();
                      AudioService.to.playButtonTap();
                      Get.toNamed(m['route'] as String);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.bgMid,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: color.withOpacity(0.3), width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: color.withOpacity(0.12),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                          const BoxShadow(
                            color: Color(0x06000000),
                            blurRadius: 4,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.14),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Center(
                                  child: Text(m['emoji'] as String, style: const TextStyle(fontSize: 24)),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  m['tag'] as String,
                                  style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            m['title'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.titleMedium.copyWith(color: AppColors.textPrimary, fontSize: 15),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            m['subtitle'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ).animate(delay: Duration(milliseconds: 30 * index)).fadeIn().scale(begin: const Offset(0.95, 0.95));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getAgeLabel(AgeGroup group) {
    switch (group) {
      case AgeGroup.age2_3:
        return 'Toddler (2–3)';
      case AgeGroup.age3_4:
        return 'Preschool (3–4)';
      case AgeGroup.age4_5:
        return 'Pre-K (4–5)';
      case AgeGroup.age5_6:
        return 'Kindergarten (5–6)';
      case AgeGroup.age6_8:
        return 'Early Grade (6–8)';
    }
  }
}
