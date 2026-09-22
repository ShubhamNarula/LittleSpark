import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/progress_service.dart';

class DailyChallengeCard extends StatelessWidget {
  const DailyChallengeCard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final progress = ProgressService.to;

    return Obx(() {
      final challengeInfo = progress.currentChallengeInfo;
      if (challengeInfo == null) return const SizedBox.shrink();

      final current = progress.dailyChallengeProgress;
      final target = progress.dailyChallengeTarget;
      final isCompleted = progress.dailyChallengeCompleted;
      final isClaimed = progress.dailyChallengeClaimed;
      final progressPercent = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;
      final emoji = challengeInfo['emoji'] as String? ?? '⭐';
      final title = challengeInfo['text'] as String? ?? 'Daily Mission';
      final route = challengeInfo['route'] as String? ?? '/home';

      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: isCompleted ? AppColors.mint.withOpacity(0.08) : AppColors.bgMid,
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(
            color: isCompleted ? AppColors.mint.withOpacity(0.4) : AppColors.borderLight,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isCompleted ? AppColors.mint.withOpacity(0.1) : const Color(0x06000000),
              blurRadius: 10.0,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Emoji Icon container
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (isCompleted ? AppColors.mint : AppColors.purplePrimary).withOpacity(0.12),
              ),
              child: Center(
                child: Text(
                  isClaimed ? "🎉" : (isCompleted ? "🎁" : emoji),
                  style: const TextStyle(fontSize: 20.0),
                ),
              ),
            ),
            const SizedBox(width: 12.0),

            // Content Column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          isClaimed
                              ? "Daily Quest Complete!"
                              : (isCompleted ? "Quest Complete! Claim 🎁" : title),
                          style: AppTextStyles.bodySmallBold.copyWith(
                            color: isCompleted ? AppColors.mint : AppColors.textPrimary,
                            fontSize: 13.0,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        "$current/$target",
                        style: TextStyle(
                          color: isCompleted ? AppColors.mint : AppColors.textSecondary,
                          fontSize: 12.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6.0),
                  // Slim Progress Bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6.0),
                    child: LinearProgressIndicator(
                      value: progressPercent,
                      minHeight: 6.0,
                      backgroundColor: AppColors.bgLight,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isCompleted ? AppColors.mint : AppColors.purplePrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 12.0),

            // Action Button
            if (!isCompleted)
              GestureDetector(
                onTap: () {
                  HapticUtil.light();
                  Get.toNamed(route);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 7.0),
                  decoration: BoxDecoration(
                    color: AppColors.purplePrimary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: const Text(
                    "GO 🚀",
                    style: TextStyle(
                      fontFamily: 'FredokaOne',
                      color: AppColors.purplePrimary,
                      fontSize: 12.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              )
            else if (!isClaimed)
              GestureDetector(
                onTap: () {
                  HapticUtil.medium();
                  progress.claimDailyChallengeReward();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 7.0),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.gold, AppColors.warningOrange],
                    ),
                    borderRadius: BorderRadius.circular(14.0),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.gold.withOpacity(0.4),
                        blurRadius: 8.0,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Text(
                    "CLAIM 🎁",
                    style: TextStyle(
                      fontFamily: 'FredokaOne',
                      color: Colors.white,
                      fontSize: 12.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              )
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .scale(
                    begin: const Offset(0.95, 0.95),
                    end: const Offset(1.05, 1.05),
                    duration: 600.ms,
                  )
            else
              const Icon(Icons.check_circle_rounded, color: AppColors.mint, size: 24.0),
          ],
        ),
      );
    });
  }
}
