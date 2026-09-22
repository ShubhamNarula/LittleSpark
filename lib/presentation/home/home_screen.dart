import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/haptic_util.dart';
import '../../services/audio_service.dart';
import 'home_controller.dart';
import 'widgets/floating_particles_widget.dart';
import 'widgets/module_card_widget.dart';
import 'widgets/daily_challenge_card.dart';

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

    final categories = [
      {'id': 'all', 'label': 'All', 'emoji': '🌟'},
      {'id': 'abc', 'label': 'ABC & Words', 'emoji': '🔤'},
      {'id': 'math', 'label': '123 & Math', 'emoji': '🔢'},
      {'id': 'art', 'label': 'Art & Music', 'emoji': '🎨'},
      {'id': 'games', 'label': 'Games', 'emoji': '🎮'},
      {'id': 'discovery', 'label': 'Discovery', 'emoji': '🐾'},
    ];

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Stack(
        children: [
          const FloatingParticlesWidget(),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Spacious Hero Greeting Header (No duplicate avatar or level card)
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Get.toNamed('/interactive-worksheets');
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${controller.greetingEmoji} ${controller.greetingText}!",
                                style: AppTextStyles.displaySmall.copyWith(
                                  fontSize: 22.0,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "Ready to play and learn today? 🚀",
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 13.0,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Streak Badge
                      Obx(() => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.coral.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.coral.withOpacity(0.3)),
                            ),
                            child: Row(
                              children: [
                                const Text("🔥", style: TextStyle(fontSize: 14)),
                                const SizedBox(width: 4),
                                Text(
                                  "${controller.dailyStreak.value}d",
                                  style: const TextStyle(
                                    color: AppColors.coral,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          )),
                    ],
                  ),
                ),

                // Slim Daily Challenge Mission Card
                const DailyChallengeCard(),

                // Category Filter Pills
                SizedBox(
                  height: 42,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      final catId = cat['id'] as String;

                      return Obx(() {
                        final isSelected = controller.selectedCategory.value == catId;

                        return GestureDetector(
                          onTap: () {
                            HapticUtil.selection();
                            AudioService.to.playButtonTap();
                            controller.setCategory(catId);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.purplePrimary : AppColors.bgMid,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected ? AppColors.purplePrimary : AppColors.borderLight,
                                width: 1.5,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: AppColors.purplePrimary.withOpacity(0.25),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ]
                                  : [
                                      const BoxShadow(
                                        color: Color(0x04000000),
                                        blurRadius: 4,
                                        offset: Offset(0, 1),
                                      ),
                                    ],
                            ),
                            child: Row(
                              children: [
                                Text(cat['emoji'] as String, style: const TextStyle(fontSize: 14)),
                                const SizedBox(width: 6),
                                Text(
                                  cat['label'] as String,
                                  style: TextStyle(
                                    color: isSelected ? Colors.white : AppColors.textPrimary,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                    fontSize: 12,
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

                const SizedBox(height: 6),

                // Modules Grid with Generous Spacing
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Obx(() {
                      final displayModules = controller.filteredModules;
                      final screenSize = MediaQuery.of(context).size;
                      final double dynamicAspectRatio = screenSize.height < 680
                          ? 1.08
                          : (screenSize.height < 780 ? 1.02 : 0.98);

                      return GridView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(top: 6.0, bottom: 12.0),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14.0,
                          mainAxisSpacing: 14.0,
                          childAspectRatio: dynamicAspectRatio,
                        ),
                        itemCount: displayModules.length,
                        itemBuilder: (ctx, i) {
                          final module = displayModules[i];
                          return ModuleCardWidget(module: module)
                              .animate(key: ValueKey("${module.name}_${controller.selectedCategory.value}"))
                              .scale(begin: const Offset(0.92, 0.92), duration: 200.ms, curve: Curves.easeOut)
                              .fadeIn(duration: 200.ms);
                        },
                      );
                    }),
                  ),
                ),

                // Motivational Quote Bar
                Builder(builder: (ctx) {
                  return Container(
                    margin: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.purplePrimary.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.purplePrimary.withOpacity(0.12)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("✨", style: TextStyle(fontSize: 12)),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            controller.dailyQuote,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.purplePrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 11.5,
                            ),
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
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
}
