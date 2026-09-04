import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/haptic_util.dart';
import '../../../../data/models/sticker_model.dart';
import '../../../../services/audio_service.dart';

class StickerUnlockDialog extends StatefulWidget {
  final StickerModel sticker;

  const StickerUnlockDialog({
    Key? key,
    required this.sticker,
  }) : super(key: key);

  @override
  State<StickerUnlockDialog> createState() => _StickerUnlockDialogState();
}

class _StickerUnlockDialogState extends State<StickerUnlockDialog> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _confettiController.play();
    HapticUtil.heavy();
    try {
      if (Get.isRegistered<AudioService>()) {
        AudioService.to.playBadgeUnlock();
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Color _getRarityColor(String rarity) {
    switch (rarity) {
      case 'Legendary':
        return const Color(0xFFF59E0B); // Gold
      case 'Epic':
        return const Color(0xFFA855F7); // Purple
      case 'Rare':
        return const Color(0xFF3B82F6); // Blue
      default:
        return const Color(0xFF10B981); // Emerald Green
    }
  }

  @override
  Widget build(BuildContext context) {
    final sticker = widget.sticker;
    final rarityColor = _getRarityColor(sticker.rarity);

    return Stack(
      alignment: Alignment.center,
      children: [
        Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 360.0),
            padding: const EdgeInsets.all(28.0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.bgMid,
                  AppColors.bgDark,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(32.0),
              border: Border.all(color: rarityColor, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: rarityColor.withOpacity(0.4),
                  blurRadius: 30.0,
                  spreadRadius: 4.0,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header Rarity Tag
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                  decoration: BoxDecoration(
                    color: rarityColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20.0),
                    border: Border.all(color: rarityColor.withOpacity(0.6)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.auto_awesome, color: AppColors.gold, size: 16.0),
                      const SizedBox(width: 6.0),
                      Text(
                        "NEW STICKER UNLOCKED!",
                        style: AppTextStyles.bodySmallBold.copyWith(
                          color: AppColors.gold,
                          letterSpacing: 1.0,
                          fontSize: 12.0,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20.0),

                // Giant Glowing Sticker Avatar
                Container(
                  width: 120.0,
                  height: 120.0,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        rarityColor.withOpacity(0.35),
                        Colors.transparent,
                      ],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      sticker.emoji,
                      style: const TextStyle(fontSize: 70.0),
                    ),
                  ),
                )
                    .animate()
                    .scale(duration: 600.ms, curve: Curves.elasticOut)
                    .shimmer(duration: 1200.ms, color: Colors.white38),

                const SizedBox(height: 16.0),

                // Title
                Text(
                  sticker.title,
                  style: AppTextStyles.displaySmall.copyWith(
                    fontSize: 22.0,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6.0),

                // Rarity indicator
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                  decoration: BoxDecoration(
                    color: rarityColor.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: Text(
                    "${sticker.rarity.toUpperCase()} • ${sticker.category.toUpperCase()}",
                    style: AppTextStyles.bodySmallBold.copyWith(
                      color: rarityColor,
                      fontSize: 11.0,
                    ),
                  ),
                ),
                const SizedBox(height: 12.0),

                // Description
                Text(
                  sticker.description,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white70,
                    fontSize: 13.0,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 24.0),

                // Collect Button
                GestureDetector(
                  onTap: () {
                    HapticUtil.light();
                    Get.back();
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14.0),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [rarityColor, rarityColor.withOpacity(0.8)],
                      ),
                      borderRadius: BorderRadius.circular(20.0),
                      boxShadow: [
                        BoxShadow(
                          color: rarityColor.withOpacity(0.4),
                          blurRadius: 12.0,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        "Put in Sticker Album! ✨",
                        style: AppTextStyles.bodyLargeBold.copyWith(
                          color: AppColors.bgDark,
                          fontSize: 16.0,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Confetti burst
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            numberOfParticles: 40,
            colors: const [
              AppColors.gold,
              AppColors.mint,
              AppColors.coral,
              AppColors.skyBlue,
              Color(0xFFA855F7),
            ],
          ),
        ),
      ],
    );
  }
}
