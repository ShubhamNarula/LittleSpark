import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../shared/widgets/gradient_app_bar.dart';
import 'sticker_book_controller.dart';
import 'widgets/sticker_card_widget.dart';

class StickerBookScreen extends StatelessWidget {
  const StickerBookScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StickerBookController());

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Column(
        children: [
          // Gradient App Bar
          GradientAppBar(
            title: "Sticker Book 🌟",
            gradient: const [Color(0xFF8B5CF6), Color(0xFFD946EF)],
            showLeading: true,
          ),

          // Progress & Album Header Bar
          Obx(() {
            final unlocked = controller.unlockedCount;
            final total = controller.totalCount;
            final percent = controller.progressPercentage;

            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: AppColors.bgMid,
                borderRadius: BorderRadius.circular(22.0),
                border: Border.all(color: AppColors.borderLight),
                boxShadow: const [
                  BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Text("📖", style: TextStyle(fontSize: 22.0)),
                          const SizedBox(width: 8.0),
                          Text(
                            "My Magic Album",
                            style: AppTextStyles.bodyMediumBold.copyWith(
                              color: AppColors.textPrimary,
                              fontFamily: 'FredokaOne',
                            ),
                          ),
                        ],
                      ),
                      Text(
                        "$unlocked / $total Collected",
                        style: AppTextStyles.bodySmallBold.copyWith(
                          color: AppColors.warningOrange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10.0),
                  // Progress Bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10.0),
                    child: LinearProgressIndicator(
                      value: percent,
                      minHeight: 10.0,
                      backgroundColor: AppColors.borderLight,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.gold),
                    ),
                  ),
                ],
              ),
            );
          }),

          // Category Chips Horizontal Scroll
          SizedBox(
            height: 44.0,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              itemCount: controller.categories.length,
              itemBuilder: (ctx, i) {
                final cat = controller.categories[i];
                final label = controller.getCategoryLabel(cat);

                return Obx(() {
                  final isSelected = controller.selectedCategory.value == cat;
                  return GestureDetector(
                    onTap: () => controller.setCategory(cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 8.0),
                      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFFD946EF)])
                            : null,
                        color: isSelected ? null : AppColors.bgMid,
                        borderRadius: BorderRadius.circular(18.0),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFFD946EF)
                              : AppColors.borderLight,
                        ),
                        boxShadow: const [
                          BoxShadow(color: Color(0x04000000), blurRadius: 4, offset: Offset(0, 1)),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          label,
                          style: AppTextStyles.bodySmallBold.copyWith(
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                            fontSize: 12.0,
                          ),
                        ),
                      ),
                    ),
                  );
                });
              },
            ),
          ),

          const SizedBox(height: 10.0),

          // Stickers Grid
          Expanded(
            child: Obx(() {
              final list = controller.filteredStickers;

              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(16.0, 6.0, 16.0, 24.0),
                physics: const BouncingScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10.0,
                  mainAxisSpacing: 10.0,
                  childAspectRatio: 0.82,
                ),
                itemCount: list.length,
                itemBuilder: (ctx, i) {
                  final sticker = list[i];
                  final isUnlocked = controller.isStickerUnlocked(sticker.id);

                  return StickerCardWidget(
                    sticker: sticker,
                    isUnlocked: isUnlocked,
                    index: i,
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
