import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_routes.dart';
import '../../core/utils/haptic_util.dart';
import 'home_controller.dart';
import 'widgets/floating_particles_widget.dart';
import 'widgets/module_card_widget.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<HomeController>()) {
      Get.put(HomeController(), permanent: true);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.refreshProgress();
    });

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Stack(
        children: [
          const FloatingParticlesWidget(),
          
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Header Card with Avatar & Stats
                Obx(() {
                  final avatar = controller.selectedAvatar.value;
                  final level = controller.level.value;
                  final xp = controller.xp.value;
                  final xpNeeded = level * 100;
                  final progressPercent = (xp / xpNeeded).clamp(0.0, 1.0);

                  return Container(
                    margin: const EdgeInsets.only(left: 12.0, right: 12.0, top: 8.0, bottom: 6.0),
                    padding: const EdgeInsets.all(12.0),
                    decoration: BoxDecoration(
                      color: AppColors.bgMid.withOpacity(0.92),
                      borderRadius: BorderRadius.circular(24.0),
                      border: Border.all(color: Colors.white.withOpacity(0.12), width: 1.5),
                      boxShadow: const [
                        BoxShadow(color: Colors.black26, blurRadius: 8.0, offset: Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                HapticUtil.light();
                                Get.toNamed(AppRoutes.profile);
                              },
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    width: 64.0,
                                    height: 64.0,
                                    child: CircularProgressIndicator(
                                      value: progressPercent,
                                      strokeWidth: 4.5,
                                      backgroundColor: Colors.white10,
                                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.lavender),
                                    ),
                                  ),
                                  Container(
                                    width: 52.0,
                                    height: 52.0,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.bgDark,
                                    ),
                                    child: Center(
                                      child: Text(avatar, style: const TextStyle(fontSize: 28.0)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12.0),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "${controller.greetingEmoji} ${controller.greetingText}",
                                    style: AppTextStyles.bodyMediumBold.copyWith(color: Colors.white70),
                                  ),
                                  const SizedBox(height: 2.0),
                                  Row(
                                    children: [
                                      Text(
                                        "Level $level Explorer",
                                        style: AppTextStyles.displaySmall.copyWith(fontSize: 18.0, color: AppColors.gold),
                                      ),
                                      const SizedBox(width: 4.0),
                                      const Text("✨"),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10.0),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildHeaderStatCell("⭐", "${controller.totalStars.value}", AppColors.gold),
                            _buildHeaderStatCell("🪙", "${controller.coins.value}", AppColors.warningOrange),
                            _buildHeaderStatCell("🔥", "${controller.dailyStreak.value}d", AppColors.coral),
                          ],
                        ),
                      ],
                    ),
                  );
                }),

                // Adventure Map Banner
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                  child: GestureDetector(
                    onTap: () {
                      HapticUtil.light();
                      Get.toNamed(AppRoutes.learningMap);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF8B5CF6), Color(0xFF3B82F6)],
                        ),
                        borderRadius: BorderRadius.circular(18.0),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF8B5CF6).withOpacity(0.35),
                            blurRadius: 8.0,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Text("🗺️", style: TextStyle(fontSize: 26.0)),
                          const SizedBox(width: 10.0),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Learning Adventure Map",
                                  style: AppTextStyles.bodyMediumBold.copyWith(color: Colors.white),
                                ),
                                Text(
                                  "Follow the trail through 8 magical learning zones!",
                                  style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withOpacity(0.85), fontSize: 11.0),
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

                // Adaptive "Practice This" Banner (If weak skill exists)
                GetBuilder<HomeController>(
                  builder: (ctl) {
                    final rec = ctl.practiceRecommendation;
                    if (rec == null) return const SizedBox.shrink();

                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: Colors.amber.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          const Text("💪", style: TextStyle(fontSize: 22.0)),
                          const SizedBox(width: 10.0),
                          Expanded(
                            child: Text(
                              "Let's practice '${rec.title}' today! You can do it!",
                              style: AppTextStyles.bodySmallBold.copyWith(color: Colors.amberAccent, fontSize: 12.0),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              if (rec.category == 'alphabet') {
                                Get.toNamed(AppRoutes.alphabet);
                              } else {
                                Get.toNamed(AppRoutes.numbers);
                              }
                            },
                            child: const Text("Practice 🚀", style: TextStyle(color: AppColors.gold, fontSize: 12.0)),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                // Daily Challenge Card
                Obx(() {
                  final info = controller.currentChallengeInfo;
                  if (info == null) return const SizedBox.shrink();

                  final target = controller.dailyChallengeTarget.value;
                  final progress = controller.dailyChallengeProgress.value;
                  final completed = controller.dailyChallengeCompleted.value;
                  final challengeProgress = target > 0 ? (progress / target).clamp(0.0, 1.0) : 0.0;

                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                    padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
                    decoration: BoxDecoration(
                      color: completed
                          ? AppColors.successGreen.withOpacity(0.12)
                          : AppColors.lavender.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16.0),
                      border: Border.all(
                        color: completed
                            ? AppColors.successGreen.withOpacity(0.3)
                            : AppColors.lavender.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          completed ? "✅" : (info['emoji'] as String? ?? "🎯"),
                          style: const TextStyle(fontSize: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                completed ? "Mission Complete! 🎉" : "Today's Mission: ${info['text']}",
                                style: AppTextStyles.bodySmallBold.copyWith(
                                  color: completed ? AppColors.successGreen : Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: challengeProgress,
                                  backgroundColor: Colors.white10,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    completed ? AppColors.successGreen : AppColors.lavender,
                                  ),
                                  minHeight: 4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "$progress/$target",
                          style: AppTextStyles.bodySmallBold.copyWith(
                            color: completed ? AppColors.successGreen : Colors.white60,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
                }),

                // Modules Grid
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                    child: GetBuilder<HomeController>(
                      builder: (_) {
                        final screenSize = MediaQuery.of(context).size;
                        final bottomInset = MediaQuery.of(context).padding.bottom;
                        final double dynamicAspectRatio = screenSize.height < 680
                            ? 1.10
                            : (screenSize.height < 780 ? 1.02 : 0.98);

                        return GridView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.only(bottom: 8.0 + (bottomInset > 0 ? bottomInset : 0.0)),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 10.0,
                            mainAxisSpacing: 10.0,
                            childAspectRatio: dynamicAspectRatio,
                          ),
                          itemCount: controller.modules.length,
                          itemBuilder: (ctx, i) {
                            final module = controller.modules[i];
                            return ModuleCardWidget(module: module)
                                .animate(delay: (i * 40).ms)
                                .slideY(begin: 0.2, duration: 250.ms)
                                .fadeIn(duration: 250.ms);
                          },
                        );
                      },
                    ),
                  ),
                ),

                // Motivational Quote Bar
                Builder(builder: (ctx) {
                  final bottomInset = MediaQuery.of(ctx).padding.bottom;
                  return Container(
                    margin: EdgeInsets.only(
                      left: 12,
                      right: 12,
                      top: 2,
                      bottom: 6 + (bottomInset > 0 ? bottomInset : 0.0),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.gold.withOpacity(0.12)),
                    ),
                    child: Text(
                      controller.dailyQuote,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.gold.withOpacity(0.75),
                        fontStyle: FontStyle.italic,
                        fontSize: 11.0,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderStatCell(String icon, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 5.0),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: color.withOpacity(0.25), width: 1.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 15.0)),
          const SizedBox(width: 6.0),
          Text(
            value,
            style: AppTextStyles.bodySmallBold.copyWith(fontSize: 13.0, color: color),
          ),
        ],
      ),
    );
  }
}
