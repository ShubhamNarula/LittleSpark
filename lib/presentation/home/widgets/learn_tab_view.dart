import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptic_util.dart';
import '../../shared/widgets/bouncy_tap_widget.dart';
import '../home_controller.dart';

class LearnTabView extends StatelessWidget {
  final HomeController controller;

  const LearnTabView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── 1. Top Bar: Back / Title / Trophy ──────────────────────
          _buildTopBar(),
          const SizedBox(height: 12.0),

          // ── 2. Hero Banner: "Let's Make Math Fun! 2+3=5" ───────────
          _buildHeroBanner(),
          const SizedBox(height: 14.0),

          // ── 3. Filter Pills (All, Basics, Numbers, Shapes, Phonics)
          _buildFilterPills(),
          const SizedBox(height: 16.0),

          // ── 4. Modules List ────────────────────────────────────────
          _buildModulesList(),
          const SizedBox(height: 16.0),
        ],
      ),
    );
  }

  // ── Top Bar ──────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        BouncyTapWidget(
          onTap: () {
            controller.changeTab(0); // Back to Home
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
          "Math & Learning",
          style: AppTextStyles.headingMedium.copyWith(
            fontSize: 20.0,
            color: Colors.white,
          ),
        ),
        BouncyTapWidget(
          onTap: () {
            controller.changeTab(3); // Jump to Rewards
          },
          child: Container(
            width: 44.0,
            height: 44.0,
            decoration: const BoxDecoration(
              color: AppColors.pastelYellow,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x1F7C5CFC),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: const Text("🏆", style: TextStyle(fontSize: 22.0))
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.15, 1.15), duration: 1100.ms),
            ),
          ),
        ),
      ],
    );
  }

  // ── Hero Banner (Theme Gradient with character + blackboard) ────
  Widget _buildHeroBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 14.0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6B47EB), Color(0xFF8F6CF6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24.0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x337C5CFC),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // Left text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Let's Make\nLearning Fun! ✨",
                  style: AppTextStyles.headingLarge.copyWith(
                    fontSize: 21.0,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  "Explore phonics, numbers & quizzes!",
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12.0,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8.0),
          // Blackboard illustration
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
            decoration: BoxDecoration(
              color: const Color(0xFF4C2DB8),
              borderRadius: BorderRadius.circular(14.0),
              border: Border.all(color: const Color(0xFFC7B5FB), width: 1.5),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
              ],
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "2 + 3 = 5",
                  style: TextStyle(
                    fontFamily: 'FredokaOne',
                    fontSize: 14.0,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 6.0),
                Text("👾", style: TextStyle(fontSize: 24.0)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Filter Pills ─────────────────────────────────────────────────
  Widget _buildFilterPills() {
    final filters = ['All', 'Basics', 'Numbers', 'Shapes', 'Phonics'];

    return Obx(() {
      final active = controller.selectedLearnFilter.value;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: filters.map((f) {
            final isSelected = active == f;
            return GestureDetector(
              onTap: () {
                HapticUtil.light();
                controller.setLearnFilter(f);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.only(right: 8.0),
                padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8.0),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.white,
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.cardBorder,
                    width: 1.2,
                  ),
                  boxShadow: isSelected
                      ? const [
                          BoxShadow(
                            color: Color(0x337C5CFC),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          )
                        ]
                      : AppColors.softShadow,
                ),
                child: Text(
                  f,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 13.0,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    });
  }

  // ── Modules List ─────────────────────────────────────────────────
  Widget _buildModulesList() {
    final items = [
      {
        'title': 'Comic Books',
        'subtitle': 'Open-book illustrated stories with page turns',
        'emoji': '📖',
        'bgColor': AppColors.pastelLavender,
        'progress': 0.8,
        'progressText': '4 Books',
        'route': AppRoutes.comicBooks,
        'tag': 'Basics',
      },
      {
        'title': 'Counting Fun',
        'subtitle': 'Learn numbers 1 to 10',
        'emoji': '🔢',
        'bgColor': AppColors.pastelPeach,
        'progress': 0.8,
        'progressText': '8/10',
        'route': AppRoutes.numbers,
        'tag': 'Numbers',
      },
      {
        'title': 'Add & Subtract',
        'subtitle': 'Learn basic addition and subtraction',
        'emoji': '➕',
        'bgColor': AppColors.pastelMint,
        'progress': 0.5,
        'progressText': '6/12',
        'route': AppRoutes.earlyMath,
        'tag': 'Numbers',
      },
      {
        'title': 'Shapes Around Us',
        'subtitle': 'Explore different shapes & colors',
        'emoji': '🔷',
        'bgColor': AppColors.pastelSky,
        'progress': 0.5,
        'progressText': '4/8',
        'route': AppRoutes.colorsShapes,
        'tag': 'Shapes',
      },
      {
        'title': 'Patterns Play',
        'subtitle': 'Find and complete patterns',
        'emoji': '🧩',
        'bgColor': AppColors.pastelYellow,
        'progress': 0.5,
        'progressText': '3/6',
        'route': AppRoutes.patternLogic,
        'tag': 'Basics',
      },
      {
        'title': 'Alphabet Phonics',
        'subtitle': 'A to Z phonics & letter sounds',
        'emoji': '🔤',
        'bgColor': AppColors.pastelRose,
        'progress': 1.0,
        'progressText': '26/26',
        'route': AppRoutes.alphabet,
        'tag': 'Phonics',
      },
      {
        'title': 'Letter Tracing',
        'subtitle': 'Touch handwriting stroke practice',
        'emoji': '✍️',
        'bgColor': AppColors.pastelLavender,
        'progress': 0.7,
        'progressText': '18/26',
        'route': AppRoutes.letterTracing,
        'tag': 'Phonics',
      },
      {
        'title': 'Animal Kingdom',
        'subtitle': 'Realistic animal sounds & fun facts',
        'emoji': '🦁',
        'bgColor': AppColors.pastelMint,
        'progress': 0.75,
        'progressText': '18/24',
        'route': AppRoutes.animals,
        'tag': 'Basics',
      },
      {
        'title': 'First Words',
        'subtitle': 'Voice practice & pronunciation scoring',
        'emoji': '🗣️',
        'bgColor': AppColors.pastelPeach,
        'progress': 0.8,
        'progressText': '12/15',
        'route': AppRoutes.firstWords,
        'tag': 'Basics',
      },
      {
        'title': 'Space Explorer',
        'subtitle': 'Explore planets & the solar system',
        'emoji': '🚀',
        'bgColor': AppColors.pastelSky,
        'progress': 0.8,
        'progressText': '8/10',
        'route': AppRoutes.spaceExplorer,
        'tag': 'Basics',
      },
      {
        'title': 'Fruits & Veggies',
        'subtitle': 'Spelling, colors, and nutrition cards',
        'emoji': '🍎',
        'bgColor': AppColors.pastelRose,
        'progress': 0.71,
        'progressText': '25/35',
        'route': AppRoutes.fruits,
        'tag': 'Basics',
      },
    ];

    return Obx(() {
      final active = controller.selectedLearnFilter.value;
      final filtered = active == 'All'
          ? items
          : items.where((it) => it['tag'] == active || active == 'Basics').toList();

      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: filtered.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10.0),
        itemBuilder: (context, i) {
          final it = filtered[i];
          final title = it['title'] as String;
          final subtitle = it['subtitle'] as String;
          final emoji = it['emoji'] as String;
          final bgColor = it['bgColor'] as Color;
          final progress = it['progress'] as double;
          final progressText = it['progressText'] as String;
          final route = it['route'] as String;

          return BouncyTapWidget(
            onTap: () {
              Get.toNamed(route);
            },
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
                  // Squircle Badge with idle breathing
                  Container(
                    width: 52.0,
                    height: 52.0,
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    child: Center(
                      child: Text(emoji, style: const TextStyle(fontSize: 26.0))
                          .animate(onPlay: (c) => c.repeat(reverse: true))
                          .scale(
                            begin: const Offset(0.92, 0.92),
                            end: const Offset(1.08, 1.08),
                            duration: (1200 + (i % 4) * 200).ms,
                            curve: Curves.easeInOut,
                          ),
                    ),
                  ),
                  const SizedBox(width: 14.0),
                  // Title, Subtitle, Progress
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
                          subtitle,
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 12.0,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6.0),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4.0),
                                child: Container(
                                  height: 5.0,
                                  color: AppColors.primaryLight,
                                  child: FractionallySizedBox(
                                    alignment: Alignment.centerLeft,
                                    widthFactor: progress,
                                    child: Container(color: AppColors.primary),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8.0),
                            Text(
                              progressText,
                              style: const TextStyle(
                                fontFamily: 'Nunito',
                                fontSize: 11.0,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  // Purple Arrow Button with idle forward pulse
                  Container(
                    width: 36.0,
                    height: 36.0,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x337C5CFC),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Colors.white,
                      size: 16.0,
                    ),
                  ),
                ],
              ),
            ),
          )
              .animate()
              .fadeIn(delay: (i * 60).ms, duration: 320.ms)
              .slideY(begin: 0.12, curve: Curves.easeOutBack);
        },
      );
    });
  }
}
