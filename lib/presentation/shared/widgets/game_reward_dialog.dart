import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../services/ad_service.dart';

/// Unified bright toybox celebration dialog used when completing games & lessons.
class GameRewardDialog extends StatefulWidget {
  final String title;
  final String subtitle;
  final String emoji;
  final int coinsEarned;
  final int starsEarned;
  final VoidCallback onPlayAgain;
  final VoidCallback? onDone;

  const GameRewardDialog({
    super.key,
    required this.title,
    required this.subtitle,
    required this.emoji,
    this.coinsEarned = 15,
    this.starsEarned = 1,
    required this.onPlayAgain,
    this.onDone,
  });

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String emoji,
    int coinsEarned = 15,
    int starsEarned = 1,
    required VoidCallback onPlayAgain,
    VoidCallback? onDone,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => GameRewardDialog(
        title: title,
        subtitle: subtitle,
        emoji: emoji,
        coinsEarned: coinsEarned,
        starsEarned: starsEarned,
        onPlayAgain: onPlayAgain,
        onDone: onDone,
      ),
    );
  }

  @override
  State<GameRewardDialog> createState() => _GameRewardDialogState();
}

class _GameRewardDialogState extends State<GameRewardDialog> {

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.0)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppColors.pastelYellow,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.gold, width: 3),
              ),
              child: Center(
                child: Text(widget.emoji, style: const TextStyle(fontSize: 48)),
              ),
            )
                .animate()
                .scale(begin: const Offset(0.5, 0.5), curve: Curves.elasticOut, duration: 500.ms),
            const SizedBox(height: 14),
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'FredokaOne',
                fontSize: 24,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 18),

            // Pure Joyful Learning Praise Badge (No stars or coins)
            Row(
              children: [
                Expanded(
                  child: _rewardBadge("🎉 Great Job!", "Completed", AppColors.pastelMint, AppColors.mint),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _rewardBadge("🌈 Awesome!", "Keep Going", AppColors.pastelLavender, AppColors.primary),
                ),
              ],
            ),

            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onPlayAgain();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        "Play Again",
                        maxLines: 1,
                        style: TextStyle(fontFamily: 'FredokaOne', fontSize: 15),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      if (widget.onDone != null) {
                        widget.onDone!();
                      } else {
                        Navigator.of(context).pop();
                      }
                      if (Get.isRegistered<AdService>()) {
                        AdService.to.showSmartInterstitial(forceOnCompletion: true);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.mint,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        "Done! ✓",
                        maxLines: 1,
                        style: TextStyle(fontFamily: 'FredokaOne', fontSize: 15),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _rewardBadge(String val, String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              val,
              maxLines: 1,
              style: TextStyle(fontFamily: 'FredokaOne', fontSize: 16, color: fg),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontFamily: 'Nunito', fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
