import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/progress_service.dart';
import '../home_controller.dart';

class ProfileTabView extends StatelessWidget {
  final HomeController controller;

  const ProfileTabView({super.key, required this.controller});

  static const List<String> _avatars = ['🦁', '🐯', '🐼', '🦊', '🦄', '🚀', '⭐', '🦖', '🐬', '🐶'];

  @override
  Widget build(BuildContext context) {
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
                "My Explorer Profile 👦",
                style: AppTextStyles.headingMedium.copyWith(
                  fontSize: 20.0,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 44.0),
            ],
          ),
          const SizedBox(height: 14.0),

          // ── Hero Profile Card with Avatar Selection ──────────────
          Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24.0),
              border: Border.all(color: AppColors.cardBorder, width: 1.0),
              boxShadow: AppColors.clayShadow,
            ),
            child: Column(
              children: [
                // Avatar circle
                Obx(() => Container(
                      width: 90.0,
                      height: 90.0,
                      decoration: BoxDecoration(
                        color: AppColors.pastelLavender,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 2.5),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1F7C5CFC),
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          controller.selectedAvatar.value,
                          style: const TextStyle(fontSize: 48.0),
                        ),
                      ),
                    )),
                const SizedBox(height: 12.0),
                Obx(() => Text(
                      "Level ${controller.level.value} Champ ✨",
                      style: const TextStyle(
                        fontFamily: 'FredokaOne',
                        fontSize: 20.0,
                        color: AppColors.textPrimary,
                      ),
                    )),
                const SizedBox(height: 4.0),
                Obx(() => Text(
                      "${controller.xp.value} XP Earned",
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 13.0,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    )),
                const SizedBox(height: 16.0),
                // Avatar Chooser Row
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Choose Your Avatar:",
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 12.0,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 8.0),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: _avatars.map((av) {
                      return GestureDetector(
                        onTap: () {
                          HapticUtil.light();
                          ProgressService.to.updateAvatar(av);
                        },
                        child: Obx(() {
                          final isSelected = controller.selectedAvatar.value == av;
                          return Container(
                            margin: const EdgeInsets.only(right: 8.0),
                            width: 44.0,
                            height: 44.0,
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primaryLight : AppColors.scaffoldBg,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? AppColors.primary : Colors.transparent,
                                width: 2.0,
                              ),
                            ),
                            child: Center(
                              child: Text(av, style: const TextStyle(fontSize: 22.0)),
                            ),
                          );
                        }),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16.0),

          // ── Stat Tiles ───────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: _buildStatTile(
                  icon: "⭐",
                  title: "Stars",
                  value: "${controller.totalStars.value}",
                  bgColor: AppColors.pastelYellow,
                ),
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: _buildStatTile(
                  icon: "🪙",
                  title: "Coins",
                  value: "${controller.coins.value}",
                  bgColor: AppColors.pastelPeach,
                ),
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: _buildStatTile(
                  icon: "🔥",
                  title: "Streak",
                  value: "${controller.dailyStreak.value}d",
                  bgColor: AppColors.pastelRose,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16.0),

          // ── Parent Dashboard Button ──────────────────────────────
          GestureDetector(
            onTap: () {
              HapticUtil.light();
              Get.toNamed(AppRoutes.profile);
            },
            child: Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22.0),
                border: Border.all(color: AppColors.cardBorder, width: 1.0),
                boxShadow: AppColors.clayShadow,
              ),
              child: Row(
                children: [
                  Container(
                    width: 46.0,
                    height: 46.0,
                    decoration: BoxDecoration(
                      color: AppColors.pastelSky,
                      borderRadius: BorderRadius.circular(14.0),
                    ),
                    child: const Center(
                      child: Text("📊", style: TextStyle(fontSize: 24.0)),
                    ),
                  ),
                  const SizedBox(width: 14.0),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Parent Dashboard & Settings",
                          style: TextStyle(
                            fontFamily: 'FredokaOne',
                            fontSize: 15.0,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2.0),
                        Text(
                          "View skill mastery, time limits & pin lock",
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 12.0,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: AppColors.textMuted,
                    size: 16.0,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16.0),
        ],
      ),
    );
  }

  Widget _buildStatTile({
    required String icon,
    required String title,
    required String value,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 10.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: AppColors.cardBorder, width: 1.0),
        boxShadow: AppColors.clayShadow,
      ),
      child: Column(
        children: [
          Container(
            width: 42.0,
            height: 42.0,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Center(
              child: Text(icon, style: const TextStyle(fontSize: 22.0)),
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'FredokaOne',
              fontSize: 18.0,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2.0),
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 11.0,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
