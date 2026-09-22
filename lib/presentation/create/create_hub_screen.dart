import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_routes.dart';
import '../../core/utils/haptic_util.dart';
import '../../services/audio_service.dart';

class CreateHubScreen extends StatelessWidget {
  const CreateHubScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (Navigator.canPop(context)) ...[
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
                      onPressed: () => Get.back(),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.coral.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text("🎨", style: TextStyle(fontSize: 28)),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Creative Studio",
                        style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 22),
                      ),
                      Text(
                        "Draw, Color & Print Worksheets",
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 1. Art Studio Card
              _buildFeatureCard(
                title: "Art Studio",
                subtitle: "Draw with brushes, neon glow, stamps & glitter!",
                emoji: "🖌️",
                tag: "FREE DRAWING",
                accentColor: const Color(0xFF8B5CF6),
                onTap: () {
                  HapticUtil.medium();
                  AudioService.to.playButtonTap();
                  Get.toNamed(AppRoutes.artStudio);
                },
              ),
              const SizedBox(height: 14),

              // 2. My Art Gallery Card
              _buildFeatureCard(
                title: "My Art Gallery",
                subtitle: "View, rename, edit & celebrate your saved masterpieces!",
                emoji: "🖼️",
                tag: "SAVED ARTWORK",
                accentColor: const Color(0xFFEC4899),
                onTap: () {
                  HapticUtil.medium();
                  AudioService.to.playButtonTap();
                  Get.toNamed(AppRoutes.artGallery);
                },
              ),
              const SizedBox(height: 14),

              // 3. Worksheet Center Card
              _buildFeatureCard(
                title: "Worksheet Center",
                subtitle: "Interactive activities & 100% offline printable PDFs!",
                emoji: "📝",
                tag: "PRINTABLE PDF",
                accentColor: const Color(0xFF0EA5E9),
                onTap: () {
                  HapticUtil.medium();
                  AudioService.to.playButtonTap();
                  Get.toNamed(AppRoutes.worksheetCenter);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required String title,
    required String subtitle,
    required String emoji,
    required String tag,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgMid,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.borderLight, width: 1.2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x06000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: accentColor.withOpacity(0.25), width: 1),
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 32)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      tag,
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: accentColor, letterSpacing: 0.5),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    style: AppTextStyles.displaySmall.copyWith(color: AppColors.textPrimary, fontSize: 18),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.arrow_forward_rounded, color: accentColor, size: 20),
            ),
          ],
        ),
      ),
    ).animate().fadeIn().slideY(begin: 0.1, end: 0);
  }
}
