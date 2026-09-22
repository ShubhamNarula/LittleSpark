import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_routes.dart';
import '../../core/utils/haptic_util.dart';
import '../../services/audio_service.dart';
import '../../services/profile_service.dart';
import '../../services/progress_service.dart';
import '../../services/app_pin_service.dart';

// Screens
import '../home/home_screen.dart';
import '../learn/learn_hub_screen.dart';
import '../mini_games/mini_games_screen.dart';
import '../create/create_hub_screen.dart';

import '../worksheets/interactive_worksheet_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({Key? key}) : super(key: key);

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _tabs = const [
    InteractiveWorksheetScreen(initialCategory: 'Alphabet'),
    LearnHubScreen(),
    MiniGamesScreen(),
    CreateHubScreen(),
  ];

  void _onTabTapped(int index) {
    if (_currentIndex == index) return;
    HapticUtil.selection();
    AudioService.to.playButtonTap();
    setState(() => _currentIndex = index);
  }

  void _showProfileDialog() {
    HapticUtil.medium();
    final profileService = ProfileService.to;

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Child Profiles 🌟",
                style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 20),
              ),
              const SizedBox(height: 6),
              const Text(
                "Switch child or add up to 4 profiles",
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 16),
              Obx(() {
                final profiles = profileService.profiles;
                final activeId = profileService.activeProfile?.id;

                return Column(
                  children: [
                    ...profiles.map((p) {
                      final isActive = p.id == activeId;
                      return ListTile(
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isActive ? AppColors.purplePrimary.withOpacity(0.12) : AppColors.bgLight,
                          ),
                          child: Center(child: Text(p.avatar, style: const TextStyle(fontSize: 24))),
                        ),
                        title: Text(
                          p.name,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        subtitle: Text("Age ${p.age}", style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        trailing: isActive
                            ? const Icon(Icons.check_circle, color: AppColors.buttonGreen)
                            : null,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isActive ? AppColors.purplePrimary : AppColors.borderLight,
                            width: 1.5,
                          ),
                        ),
                        tileColor: isActive ? AppColors.purplePrimary.withOpacity(0.08) : AppColors.bgMid,
                        onTap: () async {
                          HapticUtil.selection();
                          await profileService.switchProfile(p.id);
                          Get.back();
                        },
                      );
                    }),
                    if (profiles.length < 4) ...[
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          Get.back();
                          Get.toNamed(AppRoutes.profileSetup);
                        },
                        icon: const Icon(Icons.add, color: AppColors.purplePrimary),
                        label: const Text("Add Another Child Profile", style: TextStyle(color: AppColors.purplePrimary, fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.purplePrimary),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ],
                  ],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileService = ProfileService.to;
    final progressService = ProgressService.to;
    final appPin = Get.find<AppPinService>();

    return Obx(() {
      final isPinned = appPin.isPinned.value;

      return PopScope(
        canPop: !isPinned,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) {
            appPin.promptUnpinDialog();
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.bgDark,
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(64),
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: const BoxDecoration(
                  color: AppColors.bgMid,
                  border: Border(bottom: BorderSide(color: AppColors.borderLight, width: 1)),
                  boxShadow: [
                    BoxShadow(color: Color(0x06000000), blurRadius: 4, offset: Offset(0, 2)),
                  ],
                ),
                child: Row(
                  children: [
                    // Child Avatar & Switcher
                    GestureDetector(
                      onTap: _showProfileDialog,
                      child: Obx(() {
                        final avatar = profileService.activeProfile?.avatar ?? '🧑‍🚀';
                        final name = profileService.activeProfile?.name ?? 'Explorer';
                        final level = progressService.level;

                        return Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.purplePrimary.withOpacity(0.1),
                                border: Border.all(color: AppColors.purplePrimary.withOpacity(0.3), width: 1.5),
                              ),
                              child: Center(
                                child: Text(avatar, style: const TextStyle(fontSize: 24)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      name,
                                      style: AppTextStyles.titleMedium.copyWith(color: AppColors.textPrimary, fontSize: 14),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary, size: 16),
                                  ],
                                ),
                                Text(
                                  "Lvl $level Explorer",
                                  style: const TextStyle(color: AppColors.purplePrimary, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        );
                      }),
                    ),

                    const Spacer(),

                    // Gamification Stats: Stars & Coins
                    Obx(() {
                      final stars = progressService.totalStars;
                      final coins = progressService.coins;

                      return Row(
                        children: [
                          _buildPill("⭐", "$stars", AppColors.gold, onTap: () {
                            HapticUtil.selection();
                            Get.toNamed(AppRoutes.starMall);
                          }),
                          const SizedBox(width: 6),
                          _buildPill("🪙", "$coins", AppColors.warningOrange, onTap: () {
                            HapticUtil.selection();
                            Get.toNamed(AppRoutes.starMall);
                          }),
                        ],
                      );
                    }),

                    const SizedBox(width: 6),

                    // App Pin / Lock Button
                    Obx(() {
                      final pinned = appPin.isPinned.value;
                      return IconButton(
                        onPressed: () {
                          if (pinned) {
                            appPin.promptUnpinDialog();
                          } else {
                            appPin.pinApp();
                          }
                        },
                        icon: Icon(
                          pinned ? Icons.lock_rounded : Icons.lock_outline_rounded,
                          color: pinned ? AppColors.coral : AppColors.purplePrimary,
                          size: 22,
                        ),
                        tooltip: pinned ? 'App Pinned (Tap to unpin)' : 'Pin App',
                      );
                    }),

                    // Parent Zone Button
                    IconButton(
                      onPressed: () {
                        HapticUtil.medium();
                        AudioService.to.playButtonTap();
                        Get.toNamed(AppRoutes.parentZone);
                      },
                      icon: const Icon(Icons.family_restroom_rounded, color: AppColors.textSecondary, size: 24),
                      tooltip: 'Parent Zone',
                    ),
                  ],
                ),
              ),
            ),
          ),
          body: IndexedStack(
            index: _currentIndex,
            children: _tabs,
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: AppColors.bgMid,
              border: Border(top: BorderSide(color: AppColors.borderLight, width: 1)),
              boxShadow: [
                BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, -3)),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(0, "🏠", "Home"),
                    _buildNavItem(1, "📚", "Learn"),
                    _buildNavItem(2, "🎮", "Play"),
                    _buildNavItem(3, "🎨", "Create"),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildPill(String emoji, String text, Color color, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 12)),
            const SizedBox(width: 4),
            Text(
              text,
              style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, String emoji, String label) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => _onTabTapped(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.purplePrimary.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: TextStyle(fontSize: isSelected ? 22 : 18)),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? AppColors.purplePrimary : AppColors.textSecondary,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
