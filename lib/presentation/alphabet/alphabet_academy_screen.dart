import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_routes.dart';
import '../../core/utils/haptic_util.dart';
import '../../data/datasources/alphabet_data.dart';
import '../../services/audio_service.dart';
import '../../services/tts_service.dart';
import '../../services/progress_service.dart';

class AlphabetAcademyScreen extends StatefulWidget {
  const AlphabetAcademyScreen({Key? key}) : super(key: key);

  @override
  State<AlphabetAcademyScreen> createState() => _AlphabetAcademyScreenState();
}

class _AlphabetAcademyScreenState extends State<AlphabetAcademyScreen> {
  int _selectedLetterIdx = 0;
  bool _isUppercase = true;

  @override
  Widget build(BuildContext context) {
    final letters = AlphabetData.letters;
    final current = letters[_selectedLetterIdx];
    final displayLetter = _isUppercase ? current.letter.toUpperCase() : current.letter.toLowerCase();

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
          onPressed: () => Get.back(),
        ),
        titleSpacing: 0,
        title: Text(
          "Alphabet Academy 🔤",
          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 17),
        ),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.purplePrimary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _isUppercase ? "a" : "A",
                style: const TextStyle(
                  color: AppColors.purplePrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            onPressed: () {
              HapticUtil.selection();
              setState(() => _isUppercase = !_isUppercase);
            },
            tooltip: 'Toggle Case',
          ),
          IconButton(
            icon: const Icon(Icons.star_rounded, color: AppColors.gold, size: 28),
            onPressed: () => Get.toNamed(AppRoutes.starMall),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Horizontal Letter Selector Ribbon
            SizedBox(
              height: 56,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: letters.length,
                itemBuilder: (context, index) {
                  final l = letters[index];
                  final isSelected = index == _selectedLetterIdx;
                  final char = _isUppercase ? l.letter.toUpperCase() : l.letter.toLowerCase();

                  return GestureDetector(
                    onTap: () {
                      HapticUtil.selection();
                      setState(() => _selectedLetterIdx = index);
                    },
                    child: Container(
                      width: 44,
                      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.coral : AppColors.bgMid,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected ? AppColors.coral : AppColors.borderLight,
                          width: isSelected ? 2 : 1,
                        ),
                        boxShadow: const [
                          BoxShadow(color: Color(0x08000000), blurRadius: 4, offset: Offset(0, 2)),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          char,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // Main Active Letter Card
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.bgMid,
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(color: Color(current.colorHex).withOpacity(0.4), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Color(current.colorHex).withOpacity(0.12),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Letter Display & Audio Trigger
                          GestureDetector(
                            onTap: () {
                              HapticUtil.medium();
                              TtsService.to.speak("${current.letter} is for ${current.word}");
                            },
                            child: Hero(
                              tag: 'letter_${current.letter}',
                              child: Text(
                                displayLetter,
                                style: AppTextStyles.displayLarge.copyWith(
                                  fontSize: 96,
                                  color: Color(current.colorHex),
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Word & Emoji
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(current.emoji, style: const TextStyle(fontSize: 44)),
                              const SizedBox(width: 12),
                              Text(
                                current.word,
                                style: AppTextStyles.displaySmall.copyWith(
                                  color: AppColors.textPrimary,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Fun Fact
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: const Color(0xFFFCD34D)),
                            ),
                            child: Text(
                              current.funFact,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF78350F),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Sound Listen Button
                          ElevatedButton.icon(
                            onPressed: () {
                              HapticUtil.selection();
                              AudioService.to.playStar();
                              TtsService.to.speak("${current.letter}, /${current.letter.toLowerCase()}/, ${current.word}");
                              ProgressService.to.addLetterVisit(current.letter);
                            },
                            icon: const Icon(Icons.volume_up_rounded, color: Colors.white),
                            label: const Text("Hear Letter & Phonics 🔊", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.purplePrimary,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            ),
                          ),
                        ],
                      ),
                    ).animate().scale(duration: 300.ms),

                    const SizedBox(height: 20),

                    // Academy Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: _buildActionButton(
                            icon: "✍️",
                            label: "Trace Letter",
                            color: AppColors.buttonGreen,
                            onTap: () {
                              HapticUtil.medium();
                              Get.toNamed(AppRoutes.letterTracing);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildActionButton(
                            icon: "🔍",
                            label: "Find Letter",
                            color: AppColors.coral,
                            onTap: () {
                              HapticUtil.medium();
                              Get.toNamed(AppRoutes.alphabetFind);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildActionButton(
                            icon: "🧩",
                            label: "Build Word",
                            color: const Color(0xFF06B6D4),
                            onTap: () {
                              HapticUtil.medium();
                              Get.toNamed(AppRoutes.wordBuilder);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildActionButton(
                            icon: "🗣️",
                            label: "Phonics Sounds",
                            color: AppColors.lavender,
                            onTap: () {
                              HapticUtil.medium();
                              Get.toNamed(AppRoutes.phonicsAcademy);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withOpacity(0.2),
        foregroundColor: color,
        side: BorderSide(color: color.withOpacity(0.6), width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        elevation: 0,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(icon, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
