import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/audio_service.dart';
import '../../shared/widgets/bouncy_tap_widget.dart';
import '../home_controller.dart';

class RewardsTabView extends StatelessWidget {
  final HomeController controller;

  const RewardsTabView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── 1. Top Bar: Back / Title / Coin Pill ───────────────────
          _buildTopBar(),
          const SizedBox(height: 12.0),

          // ── 2. Hero Banner: Star / Trophy ─────────────────────────
          _buildHeroBanner(),
          const SizedBox(height: 18.0),

          // ── 3. Your Progress Section (3-Stat Column Card) ──────────
          _buildYourProgressSection(),
          const SizedBox(height: 18.0),

          // ── 4. Badges Section ─────────────────────────────────────
          _buildBadgesSection(),
          const SizedBox(height: 18.0),

          // ── 5. Weekly Challenge Section ───────────────────────────
          _buildWeeklyChallengeSection(),
          const SizedBox(height: 18.0),

          // ── 6. Sticker Book Shortcut Card ─────────────────────────
          _buildStickerBookCard(),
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
        GestureDetector(
          onTap: () {
            HapticUtil.light();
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
          "Rewards & Stars",
          style: AppTextStyles.headingMedium.copyWith(
            fontSize: 20.0,
            color: Colors.white,
          ),
        ),
        // Live Coin Badge
        Obx(() => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: AppColors.cardBorder, width: 1.0),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0D000000),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("🪙", style: TextStyle(fontSize: 16.0)),
                  const SizedBox(width: 6.0),
                  Text(
                    "${controller.coins.value}",
                    style: const TextStyle(
                      fontFamily: 'FredokaOne',
                      fontSize: 14.0,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  // ── Hero Banner ──────────────────────────────────────────────────
  Widget _buildHeroBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 16.0),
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
            blurRadius: 18,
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
                const Text(
                  "Great Job,\nYou're a Star! ⭐",
                  style: TextStyle(
                    fontFamily: 'FredokaOne',
                    fontSize: 20.0,
                    height: 1.2,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6.0),
                Text(
                  "Keep learning and earn awesome rewards.",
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
          // Character holding trophy (interactive on tap!)
          BouncyTapWidget(
            onTap: () {
              HapticUtil.heavy();
              AudioService.to.playBadgeUnlock();
            },
            child: Container(
              width: 72.0,
              height: 72.0,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x1F7C5CFC),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: const Text("🏆", style: TextStyle(fontSize: 38.0))
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scale(begin: const Offset(0.92, 0.92), end: const Offset(1.10, 1.10), duration: 1200.ms),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Your Progress Section (Lessons, Streak, Badges) ─────────────
  Widget _buildYourProgressSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Your Progress",
          style: AppTextStyles.headingSmall.copyWith(
            fontSize: 17.0,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10.0),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22.0),
            border: Border.all(color: AppColors.cardBorder, width: 1.0),
            boxShadow: AppColors.clayShadow,
          ),
          child: Obx(() => Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatColumn("Lessons\nCompleted", "24", "📖"),
                  _buildDivider(),
                  _buildStatColumn("Current\nStreak", "${controller.dailyStreak.value}d", "🔥"),
                  _buildDivider(),
                  _buildStatColumn("Badges\nEarned", "${controller.unlockedBadges.length + 3}", "🎖️"),
                ],
              )),
        ),
      ],
    );
  }

  Widget _buildStatColumn(String label, String value, String icon) {
    Widget iconWidget = Text(icon, style: const TextStyle(fontSize: 18.0));
    if (icon == '🔥') {
      iconWidget = iconWidget
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.22, 1.22), duration: 750.ms);
    }

    return Column(
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Nunito',
            fontSize: 11.0,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8.0),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontFamily: 'FredokaOne',
                fontSize: 22.0,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 4.0),
            iconWidget,
          ],
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1.0,
      height: 36.0,
      color: AppColors.cardBorder,
    );
  }

  // ── Badges Section ───────────────────────────────────────────────
  Widget _buildBadgesSection() {
    final badges = [
      {'title': 'First Steps', 'icon': '🐾', 'bg': AppColors.pastelLavender},
      {'title': 'Math Genius', 'icon': '🔢', 'bg': AppColors.pastelPeach},
      {'title': 'Science Star', 'icon': '🧪', 'bg': AppColors.pastelMint},
      {'title': 'Story Lover', 'icon': '📖', 'bg': AppColors.pastelRose},
    ];

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Badges",
              style: AppTextStyles.headingSmall.copyWith(
                fontSize: 17.0,
                color: Colors.white,
              ),
            ),
            GestureDetector(
              onTap: () {
                HapticUtil.light();
                Get.toNamed(AppRoutes.rewards);
              },
              child: const Text(
                "See all",
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 13.0,
                  fontWeight: FontWeight.w800,
                  color: AppColors.gold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10.0),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: badges.asMap().entries.map((entry) {
            final index = entry.key;
            final b = entry.value;
            final title = b['title'] as String;
            final icon = b['icon'] as String;
            final bg = b['bg'] as Color;

            return Expanded(
              child: BouncyTapWidget(
                onTap: () {
                  Get.toNamed(AppRoutes.rewards);
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4.0),
                  padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 4.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20.0),
                    border: Border.all(color: AppColors.cardBorder, width: 1.0),
                    boxShadow: AppColors.clayShadow,
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 48.0,
                        height: 48.0,
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                        child: Center(
                          child: Text(icon, style: const TextStyle(fontSize: 24.0))
                              .animate(onPlay: (c) => c.repeat(reverse: true))
                              .scale(
                                begin: const Offset(0.92, 0.92),
                                end: const Offset(1.08, 1.08),
                                duration: (1200 + index * 200).ms,
                                curve: Curves.easeInOut,
                              ),
                        ),
                      ),
                      const SizedBox(height: 6.0),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              )
                  .animate()
                  .fadeIn(delay: (index * 70).ms, duration: 300.ms)
                  .slideY(begin: 0.15, curve: Curves.easeOutBack),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ── Weekly Challenge Section ────────────────────────────────────
  Widget _buildWeeklyChallengeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Weekly Challenge",
          style: AppTextStyles.headingSmall.copyWith(
            fontSize: 17.0,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10.0),
        BouncyTapWidget(
          onTap: () {
            HapticUtil.medium();
            AudioService.to.playTap();
          },
          child: Container(
            padding: const EdgeInsets.all(14.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22.0),
              border: Border.all(color: AppColors.cardBorder, width: 1.0),
              boxShadow: AppColors.clayShadow,
            ),
            child: Row(
              children: [
                // Cute monster icon (bouncing)
                Container(
                  width: 52.0,
                  height: 52.0,
                  decoration: BoxDecoration(
                    color: AppColors.pastelMint,
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  child: Center(
                    child: const Text("🐸", style: TextStyle(fontSize: 30.0))
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .moveY(begin: 0, end: -3, duration: 900.ms),
                  ),
                ),
                const SizedBox(width: 14.0),
                // Challenge info & progress bar
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Complete 10 lessons this week",
                        style: TextStyle(
                          fontFamily: 'FredokaOne',
                          fontSize: 14.0,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8.0),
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
                                  widthFactor: 0.6, // 6/10
                                  child: Container(color: AppColors.primary),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8.0),
                          const Text(
                            "6/10",
                            style: TextStyle(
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
                // Wiggling animated Gift box
                Container(
                  width: 44.0,
                  height: 44.0,
                  decoration: BoxDecoration(
                    color: AppColors.pastelRose,
                    borderRadius: BorderRadius.circular(14.0),
                  ),
                  child: Center(
                    child: const Text("🎁", style: TextStyle(fontSize: 24.0))
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .rotate(begin: -0.08, end: 0.08, duration: 600.ms, curve: Curves.easeInOut)
                        .scale(begin: const Offset(0.95, 0.95), end: const Offset(1.10, 1.10), duration: 600.ms),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Sticker Book Shortcut ────────────────────────────────────────
  Widget _buildStickerBookCard() {
    return GestureDetector(
      onTap: () {
        HapticUtil.light();
        AudioService.to.playTap();
        Get.toNamed(AppRoutes.stickerBook);
      },
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22.0),
          boxShadow: const [
            BoxShadow(
              color: Color(0x338B5CF6),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            const Text("🌟", style: TextStyle(fontSize: 32.0)),
            const SizedBox(width: 12.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Magical Sticker Book 🎨",
                    style: TextStyle(
                      fontFamily: 'FredokaOne',
                      fontSize: 16.0,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2.0),
                  Text(
                    "Collect and paste stickers with your stars!",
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
    );
  }
}
