import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/haptic_util.dart';
import '../../data/datasources/vocabulary_data.dart';
import '../../data/models/vocabulary_item_model.dart';
import '../../services/audio_service.dart';
import '../../services/kid_voice_service.dart';
import '../../services/progress_service.dart';
import '../../services/skill_mastery_service.dart';
import '../shared/widgets/gradient_app_bar.dart';

class FirstWordsScreen extends StatefulWidget {
  const FirstWordsScreen({Key? key}) : super(key: key);

  @override
  State<FirstWordsScreen> createState() => _FirstWordsScreenState();
}

class _FirstWordsScreenState extends State<FirstWordsScreen> {
  String _selectedCategory = VocabularyData.categories.first;
  final Map<String, GlobalKey> _catKeys = {};

  void _scrollToCategory(String cat) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _catKeys[cat]?.currentContext;
      if (ctx != null && mounted) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeInOutCubic,
          alignment: 0.5,
        );
      }
    });
  }

  void _onItemTap(VocabularyItem item) {
    HapticUtil.light();
    AudioService.to.playTap();

    KidVoiceService.to.speakWord(item.word, item.simpleSentence);

    ProgressService.to.addXP(10);
    SkillMasteryService.to.recordAttempt(
      skillId: 'vocab_${item.word.toLowerCase()}',
      category: 'vocabulary',
      title: item.word,
      isCorrect: true,
    );

    _showItemDialog(item);
  }

  void _showItemDialog(VocabularyItem item) {
    final color = Color(item.colorHex);

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.0)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 100.0,
                height: 100.0,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: color.withOpacity(0.5), width: 2.0),
                ),
                child: Center(
                  child: Text(
                    item.emoji,
                    style: const TextStyle(fontSize: 54.0),
                  ),
                ),
              ),
              const SizedBox(height: 16.0),
              Text(
                item.word,
                style: AppTextStyles.displaySmall.copyWith(fontSize: 28.0, color: color),
              ),
              const SizedBox(height: 12.0),
              Text(
                item.simpleSentence,
                style: AppTextStyles.bodyMedium.copyWith(color: Colors.white, fontSize: 16.0),
                textAlign: TextAlign.center,
              ),
              if (item.funFact != null) ...[
                const SizedBox(height: 12.0),
                Container(
                  padding: const EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(14.0),
                  ),
                  child: Text(
                    "💡 ${item.funFact!}",
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.gold),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
              const SizedBox(height: 20.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      KidVoiceService.to.speakWord(item.word, item.simpleSentence);
                    },
                    icon: const Icon(Icons.volume_up_rounded, size: 18.0),
                    label: const Text("Listen"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text("Done", style: TextStyle(color: Colors.white70)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentItems = VocabularyData.getByCategory(_selectedCategory);

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Column(
        children: [
          GradientAppBar(
            title: "My First Words 🗣️",
            gradient: AppColors.magicalPurpleGradient,
            showLeading: true,
          ),

          // Category chips
          Container(
            height: 48.0,
            margin: const EdgeInsets.symmetric(vertical: 10.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: VocabularyData.categories.map((cat) {
                  final isSelected = _selectedCategory == cat;
                  final catKey = _catKeys.putIfAbsent(cat, () => GlobalKey());

                  return GestureDetector(
                    key: catKey,
                    onTap: () {
                      HapticUtil.light();
                      setState(() => _selectedCategory = cat);
                      _scrollToCategory(cat);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 8.0),
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.gold : Colors.white10,
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: Center(
                        child: Text(
                          cat,
                          style: TextStyle(
                            fontFamily: 'FredokaOne',
                            color: isSelected ? AppColors.bgDark : Colors.white70,
                            fontSize: 14.0,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Word items grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16.0),
              physics: const BouncingScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14.0,
                mainAxisSpacing: 14.0,
                childAspectRatio: 1.1,
              ),
              itemCount: currentItems.length,
              itemBuilder: (ctx, i) {
                final item = currentItems[i];
                final itemColor = Color(item.colorHex);

                return GestureDetector(
                  onTap: () => _onItemTap(item),
                  child: Container(
                    padding: const EdgeInsets.all(14.0),
                    decoration: BoxDecoration(
                      color: itemColor.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(24.0),
                      border: Border.all(color: itemColor.withOpacity(0.4), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: itemColor.withOpacity(0.15),
                          blurRadius: 10.0,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item.emoji,
                          style: const TextStyle(fontSize: 44.0),
                        ),
                        const SizedBox(height: 8.0),
                        Text(
                          item.word,
                          style: AppTextStyles.bodyLargeBold.copyWith(
                            color: Colors.white,
                            fontSize: 18.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ).animate(delay: (i * 40).ms).scale(duration: 250.ms);
              },
            ),
          ),
        ],
      ),
    );
  }
}
