import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/haptic_util.dart';
import '../../data/datasources/general_knowledge_data.dart';
import '../../services/audio_service.dart';
import '../../services/tts_service.dart';
import '../../services/progress_service.dart';

class GeneralKnowledgeScreen extends StatefulWidget {
  const GeneralKnowledgeScreen({Key? key}) : super(key: key);

  @override
  State<GeneralKnowledgeScreen> createState() => _GeneralKnowledgeScreenState();
}

class _GeneralKnowledgeScreenState extends State<GeneralKnowledgeScreen> {
  int _selectedTopicIdx = 0;

  void _showQuizDialog(GKItem item) {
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
              Text(item.emoji, style: const TextStyle(fontSize: 48)),
              const SizedBox(height: 12),
              Text(
                item.quizQuestion,
                textAlign: TextAlign.center,
                style: AppTextStyles.titleMedium.copyWith(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              ...List.generate(item.quizOptions.length, (optIdx) {
                final opt = item.quizOptions[optIdx];
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back();
                      if (optIdx == item.correctIndex) {
                        HapticUtil.heavy();
                        AudioService.to.playBadgeUnlock();
                        ProgressService.to.addStar();
                        ProgressService.to.addXP(15);
                        TtsService.to.speak("Super! That is right!");
                      } else {
                        HapticUtil.medium();
                        TtsService.to.speak("Good try! The correct answer was ${item.quizOptions[item.correctIndex]}.");
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.purplePrimary.withOpacity(0.12),
                      foregroundColor: AppColors.purplePrimary,
                      side: const BorderSide(color: AppColors.purplePrimary),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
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
    final topics = GeneralKnowledgeData.topics;
    final activeTopic = topics[_selectedTopicIdx];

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
          "My World (GK) 🌍",
          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 20),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Horizontal Topics Ribbon
            SizedBox(
              height: 52,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                itemCount: topics.length,
                itemBuilder: (context, index) {
                  final t = topics[index];
                  final isSelected = index == _selectedTopicIdx;

                  return GestureDetector(
                    onTap: () {
                      HapticUtil.selection();
                      setState(() => _selectedTopicIdx = index);
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.purplePrimary : AppColors.bgMid,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isSelected ? AppColors.purplePrimary : AppColors.borderLight,
                          width: isSelected ? 2 : 1,
                        ),
                        boxShadow: const [
                          BoxShadow(color: Color(0x06000000), blurRadius: 4, offset: Offset(0, 2)),
                        ],
                      ),
                      child: Row(
                        children: [
                          Text(t.emoji, style: const TextStyle(fontSize: 18)),
                          const SizedBox(width: 6),
                          Text(
                            t.title,
                            style: TextStyle(
                              color: isSelected ? Colors.white : AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // Topic Description
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Text(
                    activeTopic.description,
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Topic Items List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                physics: const BouncingScrollPhysics(),
                itemCount: activeTopic.items.length,
                itemBuilder: (context, index) {
                  final item = activeTopic.items[index];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.bgMid,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.borderLight),
                      boxShadow: const [
                        BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(item.emoji, style: const TextStyle(fontSize: 34)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item.name,
                                style: AppTextStyles.titleMedium.copyWith(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.volume_up_rounded, color: AppColors.gold),
                              onPressed: () {
                                HapticUtil.selection();
                                TtsService.to.speak("${item.name}. ${item.fact}");
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.fact,
                          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary, height: 1.3, fontSize: 13),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => _showQuizDialog(item),
                            icon: const Icon(Icons.quiz_rounded, color: AppColors.buttonGreen, size: 18),
                            label: const Text("Take Quick Quiz ❓", style: TextStyle(color: Color(0xFF047857), fontWeight: FontWeight.bold)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.buttonGreen),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
