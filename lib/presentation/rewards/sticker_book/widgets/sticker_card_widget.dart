import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/haptic_util.dart';
import '../../../../data/models/sticker_model.dart';
import 'sticker_detail_modal.dart';
import 'package:get/get.dart';

class StickerCardWidget extends StatelessWidget {
  final StickerModel sticker;
  final bool isUnlocked;
  final int index;

  const StickerCardWidget({
    Key? key,
    required this.sticker,
    required this.isUnlocked,
    required this.index,
  }) : super(key: key);

  Color _getRarityColor(String rarity) {
    switch (rarity) {
      case 'Legendary':
        return const Color(0xFFF59E0B);
      case 'Epic':
        return const Color(0xFFA855F7);
      case 'Rare':
        return const Color(0xFF3B82F6);
      default:
        return const Color(0xFF10B981);
    }
  }

  void _showDetails() {
    HapticUtil.light();
    Get.dialog(
      StickerDetailModal(
        sticker: sticker,
        isUnlocked: isUnlocked,
      ),
      barrierDismissible: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final rarityColor = _getRarityColor(sticker.rarity);

    return GestureDetector(
      onTap: _showDetails,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          color: isUnlocked
              ? rarityColor.withOpacity(0.12)
              : AppColors.bgMid,
          borderRadius: BorderRadius.circular(22.0),
          border: Border.all(
            color: isUnlocked
                ? rarityColor.withOpacity(0.5)
                : AppColors.borderLight,
            width: isUnlocked ? 2.0 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isUnlocked ? rarityColor.withOpacity(0.15) : const Color(0x06000000),
              blurRadius: 8.0,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Background subtle glow for legendary
            if (isUnlocked && sticker.rarity == 'Legendary')
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22.0),
                    gradient: RadialGradient(
                      colors: [
                        AppColors.gold.withOpacity(0.2),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Emoji Graphic
                  Container(
                    width: 58.0,
                    height: 58.0,
                    decoration: BoxDecoration(
                      color: isUnlocked
                          ? rarityColor.withOpacity(0.2)
                          : AppColors.bgDark,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isUnlocked ? rarityColor.withOpacity(0.3) : AppColors.borderLight,
                      ),
                    ),
                    child: Center(
                      child: isUnlocked
                          ? Text(
                              sticker.emoji,
                              style: const TextStyle(fontSize: 34.0),
                            )
                          : const Icon(
                              Icons.lock_outline_rounded,
                              color: AppColors.textSecondary,
                              size: 24.0,
                            ),
                    ),
                  ),
                  const SizedBox(height: 8.0),

                  // Sticker Title
                  Text(
                    isUnlocked ? sticker.title : "???",
                    style: AppTextStyles.bodySmallBold.copyWith(
                      color: isUnlocked ? AppColors.textPrimary : AppColors.textSecondary,
                      fontSize: 12.0,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2.0),

                  // Rarity Tag
                  Text(
                    isUnlocked ? sticker.rarity : "Locked",
                    style: AppTextStyles.bodySmall.copyWith(
                      color: isUnlocked ? rarityColor : AppColors.textSecondary,
                      fontSize: 10.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            // Top-right star badge for Legendary/Epic
            if (isUnlocked && (sticker.rarity == 'Legendary' || sticker.rarity == 'Epic'))
              Positioned(
                top: 6.0,
                right: 6.0,
                child: Icon(
                  Icons.auto_awesome,
                  color: rarityColor,
                  size: 14.0,
                ),
              ),
          ],
        ),
      ),
    )
        .animate(delay: (index * 25).ms)
        .scale(duration: 250.ms, curve: Curves.easeOutBack)
        .fadeIn(duration: 200.ms);
  }
}
