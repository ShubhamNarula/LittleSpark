import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/haptic_util.dart';
import '../../data/datasources/opposites_data.dart';
import '../../services/audio_service.dart';
import '../../services/tts_service.dart';
import '../../services/progress_service.dart';

class OppositesScreen extends StatefulWidget {
  const OppositesScreen({Key? key}) : super(key: key);

  @override
  State<OppositesScreen> createState() => _OppositesScreenState();
}

class _OppositesScreenState extends State<OppositesScreen> {
  int _activeIdx = 0;

  @override
  Widget build(BuildContext context) {
    final pairs = OppositesData.pairs;
    final current = pairs[_activeIdx];

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
          onPressed: () => Get.back(),
        ),
        title: Text(
          "Opposites Explorer ↔️",
          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 20),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            children: [
              Text(
                "Pair ${_activeIdx + 1} of ${pairs.length}",
                style: AppTextStyles.bodySmallBold.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),

              // Side by side cards
              Row(
                children: [
                  // Card 1
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        HapticUtil.selection();
                        TtsService.to.speak("${current.word1}. ${current.example1}");
                      },
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.bgMid,
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(color: AppColors.coral.withOpacity(0.5), width: 2),
                          boxShadow: const [
                            BoxShadow(color: Color(0x08000000), blurRadius: 10, offset: Offset(0, 4)),
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(current.emoji1, style: const TextStyle(fontSize: 52)),
                            const SizedBox(height: 12),
                            Text(
                              current.word1,
                              style: AppTextStyles.displaySmall.copyWith(color: AppColors.coral, fontSize: 22),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              current.example1,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Card 2
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        HapticUtil.selection();
                        TtsService.to.speak("${current.word2}. ${current.example2}");
                      },
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.bgMid,
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(color: AppColors.buttonGreen.withOpacity(0.5), width: 2),
                          boxShadow: const [
                            BoxShadow(color: Color(0x08000000), blurRadius: 10, offset: Offset(0, 4)),
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(current.emoji2, style: const TextStyle(fontSize: 52)),
                            const SizedBox(height: 12),
                            Text(
                              current.word2,
                              style: AppTextStyles.displaySmall.copyWith(color: AppColors.buttonGreen, fontSize: 22),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              current.example2,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: () {
                  HapticUtil.selection();
                  TtsService.to.speak("${current.word1} is the opposite of ${current.word2}!");
                  ProgressService.to.addXP(5);
                },
                icon: const Icon(Icons.volume_up_rounded, color: Colors.white),
                label: const Text("Listen to Comparison 🔊", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.purplePrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                ),
              ),

              const Spacer(),

              // Navigation between pairs
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton(
                    onPressed: _activeIdx > 0
                        ? () {
                            HapticUtil.selection();
                            setState(() => _activeIdx--);
                          }
                        : null,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.bgMid,
                      side: const BorderSide(color: AppColors.borderLight),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                    child: const Text("Previous", style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
                  ),
                  ElevatedButton(
                    onPressed: _activeIdx < pairs.length - 1
                        ? () {
                            HapticUtil.selection();
                            setState(() => _activeIdx++);
                          }
                        : () {
                            HapticUtil.heavy();
                            AudioService.to.playBadgeUnlock();
                            ProgressService.to.addStar();
                            Get.back();
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.gold,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: Text(
                      _activeIdx < pairs.length - 1 ? "Next Pair" : "Complete 🌟",
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
