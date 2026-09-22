import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/haptic_util.dart';
import '../../data/datasources/life_skills_data.dart';
import '../../services/audio_service.dart';
import '../../services/tts_service.dart';
import '../../services/progress_service.dart';

class LifeSkillsScreen extends StatefulWidget {
  const LifeSkillsScreen({Key? key}) : super(key: key);

  @override
  State<LifeSkillsScreen> createState() => _LifeSkillsScreenState();
}

class _LifeSkillsScreenState extends State<LifeSkillsScreen> {
  final Set<int> _completedHabits = {};

  void _showQuizDialog(LifeSkillLesson lesson, int index) {
    HapticUtil.medium();

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(lesson.emoji, style: const TextStyle(fontSize: 48)),
              const SizedBox(height: 12),
              Text(
                lesson.quiz,
                textAlign: TextAlign.center,
                style: AppTextStyles.titleMedium.copyWith(color: AppColors.textPrimary, fontSize: 16),
              ),
              const SizedBox(height: 20),
              ...List.generate(lesson.options.length, (optIdx) {
                final opt = lesson.options[optIdx];
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back();
                      if (optIdx == lesson.correctIndex) {
                        HapticUtil.heavy();
                        AudioService.to.playBadgeUnlock();
                        ProgressService.to.addStar();
                        ProgressService.to.addXP(15);
                        setState(() => _completedHabits.add(index));
                        TtsService.to.speak("Awesome habit mastery!");
                      } else {
                        HapticUtil.medium();
                        TtsService.to.speak("Good try! Keep learning good habits!");
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.bgDark,
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.borderLight),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(opt, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lessons = LifeSkillsData.lessons;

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
          "Life Skills & Habits 🧼",
          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 20),
        ),
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          physics: const BouncingScrollPhysics(),
          itemCount: lessons.length,
          itemBuilder: (context, index) {
            final lesson = lessons[index];
            final isDone = _completedHabits.contains(index);

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.bgMid,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isDone ? AppColors.buttonGreen : AppColors.borderLight,
                  width: isDone ? 2 : 1,
                ),
                boxShadow: const [
                  BoxShadow(color: Color(0x06000000), blurRadius: 8, offset: Offset(0, 3)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(lesson.emoji, style: const TextStyle(fontSize: 36)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lesson.title,
                              style: AppTextStyles.titleMedium.copyWith(color: AppColors.textPrimary, fontSize: 17),
                            ),
                            Text(
                              lesson.funFact,
                              style: AppTextStyles.bodySmall.copyWith(color: AppColors.warningOrange, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.volume_up_rounded, color: AppColors.purplePrimary),
                        onPressed: () {
                          HapticUtil.selection();
                          TtsService.to.speak("${lesson.title}. ${lesson.tip}");
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    lesson.tip,
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary, height: 1.3),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _showQuizDialog(lesson, index),
                      icon: Icon(isDone ? Icons.check_circle : Icons.emoji_events_rounded, color: Colors.white, size: 18),
                      label: Text(
                        isDone ? "Completed! Review Habit ✅" : "Practice Habit Quiz 🏆",
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDone ? AppColors.buttonGreen : AppColors.purplePrimary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
