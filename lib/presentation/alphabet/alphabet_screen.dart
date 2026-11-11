import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../shared/widgets/gradient_app_bar.dart';
import '../shared/widgets/magical_living_background.dart';
import '../shared/widgets/progress_chip_widget.dart';
import 'alphabet_controller.dart';
import 'letter_tracing_screen.dart';
import 'widgets/letter_card_widget.dart';

class AlphabetScreen extends GetView<AlphabetController> {
  const AlphabetScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: MagicalLivingBackground(
        child: Column(
        children: [
          // Gradient Custom App Bar
          Obx(() => GradientAppBar(
                title: "Phonics A to Z 🔤",
                gradient: AppColors.alphabetGradient,
                trailing: ProgressChipWidget(
                  done: controller.visitedLetters.length,
                  total: 26,
                ),
              )),

          // Quick Tracing Practice Banner
          Padding(
            padding: const EdgeInsets.only(left: 12.0, right: 12.0, top: 10.0, bottom: 4.0),
            child: GestureDetector(
              onTap: () {
                Get.to(() => const LetterTracingScreen(initialIndex: 0));
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: AppColors.purpleGradient,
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
                    const Text("✍️", style: TextStyle(fontSize: 26.0)),
                    const SizedBox(width: 12.0),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Practice Letter Tracing",
                            style: AppTextStyles.bodyMediumBold.copyWith(color: Colors.white),
                          ),
                          Text(
                            "Trace uppercase & lowercase A to Z with glowing strokes!",
                            style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withOpacity(0.85), fontSize: 11.0),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 16.0),
                  ],
                ),
              ),
            ),
          ),

          Expanded(
            child: Builder(builder: (ctx) {
              final screenSize = MediaQuery.of(ctx).size;
              final double dynamicRatio = screenSize.height < 680 ? 0.92 : (screenSize.height < 780 ? 0.88 : 0.84);

              return GridView.builder(
                padding: const EdgeInsets.all(12.0),
                physics: const BouncingScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 10.0,
                  mainAxisSpacing: 10.0,
                  childAspectRatio: dynamicRatio,
                ),
                itemCount: controller.letters.length,
                itemBuilder: (ctx, i) {
                  final letter = controller.letters[i];
                  
                  return Obx(() {
                    final isVisited = controller.visitedLetters.contains(letter.letter);
                    return LetterCardWidget(
                      letter: letter,
                      isVisited: isVisited,
                      onTap: () => controller.onLetterTap(letter),
                    );
                  })
                      .animate(delay: (i * 35).ms)
                      .scale(
                        begin: const Offset(0.5, 0.5),
                        duration: 280.ms,
                        curve: Curves.elasticOut,
                      );
                },
              );
            }),
          ),

          // Encouraging Banner at the bottom
          Obx(() {
            final visitedCount = controller.visitedLetters.length;
            if (visitedCount < 26) {
              return Builder(builder: (ctx) {
                final bottomInset = MediaQuery.of(ctx).padding.bottom;
                return Container(
                  margin: EdgeInsets.only(
                    left: 12,
                    right: 12,
                    bottom: 12 + (bottomInset > 0 ? bottomInset : 0.0),
                    top: 4,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16.0),
                    border: Border.all(
                      color: AppColors.gold.withOpacity(0.2),
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    "🌟 Keep going! You've learned $visitedCount/26 letters!",
                    style: AppTextStyles.bodySmallBold.copyWith(color: AppColors.gold),
                    textAlign: TextAlign.center,
                  ),
                );
              });
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
      ),
    );
  }
}
