import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../data/models/fruit_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../fruits_controller.dart';
import '../../../services/tts_service.dart';
import '../../../core/utils/haptic_util.dart';

class FruitDetailSheet extends StatelessWidget {
  final FruitModel item;

  const FruitDetailSheet({
    Key? key,
    required this.item,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FruitsController>();
    final themeColor = item.isVegetable ? AppColors.mint : AppColors.coral;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgMid,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32.0),
          topRight: Radius.circular(32.0),
        ),
        boxShadow: [
          BoxShadow(color: Color(0x18000000), blurRadius: 24, offset: Offset(0, -4)),
        ],
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.50,
        maxChildSize: 0.95,
        expand: false,
        builder: (ctx, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                // Drag handle bar
                Container(
                  width: 44.0,
                  height: 5.0,
                  margin: const EdgeInsets.only(top: 12.0),
                  decoration: BoxDecoration(
                    color: AppColors.borderLight,
                    borderRadius: BorderRadius.circular(3.0),
                  ),
                ),
                const SizedBox(height: 16.0),

                // Fruit/Veggie Emoji
                Text(
                  item.emoji,
                  style: const TextStyle(fontSize: 90.0),
                )
                    .animate()
                    .scale(
                      begin: const Offset(0.3, 0.3),
                      end: const Offset(1.0, 1.0),
                      duration: 500.ms,
                      curve: Curves.elasticOut,
                    ),
                const SizedBox(height: 12.0),

                // Title
                Text(
                  item.name,
                  style: AppTextStyles.displayLarge.copyWith(
                    fontSize: 36.0,
                    color: themeColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16.0),

                // Row of 3 Chips (Color, Taste, growsOn)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildDetailChip("🎨 ${item.color}", themeColor),
                    const SizedBox(width: 8.0),
                    _buildDetailChip("😋 ${item.taste}", themeColor),
                    const SizedBox(width: 8.0),
                    _buildDetailChip("🌱 ${item.growsOn}", themeColor),
                  ],
                ),
                const SizedBox(height: 20.0),

                // Health Benefit container
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16.0),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                  decoration: BoxDecoration(
                    color: AppColors.mint.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(18.0),
                    border: Border.all(color: AppColors.mint.withOpacity(0.35), width: 1.5),
                  ),
                  child: Row(
                    children: [
                      const Text(
                        "💪",
                        style: TextStyle(fontSize: 28.0),
                      ),
                      const SizedBox(width: 12.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Health Benefit:",
                              style: TextStyle(
                                fontSize: 13.0,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2.0),
                            Text(
                              item.benefit,
                              style: const TextStyle(
                                color: Color(0xFF047857), // Deep emerald
                                fontWeight: FontWeight.bold,
                                fontSize: 15.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20.0),

                // Growth Journey Map
                Text(
                  "Growth Journey 🌱",
                  style: AppTextStyles.titleMedium.copyWith(color: AppColors.textPrimary, fontSize: 16),
                ),
                const SizedBox(height: 10.0),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16.0),
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: AppColors.bgDark,
                    borderRadius: BorderRadius.circular(18.0),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildJourneyStep("🌱", "Seed"),
                      const Icon(Icons.arrow_forward_rounded, color: AppColors.textMuted, size: 20),
                      _buildJourneyStep("🌿", "Plant"),
                      const Icon(Icons.arrow_forward_rounded, color: AppColors.textMuted, size: 20),
                      _buildJourneyStep(item.emoji, item.name),
                    ],
                  ),
                ),
                const SizedBox(height: 20.0),

                // Fun Fact container
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16.0),
                  padding: const EdgeInsets.all(14.0),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(18.0),
                    border: Border.all(color: const Color(0xFFFCD34D)),
                  ),
                  child: Row(
                    children: [
                      const Text("💡", style: TextStyle(fontSize: 22.0)),
                      const SizedBox(width: 10.0),
                      Expanded(
                        child: Text(
                          item.funFact,
                          style: const TextStyle(
                            color: Color(0xFF78350F),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.start,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24.0),

                // TTS audio speak button
                GestureDetector(
                  onTap: () {
                    HapticUtil.light();
                    controller.speak("This is a ${item.name}. It tastes ${item.taste}!");
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 14.0),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: gradientColors,
                      ),
                      borderRadius: BorderRadius.circular(18.0),
                      boxShadow: [
                        BoxShadow(
                          color: gradientColors[0].withOpacity(0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "🔊",
                          style: TextStyle(fontSize: 22.0),
                        ),
                        const SizedBox(width: 8.0),
                        Text(
                          "Hear it!",
                          style: AppTextStyles.bodyLargeBold.copyWith(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32.0),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Color> get gradientColors => item.isVegetable
      ? const [AppColors.mint, Color(0xFF44A08D)]
      : AppColors.fruitsVeggiesGradient;

  Widget _buildDetailChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13.0,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildJourneyStep(String emoji, String stepLabel) {
    return Column(
      children: [
        Text(
          emoji,
          style: const TextStyle(fontSize: 28.0),
        ),
        const SizedBox(height: 4.0),
        Text(
          stepLabel,
          style: TextStyle(
            fontSize: 13.0,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
