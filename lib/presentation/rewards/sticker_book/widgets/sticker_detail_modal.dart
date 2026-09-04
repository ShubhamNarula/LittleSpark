import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/haptic_util.dart';
import '../../../../data/models/sticker_model.dart';

class StickerDetailModal extends StatelessWidget {
  final StickerModel sticker;
  final bool isUnlocked;

  const StickerDetailModal({
    Key? key,
    required this.sticker,
    required this.isUnlocked,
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

  @override
  Widget build(BuildContext context) {
    final rarityColor = _getRarityColor(sticker.rarity);

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 360.0),
        padding: const EdgeInsets.all(28.0),
        decoration: BoxDecoration(
          color: AppColors.bgMid,
          borderRadius: BorderRadius.circular(32.0),
          border: Border.all(
            color: isUnlocked ? rarityColor.withOpacity(0.8) : Colors.white24,
            width: 2.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isUnlocked ? rarityColor.withOpacity(0.3) : Colors.black45,
              blurRadius: 24.0,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Rarity Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 4.0),
              decoration: BoxDecoration(
                color: isUnlocked ? rarityColor.withOpacity(0.2) : Colors.white10,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(
                  color: isUnlocked ? rarityColor.withOpacity(0.5) : Colors.white24,
                ),
              ),
              child: Text(
                isUnlocked
                    ? "${sticker.rarity.toUpperCase()} STICKER"
                    : "🔒 LOCKED STICKER",
                style: AppTextStyles.bodySmallBold.copyWith(
                  color: isUnlocked ? rarityColor : Colors.white54,
                  letterSpacing: 1.0,
                  fontSize: 11.0,
                ),
              ),
            ),
            const SizedBox(height: 20.0),

            // Sticker Graphic
            Container(
              width: 110.0,
              height: 110.0,
              decoration: BoxDecoration(
                color: isUnlocked ? rarityColor.withOpacity(0.2) : Colors.white.withOpacity(0.05),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isUnlocked ? rarityColor.withOpacity(0.4) : Colors.white12,
                  width: 2.0,
                ),
              ),
              child: Center(
                child: isUnlocked
                    ? Text(sticker.emoji, style: const TextStyle(fontSize: 64.0))
                    : const Icon(Icons.lock_rounded, color: Colors.white30, size: 48.0),
              ),
            )
                .animate(target: isUnlocked ? 1.0 : 0.0)
                .scale(duration: 400.ms, curve: Curves.easeOutBack),

            const SizedBox(height: 16.0),

            // Title
            Text(
              isUnlocked ? sticker.title : "??? Locked ???",
              style: AppTextStyles.displaySmall.copyWith(
                fontSize: 22.0,
                color: isUnlocked ? Colors.white : Colors.white60,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10.0),

            // Description
            Text(
              isUnlocked
                  ? sticker.description
                  : "Complete daily challenges, learn alphabet letters, and play mini-games to unlock this mystery sticker!",
              style: AppTextStyles.bodySmall.copyWith(
                color: Colors.white70,
                fontSize: 13.0,
                height: 1.45,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 24.0),

            // Close Button
            GestureDetector(
              onTap: () {
                HapticUtil.light();
                Get.back();
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(color: Colors.white24),
                ),
                child: Center(
                  child: Text(
                    "Back to Album",
                    style: AppTextStyles.bodyMediumBold.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
