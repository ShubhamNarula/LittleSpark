import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../data/models/letter_model.dart';
import '../../../data/models/phonics_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../alphabet_controller.dart';
import '../letter_tracing_screen.dart';
import 'slicing_emoji_widget.dart';
import 'fill_missing_letter_game.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/progress_service.dart';
import '../../../services/skill_mastery_service.dart';
import '../../../services/audio_service.dart';
import '../../../services/kid_voice_service.dart';

class LetterDetailSheet extends StatefulWidget {
  final LetterModel letter;
  final PhonicsModel phonics;

  const LetterDetailSheet({
    Key? key,
    required this.letter,
    required this.phonics,
  }) : super(key: key);

  @override
  State<LetterDetailSheet> createState() => _LetterDetailSheetState();
}

class _LetterDetailSheetState extends State<LetterDetailSheet> {
  int? _selectedQuizIndex;
  bool? _isQuizCorrect;

  void _handleQuizAnswer(int index) {
    if (_selectedQuizIndex != null) return;

    HapticUtil.light();
    final isCorrect = index == widget.phonics.correctQuizIndex;

    setState(() {
      _selectedQuizIndex = index;
      _isQuizCorrect = isCorrect;
    });

    if (isCorrect) {
      AudioService.to.playStar();
      ProgressService.to.addXP(15);
      ProgressService.to.addStar();
      SkillMasteryService.to.recordAttempt(
        skillId: 'letter_${widget.letter.letter.toLowerCase()}_quiz',
        category: 'alphabet',
        title: 'Letter ${widget.letter.letter} Quiz',
        isCorrect: true,
      );
    } else {
      SkillMasteryService.to.recordAttempt(
        skillId: 'letter_${widget.letter.letter.toLowerCase()}_quiz',
        category: 'alphabet',
        title: 'Letter ${widget.letter.letter} Quiz',
        isCorrect: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AlphabetController>();
    final letterColor = Color(widget.letter.colorHex);
    final mastery = SkillMasteryService.to.getMastery('letter_${widget.letter.letter.toLowerCase()}');
    final masteryPercent = mastery?.masteryPercent ?? 40.0;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgMid,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32.0),
          topRight: Radius.circular(32.0),
        ),
        boxShadow: [
          BoxShadow(color: Color(0x18000000), blurRadius: 24, offset: Offset(0, -4)),
        ],
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.90,
        minChildSize: 0.55,
        maxChildSize: 0.95,
        expand: false,
        builder: (ctx, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                // Drag handle bar
                Container(
                  width: 44.0,
                  height: 5.0,
                  margin: const EdgeInsets.only(top: 12.0),
                  decoration: BoxDecoration(
                    color: AppColors.borderLight,
                    borderRadius: BorderRadius.circular(3.0),
                  ),
                ),
                const SizedBox(height: 12.0),

                // Mastery Status Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12.0),
                          border: Border.all(color: AppColors.gold.withOpacity(0.4)),
                        ),
                        child: Row(
                          children: [
                            const Text("🏆", style: TextStyle(fontSize: 14.0)),
                            const SizedBox(width: 4.0),
                            Text(
                              mastery?.tierLabel ?? "Explorer 🧭",
                              style: AppTextStyles.bodySmallBold.copyWith(color: AppColors.warningOrange),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        "${masteryPercent.toInt()}% Mastered",
                        style: AppTextStyles.bodySmallBold.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12.0),

                // Big slicing Emoji (Interactive!)
                GestureDetector(
                  onTap: () {
                    HapticUtil.light();
                    AudioService.to.playTap();
                    controller.speak(widget.letter.word);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.bgDark,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: SlicingEmojiWidget(
                      emoji: widget.letter.emoji,
                      size: 85.0,
                    ),
                  ).animate().scale(
                        begin: const Offset(0.0, 0.0),
                        end: const Offset(1.0, 1.0),
                        duration: 500.ms,
                        curve: Curves.elasticOut,
                      ),
                ),
                const SizedBox(height: 8.0),

                // Huge Letter with soft rotation sway loop
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () {
                        HapticUtil.light();
                        AudioService.to.playTap();
                        controller.speak("Letter ${widget.letter.letter}");
                      },
                      child: Text(
                        widget.letter.letter,
                        style: AppTextStyles.displayLarge.copyWith(
                          fontSize: 90.0,
                          color: letterColor,
                          fontWeight: FontWeight.w900,
                        ),
                      ).animate(onPlay: (c) => c.repeat(reverse: true)).rotate(
                            begin: -0.02,
                            end: 0.02,
                            duration: const Duration(seconds: 2),
                            curve: Curves.easeInOut,
                          ),
                    ),
                    const SizedBox(width: 14.0),
                    GestureDetector(
                      onTap: () {
                        HapticUtil.light();
                        AudioService.to.playTap();
                        controller.speak("${widget.letter.letter} says ${widget.phonics.phoneticSpelling}");
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                        decoration: BoxDecoration(
                          color: letterColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(18.0),
                          border: Border.all(color: letterColor.withOpacity(0.35), width: 1.5),
                        ),
                        child: Column(
                          children: [
                            Text(
                              "Phonics Sound 🔊",
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.phonics.phonicSound,
                              style: TextStyle(
                                fontSize: 24.0,
                                color: letterColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6.0),

                // Lowercase and Uppercase guide
                Text(
                  "${widget.letter.letter.toLowerCase()}   ${widget.letter.letter.toUpperCase()}",
                  style: AppTextStyles.displaySmall.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 16.0),

                // Phonics & Word Story Display
                GestureDetector(
                  onTap: () {
                    HapticUtil.light();
                    AudioService.to.playTap();
                    controller.speak("${widget.letter.letter} is for ${widget.letter.word}. ${widget.phonics.exampleSentence}");
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
                    margin: const EdgeInsets.symmetric(horizontal: 20.0),
                    decoration: BoxDecoration(
                      color: AppColors.bgDark,
                      borderRadius: BorderRadius.circular(20.0),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Column(
                      children: [
                        Text(
                          "${widget.letter.letter} is for ${widget.letter.word}",
                          style: AppTextStyles.bodyExtraLarge.copyWith(
                            color: AppColors.textPrimary,
                            fontSize: 22.0,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6.0),
                        Text(
                          widget.phonics.exampleSentence,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 14.0,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16.0),

                // Interactive Action Buttons Row (Hear Phonics & Trace Letter)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Row(
                    children: [
                      // 1. Phonics Narration Button
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            HapticUtil.light();
                            AudioService.to.playTap();
                            controller.speakPhonicsNarration(widget.phonics);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14.0),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.coral, AppColors.warningOrange],
                              ),
                              borderRadius: BorderRadius.circular(16.0),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.coral.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text("🔊", style: TextStyle(fontSize: 20.0)),
                                const SizedBox(width: 6.0),
                                Text(
                                  "Hear Phonics",
                                  style: AppTextStyles.bodySmallBold.copyWith(color: Colors.white, fontSize: 14.0),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12.0),

                      // 2. Trace This Letter Button
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            HapticUtil.light();
                            AudioService.to.playTap();
                            Get.back();
                            Get.to(() => LetterTracingScreen(
                                  initialIndex: widget.letter.letter.codeUnitAt(0) - 65,
                                ));
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14.0),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.purplePrimary, Color(0xFF6366F1)],
                              ),
                              borderRadius: BorderRadius.circular(16.0),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.purplePrimary.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text("✍️", style: TextStyle(fontSize: 20.0)),
                                const SizedBox(width: 6.0),
                                Text(
                                  "Trace ${widget.letter.letter}",
                                  style: AppTextStyles.bodySmallBold.copyWith(color: Colors.white, fontSize: 14.0),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16.0),

                // 3. Mini Recognition Quiz: "Can you find Apple?"
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20.0),
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: AppColors.bgDark,
                    borderRadius: BorderRadius.circular(20.0),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Text("🎯", style: TextStyle(fontSize: 20.0)),
                          const SizedBox(width: 8.0),
                          Text(
                            "Find the word for '${widget.letter.letter}'",
                            style: AppTextStyles.titleMedium.copyWith(color: AppColors.textPrimary, fontSize: 15),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12.0),
                      Wrap(
                        spacing: 8.0,
                        runSpacing: 8.0,
                        children: List.generate(widget.phonics.quizOptions.length, (index) {
                          final option = widget.phonics.quizOptions[index];
                          final isSelected = _selectedQuizIndex == index;
                          final isCorrect = index == widget.phonics.correctQuizIndex;

                          Color btnColor = AppColors.bgMid;
                          Color textColor = AppColors.textPrimary;
                          Color borderColor = AppColors.borderLight;

                          if (isSelected) {
                            if (isCorrect) {
                              btnColor = AppColors.buttonGreen.withOpacity(0.15);
                              textColor = AppColors.buttonGreen;
                              borderColor = AppColors.buttonGreen;
                            } else {
                              btnColor = AppColors.warningOrange.withOpacity(0.15);
                              textColor = AppColors.warningOrange;
                              borderColor = AppColors.warningOrange;
                            }
                          }

                          return GestureDetector(
                            onTap: () => _handleQuizAnswer(index),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                              decoration: BoxDecoration(
                                color: btnColor,
                                borderRadius: BorderRadius.circular(14.0),
                                border: Border.all(
                                  color: borderColor,
                                  width: isSelected ? 2 : 1,
                                ),
                                boxShadow: const [
                                  BoxShadow(color: Color(0x06000000), blurRadius: 4, offset: Offset(0, 2)),
                                ],
                              ),
                              child: Text(
                                option,
                                style: TextStyle(
                                  color: textColor,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      if (_isQuizCorrect != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 10.0),
                          child: Text(
                            _isQuizCorrect! ? "🌟 Correct! +15 XP" : "✨ Great try! Look at the top image!",
                            style: AppTextStyles.bodySmallBold.copyWith(
                              color: _isQuizCorrect! ? AppColors.buttonGreen : AppColors.warningOrange,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16.0),

                // Fun Fact Container
                GestureDetector(
                  onTap: () {
                    HapticUtil.light();
                    AudioService.to.playTap();
                    controller.speak(widget.letter.funFact);
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20.0),
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7), // Warm pastel amber
                      borderRadius: BorderRadius.circular(18.0),
                      border: Border.all(color: const Color(0xFFFCD34D)),
                    ),
                    child: Row(
                      children: [
                        const Text("💡", style: TextStyle(fontSize: 22.0)),
                        const SizedBox(width: 10.0),
                        Expanded(
                          child: Text(
                            widget.letter.funFact,
                            style: const TextStyle(
                              color: Color(0xFF78350F), // High contrast deep amber brown
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16.0),

                // Solve Puzzle Button
                GestureDetector(
                  onTap: () {
                    HapticUtil.light();
                    AudioService.to.playTap();
                    Get.back();
                    Get.dialog(
                      FillMissingLetterGame(letter: widget.letter),
                      barrierDismissible: false,
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20.0),
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.mint, Color(0xFF059669)],
                      ),
                      borderRadius: BorderRadius.circular(20.0),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.mint.withOpacity(0.35),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("🧩", style: TextStyle(fontSize: 24.0)),
                        const SizedBox(width: 8.0),
                        Text(
                          "Play Spelling Puzzle!",
                          style: AppTextStyles.bodyLargeBold.copyWith(color: Colors.white, fontSize: 16.0),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28.0),
              ],
            ),
          );
        },
      ),
    );
  }
}
