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
        margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
        decoration: BoxDecoration(
          color: isCompleted
              ? AppColors.mint.withOpacity(0.12)
              : Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(18.0),
          border: Border.all(
            color: isCompleted
                ? AppColors.mint.withOpacity(0.4)
                : Colors.white.withOpacity(0.1),
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            // Emoji Icon
            Text(
              isClaimed ? "🎉" : (isCompleted ? "🎁" : emoji),
              style: const TextStyle(fontSize: 22.0),
            ),
            const SizedBox(width: 10.0),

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
                              ? "Daily Mission Done!"
                              : (isCompleted ? "Mission Complete! Claim 🎁" : title),
                          style: AppTextStyles.bodySmallBold.copyWith(
                            color: isCompleted ? AppColors.mint : Colors.white,
                            fontSize: 13.0,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        "$current/$target",
                        style: AppTextStyles.bodySmallBold.copyWith(
                          color: isCompleted ? AppColors.mint : Colors.white60,
                          fontSize: 12.0,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5.0),
                  // Slim Progress Bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6.0),
                    child: LinearProgressIndicator(
                      value: progressPercent,
                      minHeight: 5.0,
                      backgroundColor: Colors.white10,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isCompleted ? AppColors.mint : AppColors.gold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10.0),

            // Action Button
            if (!isCompleted)
              GestureDetector(
                onTap: () {
                  HapticUtil.light();
                  Get.toNamed(route);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: const Text(
                    "GO 🚀",
                    style: TextStyle(
                      fontFamily: 'FredokaOne',
                      color: AppColors.gold,
                      fontSize: 11.0,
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
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
                    ),
                    borderRadius: BorderRadius.circular(12.0),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFF59E0B).withOpacity(0.4),
                        blurRadius: 6.0,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Text(
                    "CLAIM 🎁",
                    style: TextStyle(
                      fontFamily: 'FredokaOne',
                      color: Colors.white,
                      fontSize: 11.0,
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
              const Icon(Icons.check_circle_rounded, color: AppColors.mint, size: 20.0),
          ],
        ),
      );
    });
  }
}
