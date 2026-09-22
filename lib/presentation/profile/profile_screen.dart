import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../shared/widgets/gradient_app_bar.dart';
import '../shared/widgets/bouncy_button.dart';
import 'profile_controller.dart';
import 'widgets/parent_zone_dialog.dart';
import '../../data/datasources/badges_data.dart';
import '../../core/utils/haptic_util.dart';
import '../../core/constants/app_routes.dart';

class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Column(
        children: [
          // Custom Gradient App Bar
          GradientAppBar(
            title: "My Profile 🌟",
            gradient: AppColors.rewardsGradient,
            showLeading: true,
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.only(
                  left: 16.0,
                  right: 16.0,
                  top: 12.0,
                  bottom: 24.0 + (MediaQuery.of(context).padding.bottom > 0 ? MediaQuery.of(context).padding.bottom : 0.0),
                ),
                child: Column(
                  children: [
                    // Kid profile header card
                    _buildProfileHeaderCard(context),
                    const SizedBox(height: 16.0),

                    // Adventure & Rewards Hub Section
                    _buildHubNavigationSection(context),
                    const SizedBox(height: 20.0),

                    // Avatar Customization Shop
                    _buildAvatarShopCard(context),
                    const SizedBox(height: 20.0),

                    // Badges section title
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "My Badges 🏅",
                        style: AppTextStyles.displaySmall.copyWith(fontSize: 22.0),
                      ),
                    ),
                    const SizedBox(height: 12.0),

                    // Grid of Badges
                    _buildBadgesGrid(),
                    const SizedBox(height: 32.0),

                    // Parent Zone Button
                    _buildParentZoneButton(context),
                    const SizedBox(height: 24.0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeaderCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: AppColors.bgMid,
        borderRadius: BorderRadius.circular(28.0),
        border: Border.all(color: AppColors.borderLight, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 12.0,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Avatar Editor Trigger
          Obx(() {
            final avatar = controller.progress.selectedAvatar;
            return GestureDetector(
              onTap: () => _showAvatarPicker(context),
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    width: 110.0,
                    height: 110.0,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: AppColors.colorsShapesGradient,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.lavender.withOpacity(0.5),
                          blurRadius: 12.0,
                          spreadRadius: 2.0,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        avatar,
                        style: const TextStyle(fontSize: 60.0),
                      ),
                    ),
                  )
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .scale(begin: const Offset(0.96, 0.96), end: const Offset(1.04, 1.04), duration: const Duration(seconds: 2), curve: Curves.easeInOut),
                  Container(
                    padding: const EdgeInsets.all(6.0),
                    decoration: const BoxDecoration(
                      color: AppColors.gold,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.edit_rounded,
                      color: Colors.white,
                      size: 16.0,
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 16.0),

          // Name and Level Badge
          Text(
            "Little Explorer 🌟",
            style: AppTextStyles.displaySmall.copyWith(fontSize: 24.0, color: AppColors.textPrimary, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6.0),
          Obx(() {
            final level = controller.progress.level;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
              decoration: BoxDecoration(
                color: AppColors.gold.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12.0),
                border: Border.all(color: AppColors.gold.withOpacity(0.4), width: 1.0),
              ),
              child: Text(
                "Level $level",
                style: AppTextStyles.bodyMediumBold.copyWith(color: AppColors.warningOrange),
              ),
            );
          }),
          const SizedBox(height: 16.0),

          // XP Progress Bar
          Obx(() {
            final xp = controller.progress.xp;
            final level = controller.progress.level;
            final xpNeeded = level * 100;
            final progressPercent = (xp / xpNeeded).clamp(0.0, 1.0);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "XP Progress",
                      style: AppTextStyles.bodySmallBold.copyWith(color: AppColors.textSecondary),
                    ),
                    Text(
                      "$xp / $xpNeeded XP",
                      style: AppTextStyles.bodySmallBold.copyWith(color: AppColors.purplePrimary),
                    ),
                  ],
                ),
                const SizedBox(height: 6.0),
                Stack(
                  children: [
                    Container(
                      height: 16.0,
                      decoration: BoxDecoration(
                        color: AppColors.bgDark,
                        borderRadius: BorderRadius.circular(8.0),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      height: 16.0,
                      width: MediaQuery.of(context).size.width * 0.75 * progressPercent,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.purplePrimary, AppColors.skyBlue],
                        ),
                        borderRadius: BorderRadius.circular(8.0),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.purplePrimary.withOpacity(0.4),
                            blurRadius: 4.0,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            );
          }),
          const SizedBox(height: 20.0),

          // Stats grid row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatCell("Stars", "⭐", controller.progress.totalStarsRx),
              _buildStatCell("Coins", "🪙", controller.progress.coinsRx),
              _buildStatCell("Streak", "🔥", controller.progress.dailyStreakRx),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarShopCard(BuildContext context) {
    final customAvatars = [
      {'emoji': '🧑‍🚀', 'name': 'Astronaut', 'cost': 0},
      {'emoji': '🦁', 'name': 'Lion King', 'cost': 20},
      {'emoji': '🦄', 'name': 'Unicorn', 'cost': 30},
      {'emoji': '🦊', 'name': 'Clever Fox', 'cost': 40},
      {'emoji': '👑', 'name': 'Royal Crown', 'cost': 50},
      {'emoji': '🦸', 'name': 'Super Hero', 'cost': 60},
    ];

    return Container(
      padding: const EdgeInsets.all(18.0),
      decoration: BoxDecoration(
        color: AppColors.bgMid,
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: const [
          BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Avatar Wardrobe 🎩",
                style: AppTextStyles.bodyLargeBold.copyWith(color: AppColors.purplePrimary, fontSize: 18.0),
              ),
              Obx(() => Text(
                    "🪙 ${controller.progress.coins} Coins",
                    style: AppTextStyles.bodySmallBold.copyWith(color: AppColors.warningOrange),
                  )),
            ],
          ),
          const SizedBox(height: 12.0),
          SizedBox(
            height: 90.0,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: customAvatars.length,
              itemBuilder: (ctx, i) {
                final item = customAvatars[i];
                final emoji = item['emoji'] as String;
                final cost = item['cost'] as int;

                return Obx(() {
                  final isSelected = controller.progress.selectedAvatar == emoji;

                  return GestureDetector(
                    onTap: () {
                      HapticUtil.light();
                      if (controller.progress.coins >= cost || isSelected) {
                        controller.updateAvatar(emoji);
                      } else {
                        Get.rawSnackbar(
                          message: "Earn $cost coins to unlock $emoji!",
                          backgroundColor: Colors.orangeAccent,
                          duration: const Duration(seconds: 2),
                        );
                      }
                    },
                    child: Container(
                      width: 76.0,
                      margin: const EdgeInsets.only(right: 10.0),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.purplePrimary.withOpacity(0.15) : AppColors.bgDark,
                        borderRadius: BorderRadius.circular(18.0),
                        border: Border.all(
                          color: isSelected ? AppColors.purplePrimary : AppColors.borderLight,
                          width: isSelected ? 2.0 : 1.0,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(emoji, style: const TextStyle(fontSize: 32.0)),
                          const SizedBox(height: 2.0),
                          Text(
                            isSelected ? "Equipped" : (cost == 0 ? "Free" : "🪙 $cost"),
                            style: TextStyle(
                              fontSize: 10.0,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? AppColors.purplePrimary : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCell(String label, String icon, RxInt valObservable) {
    return Column(
      children: [
        Text(
          icon,
          style: const TextStyle(fontSize: 28.0),
        ),
        const SizedBox(height: 4.0),
        Obx(() => Text(
              "${valObservable.value}",
              style: AppTextStyles.titleMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
            )),
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildBadgesGrid() {
    return Obx(() {
      final unlocked = controller.unlockedBadges.toList();

      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 10.0,
          mainAxisSpacing: 10.0,
          childAspectRatio: 0.9,
        ),
        itemCount: BadgesData.badges.length,
        itemBuilder: (context, index) {
          final badge = BadgesData.badges[index];
          final isUnlocked = unlocked.contains(badge.id);

          return Container(
            padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 4.0),
            decoration: BoxDecoration(
              color: isUnlocked ? AppColors.bgMid : AppColors.bgLight,
              borderRadius: BorderRadius.circular(20.0),
              border: Border.all(
                color: isUnlocked ? Color(badge.colorHex).withOpacity(0.5) : AppColors.borderLight,
                width: 1.5,
              ),
              boxShadow: isUnlocked
                  ? const [BoxShadow(color: Color(0x06000000), blurRadius: 4, offset: Offset(0, 2))]
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Opacity(
                  opacity: isUnlocked ? 1.0 : 0.25,
                  child: Text(
                    badge.emoji,
                    style: const TextStyle(fontSize: 34.0),
                  ),
                ),
                const SizedBox(height: 6.0),
                Text(
                  badge.name,
                  style: TextStyle(
                    color: isUnlocked ? AppColors.textPrimary : AppColors.textMuted,
                    fontWeight: FontWeight.bold,
                    fontSize: 13.0,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2.0),
                Text(
                  isUnlocked ? "Unlocked!" : "Locked",
                  style: TextStyle(
                    fontSize: 12.0,
                    fontWeight: FontWeight.bold,
                    color: isUnlocked ? AppColors.buttonGreen : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          )
              .animate(delay: (index * 50).ms)
              .scale(begin: const Offset(0.8, 0.8), duration: 250.ms);
        },
      );
    });
  }

  Widget _buildParentZoneButton(BuildContext context) {
    return BouncyButton(
      onTap: () {
        HapticUtil.light();
        Get.dialog(const ParentZoneDialog());
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 14.0),
        decoration: BoxDecoration(
          color: AppColors.bgMid,
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(color: AppColors.purplePrimary.withOpacity(0.35), width: 1.5),
          boxShadow: const [
            BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.family_restroom_rounded,
              color: AppColors.purplePrimary,
              size: 22.0,
            ),
            const SizedBox(width: 10.0),
            Text(
              "Parent Zone: Learning Analytics 📊",
              style: AppTextStyles.bodyMediumBold.copyWith(
                color: Colors.white,
                fontSize: 15.0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAvatarPicker(BuildContext context) {
    HapticUtil.light();
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24.0),
        decoration: const BoxDecoration(
          color: AppColors.bgDark,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28.0),
            topRight: Radius.circular(28.0),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.0,
              height: 4.0,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2.0),
              ),
            ),
            const SizedBox(height: 16.0),
            Text(
              "Choose Your Animal Friend! 🦁",
              style: AppTextStyles.displaySmall.copyWith(fontSize: 22.0),
            ),
            const SizedBox(height: 20.0),
            SizedBox(
              height: 220.0,
              child: GridView.builder(
                physics: const BouncingScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  crossAxisSpacing: 8.0,
                  mainAxisSpacing: 8.0,
                ),
                itemCount: controller.avatars.length,
                itemBuilder: (ctx, i) {
                  final avatarEmoji = controller.avatars[i];
                  return Obx(() {
                    final isSelected = controller.progress.selectedAvatar == avatarEmoji;
                    return GestureDetector(
                      onTap: () {
                        controller.updateAvatar(avatarEmoji);
                        Get.back();
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.gold.withOpacity(0.2) : Colors.white.withOpacity(0.05),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? AppColors.gold : Colors.white.withOpacity(0.1),
                            width: 2.0,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            avatarEmoji,
                            style: const TextStyle(fontSize: 28.0),
                          ),
                        ),
                      ),
                    );
                  });
                },
              ),
            ),
            const SizedBox(height: 12.0),
          ],
        ),
      ),
      backgroundColor: Colors.transparent,
    );
  }

  Widget _buildHubNavigationSection(BuildContext context) {
    return Column(
      children: [
        // 🗺️ Learning Adventure Map Card
        GestureDetector(
          onTap: () {
            HapticUtil.light();
            Get.toNamed(AppRoutes.learningMap);
          },
          child: Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF8B5CF6), Color(0xFF3B82F6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22.0),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF8B5CF6).withOpacity(0.35),
                  blurRadius: 10.0,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                const Text("🗺️", style: TextStyle(fontSize: 32.0)),
                const SizedBox(width: 14.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Learning Adventure Map 🚀",
                        style: AppTextStyles.bodyMediumBold.copyWith(
                          color: Colors.white,
                          fontFamily: 'FredokaOne',
                          fontSize: 16.0,
                        ),
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        "Explore 8 magical zones, beat boss quests & win stars!",
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 12.0,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16.0),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12.0),

        // 📖 Magic Sticker Book Card
        GestureDetector(
          onTap: () {
            HapticUtil.light();
            Get.toNamed(AppRoutes.stickerBook);
          },
          child: Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFD946EF), Color(0xFFEC4899)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22.0),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFD946EF).withOpacity(0.35),
                  blurRadius: 10.0,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                const Text("✨", style: TextStyle(fontSize: 32.0)),
                const SizedBox(width: 14.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Magic Sticker Book 🌟",
                        style: AppTextStyles.bodyMediumBold.copyWith(
                          color: Colors.white,
                          fontFamily: 'FredokaOne',
                          fontSize: 16.0,
                        ),
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        "View your collectible stickers, albums & mystery drops!",
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 12.0,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16.0),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12.0),

        // 🏅 Full Rewards & Trophies Hall
        GestureDetector(
          onTap: () {
            HapticUtil.light();
            Get.toNamed(AppRoutes.rewards);
          },
          child: Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22.0),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFF59E0B).withOpacity(0.35),
                  blurRadius: 10.0,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                const Text("🏆", style: TextStyle(fontSize: 32.0)),
                const SizedBox(width: 14.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Rewards & Trophies Hall 🎖️",
                        style: AppTextStyles.bodyMediumBold.copyWith(
                          color: Colors.white,
                          fontFamily: 'FredokaOne',
                          fontSize: 16.0,
                        ),
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        "Star milestones, badges, and learning achievements!",
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 12.0,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16.0),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
