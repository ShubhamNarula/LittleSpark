import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/audio_service.dart';
import '../home_controller.dart';

class ModuleCardWidget extends StatelessWidget {
  final ModuleInfo module;

  const ModuleCardWidget({
    Key? key,
    required this.module,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isNew = module.progress < 0.1;
    final primaryColor = module.colors.isNotEmpty ? module.colors[0] : AppColors.purplePrimary;

    return GestureDetector(
      onTap: () {
        HapticUtil.light();
        AudioService.to.playTap();
        Get.toNamed(module.route);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: AppColors.bgMid,
          borderRadius: BorderRadius.circular(22.0),
          border: Border.all(color: primaryColor.withOpacity(0.18), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.12),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
            const BoxShadow(
              color: Color(0x06000000),
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Top Accent Glow Strip
            Positioned(
              top: 0,
              left: 20,
              right: 20,
              height: 4,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: module.colors),
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(4)),
                ),
              ),
            ),

            // Card Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 2),
                  // Emoji in pastel circle
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: primaryColor.withOpacity(0.12),
                    ),
                    child: Center(
                      child: Text(
                        module.emoji,
                        style: const TextStyle(fontSize: 32.0),
                      )
                          .animate(onPlay: (c) => c.repeat(reverse: true))
                          .moveY(
                            begin: 0.0,
                            end: -3.0,
                            duration: const Duration(seconds: 2),
                            curve: Curves.easeInOut,
                          ),
                    ),
                  ),
                  const SizedBox(height: 10.0),

                  // Module Name
                  Text(
                    module.name,
                    style: AppTextStyles.bodyMediumBold.copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 14.0,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8.0),

                  // Progress Bar & Percentage
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6.0),
                          child: LinearProgressIndicator(
                            value: module.progress,
                            backgroundColor: AppColors.bgLight,
                            valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                            minHeight: 6.0,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Text(
                        "${(module.progress * 100).toInt()}%",
                        style: TextStyle(
                          fontSize: 11.0,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // "NEW" Badge
            if (isNew)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.gold, AppColors.warningOrange],
                    ),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.gold.withOpacity(0.4),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Text(
                    "NEW",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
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
