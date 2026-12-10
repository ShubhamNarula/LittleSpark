import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/audio_service.dart';
import '../../../services/progress_service.dart';
import '../../../services/sticker_service.dart';
import '../../profile/widgets/parent_zone_dialog.dart';
import '../../shared/widgets/ad_banner_widget.dart';
import '../home_controller.dart';

class ProfileTabView extends StatelessWidget {
  final HomeController controller;
  const ProfileTabView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // 1. Header
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 56, 20, 14),
            child: Text(
              "Explorer Profile 🧑‍🚀",
              style: TextStyle(
                fontFamily: 'FredokaOne',
                fontSize: 28,
                color: Colors.white,
              ),
            ),
          ),
        ),

        // 2. Hero Avatar & Unlocked Selector Card
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: AppColors.clayShadow,
              ),
              child: Obx(() {
                final avatar = ProgressService.to.selectedAvatarRx.value;
                final unlocked = ProgressService.to.unlockedAvatars.toList();

                return Column(
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: AppColors.pastelLavender,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 3.5),
                      ),
                      alignment: Alignment.center,
                      child: Text(avatar, style: const TextStyle(fontSize: 54)),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Little Explorer ✨",
                      style: TextStyle(
                        fontFamily: 'FredokaOne',
                        fontSize: 22,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Text(
                      "Explore lessons, games & stickers every day!",
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Choose Your Avatar:",
                        style: TextStyle(
                          fontFamily: 'FredokaOne',
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 56,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: unlocked.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (_, idx) {
                          final emoji = unlocked[idx];
                          final active = emoji == avatar;
                          return GestureDetector(
                            onTap: () {
                              HapticUtil.light();
                              AudioService.to.playTap();
                              ProgressService.to.updateAvatar(emoji);
                            },
                            child: Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.primary
                                    : AppColors.pastelLavender,
                                shape: BoxShape.circle,
                                border: active
                                    ? Border.all(color: AppColors.gold, width: 3)
                                    : null,
                              ),
                              alignment: Alignment.center,
                              child: Text(emoji, style: const TextStyle(fontSize: 28)),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),

        // 3. Reactive Live Stats Row (Learning Activity Milestones)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Obx(() => Row(
                  children: [
                    _buildStatTile("🎨", "${StickerService.to.unlockedCount}", "Stickers"),
                    const SizedBox(width: 12),
                    _buildStatTile("🕹️", "${ProgressService.to.miniGamesPlayedRx.value}", "Games"),
                    const SizedBox(width: 12),
                    _buildStatTile("🔥", "${ProgressService.to.dailyStreakRx.value}d", "Streak"),
                  ],
                )),
          ),
        ),

        // 4. Child Age Mode Switcher
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: AppColors.clayShadow,
              ),
              child: Obx(() {
                final selected = ProgressService.to.selectedAgeGroupRx.value;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Child Age Learning Mode 👶",
                      style: TextStyle(
                        fontFamily: 'FredokaOne',
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "Automatically tailors lessons & difficulty in Learn and Games",
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _ageChip('all', '🌟 All Ages', selected),
                        _ageChip('toddler', '🍼 2–3 Yrs', selected),
                        _ageChip('preschool', '🎒 3–5 Yrs', selected),
                        _ageChip('explorer', '🚀 5–8 Yrs', selected),
                      ],
                    ),
                  ],
                );
              }),
            ),
          ),
        ),

        // 5. Audio & Voice Quick Controls
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: AppColors.clayShadow,
              ),
              child: Material(
                color: Colors.transparent,
                child: Obx(() => Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          "🎵 Background Music",
                          style: TextStyle(
                            fontFamily: 'FredokaOne',
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        value: !AudioService.to.isBgmMuted.value,
                        activeColor: AppColors.mint,
                        onChanged: (enabled) => AudioService.to.setBgmMuted(!enabled),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          "🔊 Sound Effects & Chimes",
                          style: TextStyle(
                            fontFamily: 'FredokaOne',
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        value: !AudioService.to.isSfxMuted.value,
                        activeColor: AppColors.primary,
                        onChanged: (enabled) => AudioService.to.setSfxMuted(!enabled),
                      ),
                    ],
                  )),
              ),
            ),
          ),
        ),

        // 6. Parent Zone & Sticker Book Shortcuts
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: GestureDetector(
              onTap: () {
                HapticUtil.medium();
                AudioService.to.playTap();
                Get.dialog(const ParentZoneDialog());
              },
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: AppColors.clayShadow,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.pastelSky,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: const Text("📊", style: TextStyle(fontSize: 26)),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Parent Dashboard & Analytics",
                            style: TextStyle(
                              fontFamily: 'FredokaOne',
                              fontSize: 16,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            "View skill mastery, age mode & audio controls",
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.primary),
                  ],
                ),
              ),
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
            child: GestureDetector(
              onTap: () {
                HapticUtil.light();
                Get.toNamed(AppRoutes.stickerBook);
              },
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: AppColors.clayShadow,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.pastelPeach,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: const Text("🧸", style: TextStyle(fontSize: 26)),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "My Sticker Album",
                            style: TextStyle(
                              fontFamily: 'FredokaOne',
                              fontSize: 16,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            "Paste & collect stickers won in games!",
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.primary),
                  ],
                ),
              ),
            ),
          ),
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

  Widget _buildStatTile(String emoji, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: AppColors.clayShadow,
        ),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.pastelLavender,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Text(emoji, style: const TextStyle(fontSize: 24)),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontFamily: 'FredokaOne',
                fontSize: 20,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ageChip(String id, String label, String selected) {
    final active = id == selected;
    return GestureDetector(
      onTap: () {
        HapticUtil.light();
        AudioService.to.playTap();
        ProgressService.to.setAgeGroup(id);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.pastelLavender,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'FredokaOne',
            fontSize: 12,
            color: active ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
