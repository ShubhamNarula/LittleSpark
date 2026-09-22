import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../shared/widgets/bouncy_button.dart';
import '../../core/utils/haptic_util.dart';
import 'rewards_controller.dart';
import 'widgets/badge_card_widget.dart';

class RewardsScreen extends GetView<RewardsController> {
  const RewardsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.bgDark, AppColors.bgMid],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Back Button & Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  children: [
                    SizedBox(
                      width: 44,
                      height: 44,
                      child: BouncyButton(
                        onTap: () {
                          HapticUtil.light();
                          if (Navigator.of(context).canPop()) {
                            Navigator.of(context).pop();
                          } else {
                            Get.offAllNamed(AppRoutes.home);
                          }
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.bgMid,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.borderLight),
                            boxShadow: const [
                              BoxShadow(color: Color(0x08000000), blurRadius: 4, offset: Offset(0, 2)),
                            ],
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: AppColors.textPrimary,
                            size: 20.0,
                          ),
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Center(
                        child: Text(
                          "My Rewards 🏅",
                          style: TextStyle(
                            fontFamily: 'FredokaOne',
                            fontSize: 24.0,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 44.0), // Spacer equal to back button
                  ],
                ),
              ),

              // Star Summary Section
              Container(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    // Giant Star Emoji
                    const Text(
                      "⭐",
                      style: TextStyle(fontSize: 80.0),
                    )
                        .animate(onPlay: (c) => c.repeat())
                        .shimmer(duration: const Duration(seconds: 2)),
                    const SizedBox(height: 8.0),

                    // Star Count
                    Obx(() => Text(
                          "${controller.totalStars.value}",
                          style: AppTextStyles.displayLarge.copyWith(
                            fontSize: 64.0,
                            color: AppColors.gold,
                          ),
                        )),
                    const Text(
                      "Total Stars Earned",
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 15.0,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16.0),

                    // Progress Slider towards Legend status
                    Obx(() {
                      final stars = controller.totalStars.value;
                      final double progressVal = (stars / 100.0).clamp(0.0, 1.0);
                      return Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(5.0),
                            child: LinearProgressIndicator(
                              value: progressVal,
                              backgroundColor: AppColors.borderLight,
                              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.gold),
                              minHeight: 10.0,
                            ),
                          ),
                          const SizedBox(height: 6.0),
                          Text(
                            "$stars/100 stars to LittleSpark Legend 💎",
                            style: AppTextStyles.bodySmall.copyWith(
                              fontSize: 14.0, // Minimum 14sp restriction
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),

              // Sticker Book Navigation Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: GestureDetector(
                  onTap: () {
                    HapticUtil.light();
                    Get.toNamed(AppRoutes.stickerBook);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF8B5CF6), Color(0xFFD946EF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20.0),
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
                        const Text("📖", style: TextStyle(fontSize: 32.0)),
                        const SizedBox(width: 14.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Magic Sticker Book ✨",
                                style: AppTextStyles.bodyMediumBold.copyWith(
                                  color: Colors.white,
                                  fontFamily: 'FredokaOne',
                                  fontSize: 16.0,
                                ),
                              ),
                              const SizedBox(height: 2.0),
                              Text(
                                "Collect special animated stickers & complete albums!",
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: Colors.white.withOpacity(0.85),
                                  fontSize: 11.0,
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
              ),

              const Divider(color: AppColors.borderLight, height: 1.0),

              // Badges Grid Section Header
              Padding(
                padding: const EdgeInsets.only(left: 16.0, top: 12.0, right: 16.0),
                child: Text(
                  "My Badges 🏅",
                  style: AppTextStyles.bodyExtraLarge.copyWith(fontSize: 20.0, color: AppColors.textPrimary),
                ),
              ),

              Expanded(
                child: Builder(builder: (context) {
                  final screenSize = MediaQuery.of(context).size;
                  final bottomInset = MediaQuery.of(context).padding.bottom;
                  final double dynamicRatio = screenSize.height < 680
                      ? 1.05
                      : (screenSize.height < 780 ? 1.0 : 0.95);

                  return GridView.builder(
                    padding: EdgeInsets.only(
                      left: 16.0,
                      right: 16.0,
                      top: 16.0,
                      bottom: 20.0 + (bottomInset > 0 ? bottomInset : 0.0),
                    ),
                    physics: const BouncingScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12.0,
                      mainAxisSpacing: 12.0,
                      childAspectRatio: dynamicRatio,
                    ),
                  itemCount: controller.badges.length,
                  itemBuilder: (ctx, i) {
                    final badge = controller.badges[i];
                    
                    return Obx(() {
                      final isUnlocked = controller.unlockedBadges.contains(badge.id);
                      return BadgeCardWidget(
                        badge: badge,
                        isUnlocked: isUnlocked,
                      );
                    });
                  },
                );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
