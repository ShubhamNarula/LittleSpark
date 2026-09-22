import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/haptic_util.dart';
import '../../services/audio_service.dart';
import '../../services/kid_voice_service.dart';
import '../../services/progress_service.dart';
import '../../services/skill_mastery_service.dart';
import '../shared/widgets/gradient_app_bar.dart';

class BodyPart {
  final String name;
  final String emoji;
  final String description;
  final int colorHex;

  const BodyPart({
    required this.name,
    required this.emoji,
    required this.description,
    required this.colorHex,
  });
}

class BodyPartsScreen extends StatefulWidget {
  const BodyPartsScreen({Key? key}) : super(key: key);

  @override
  State<BodyPartsScreen> createState() => _BodyPartsScreenState();
}

class _BodyPartsScreenState extends State<BodyPartsScreen> {
  final Random _random = Random();
  late ConfettiController _confetti;

  bool _isQuizMode = false;
  int _score = 0;
  int _targetIndex = 0;
  int? _selectedCardIndex;
  String _feedbackMessage = '';

  static const List<BodyPart> _parts = [
    BodyPart(name: 'Head', emoji: '👦', description: 'This is your head. Nod up and down!', colorHex: 0xFFEC4899),
    BodyPart(name: 'Eyes', emoji: '👀', description: 'These are your eyes. Blink blink!', colorHex: 0xFF3B82F6),
    BodyPart(name: 'Ears', emoji: '👂', description: 'These are your ears for listening!', colorHex: 0xFFF59E0B),
    BodyPart(name: 'Nose', emoji: '👃', description: 'This is your nose for smelling!', colorHex: 0xFF10B981),
    BodyPart(name: 'Mouth', emoji: '👄', description: 'This is your mouth for singing and smiling!', colorHex: 0xFFEF4444),
    BodyPart(name: 'Hands', emoji: '✋', description: 'These are your hands. Give a big high five!', colorHex: 0xFF8B5CF6),
    BodyPart(name: 'Feet', emoji: '🦶', description: 'These are your feet for jumping and dancing!', colorHex: 0xFF06B6D4),
    BodyPart(name: 'Knees', emoji: '🦵', description: 'These are your knees. Bend down low!', colorHex: 0xFFF97316),
  ];

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    KidVoiceService.to.speak("Let's explore your amazing body!");
  }

  void _onPartTap(int index) {
    HapticUtil.light();
    final part = _parts[index];

    if (_isQuizMode) {
      if (_selectedCardIndex != null) return;

      final isCorrect = index == _targetIndex;
      setState(() {
        _selectedCardIndex = index;
      });

      if (isCorrect) {
        _score += 15;
        HapticUtil.heavy();
        AudioService.to.playStar();
        _confetti.play();
        _feedbackMessage = "🎉 Correct! That's ${part.name}!";

        ProgressService.to.addXP(15);
        ProgressService.to.addStar();
        SkillMasteryService.to.recordAttempt(
          skillId: 'body_${part.name.toLowerCase()}',
          category: 'vocabulary',
          title: 'Body: ${part.name}',
          isCorrect: true,
        );

        KidVoiceService.to.speak("Awesome job! You found the ${part.name}!");

        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) _pickNextQuizTarget();
        });
      } else {
        _feedbackMessage = "✨ Almost! Look for ${part.name}!";
        KidVoiceService.to.speak("Almost! Try once more!");
        SkillMasteryService.to.recordAttempt(
          skillId: 'body_${part.name.toLowerCase()}',
          category: 'vocabulary',
          title: 'Body: ${part.name}',
          isCorrect: false,
        );

        Future.delayed(const Duration(milliseconds: 1400), () {
          if (mounted) {
            setState(() {
              _selectedCardIndex = null;
              _feedbackMessage = '';
            });
          }
        });
      }
    } else {
      AudioService.to.playTap();
      KidVoiceService.to.speak(part.description);
      ProgressService.to.addXP(10);
      _showDetailBottomSheet(part);
    }
  }

  void _pickNextQuizTarget() {
    setState(() {
      _targetIndex = _random.nextInt(_parts.length);
      _selectedCardIndex = null;
      _feedbackMessage = '';
    });
    KidVoiceService.to.speak("Can you find the ${_parts[_targetIndex].name}?");
  }

  void _toggleQuizMode() {
    HapticUtil.light();
    setState(() {
      _isQuizMode = !_isQuizMode;
      _selectedCardIndex = null;
      _feedbackMessage = '';
    });

    if (_isQuizMode) {
      _pickNextQuizTarget();
    } else {
      KidVoiceService.to.speak("Explore mode! Tap any body part to learn!");
    }
  }

  void _showDetailBottomSheet(BodyPart part) {
    final color = Color(part.colorHex);
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24.0),
        decoration: const BoxDecoration(
          color: AppColors.bgMid,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28.0),
            topRight: Radius.circular(28.0),
          ),
          boxShadow: [
            BoxShadow(color: Color(0x18000000), blurRadius: 20, offset: Offset(0, -4)),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 90.0,
              height: 90.0,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
                border: Border.all(color: color.withOpacity(0.4), width: 2.0),
              ),
              child: Center(child: Text(part.emoji, style: const TextStyle(fontSize: 48.0))),
            ),
            const SizedBox(height: 12.0),
            Text(part.name, style: AppTextStyles.displaySmall.copyWith(fontSize: 26.0, color: color)),
            const SizedBox(height: 8.0),
            Text(part.description, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textPrimary, fontSize: 16.0), textAlign: TextAlign.center),
            const SizedBox(height: 20.0),
            ElevatedButton.icon(
              onPressed: () => KidVoiceService.to.speak(part.description),
              icon: const Icon(Icons.volume_up_rounded),
              label: const Text("Hear Again"),
              style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Stack(
        children: [
          Column(
            children: [
              GradientAppBar(
                title: "Body Parts 👦",
                gradient: const [Color(0xFFEC4899), Color(0xFFF97316)],
                showLeading: true,
              ),

              // Game mode switch banner
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _toggleQuizMode,
                      icon: Icon(_isQuizMode ? Icons.explore : Icons.quiz_rounded, size: 18.0),
                      label: Text(_isQuizMode ? "Switch to Explore" : "Play 'Find the Part'"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isQuizMode ? AppColors.mint : AppColors.gold,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
                      ),
                    ),
                    if (_isQuizMode)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12.0),
                          border: Border.all(color: AppColors.gold.withOpacity(0.4)),
                        ),
                        child: Text("Score: $_score ⭐", style: AppTextStyles.bodySmallBold.copyWith(color: AppColors.warningOrange)),
                      ),
                  ],
                ),
              ),

              if (_isQuizMode)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                  padding: const EdgeInsets.all(12.0),
                  decoration: BoxDecoration(
                    color: AppColors.bgMid,
                    borderRadius: BorderRadius.circular(16.0),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Text(
                    "🎯 Find the: ${_parts[_targetIndex].name}!",
                    style: AppTextStyles.displaySmall.copyWith(fontSize: 20.0, color: AppColors.warningOrange),
                    textAlign: TextAlign.center,
                  ),
                ),

              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16.0),
                  physics: const BouncingScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14.0,
                    mainAxisSpacing: 14.0,
                    childAspectRatio: 1.15,
                  ),
                  itemCount: _parts.length,
                  itemBuilder: (ctx, i) {
                    final part = _parts[i];
                    final partColor = Color(part.colorHex);
                    final isSelected = _selectedCardIndex == i;
                    final isCorrect = i == _targetIndex;

                    Color cardBg = AppColors.bgMid;
                    Color borderColor = partColor.withOpacity(0.35);
                    if (_isQuizMode && isSelected) {
                      cardBg = isCorrect ? AppColors.mint.withOpacity(0.15) : AppColors.warningOrange.withOpacity(0.15);
                      borderColor = isCorrect ? AppColors.mint : AppColors.warningOrange;
                    }

                    return GestureDetector(
                      onTap: () => _onPartTap(i),
                      child: Container(
                        padding: const EdgeInsets.all(12.0),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(24.0),
                          border: Border.all(
                            color: borderColor,
                            width: (_isQuizMode && isSelected) ? 2.0 : 1.5,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x08000000),
                              blurRadius: 8.0,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: partColor.withOpacity(0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Text(part.emoji, style: const TextStyle(fontSize: 38.0)),
                            ),
                            const SizedBox(height: 6.0),
                            Text(
                              part.name,
                              style: AppTextStyles.bodyLargeBold.copyWith(color: AppColors.textPrimary, fontSize: 17.0),
                            ),
                          ],
                        ),
                      ),
                    ).animate(delay: (i * 35).ms).scale(duration: 250.ms);
                  },
                ),
              ),

              if (_feedbackMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Text(_feedbackMessage, style: AppTextStyles.bodyLargeBold.copyWith(color: AppColors.mint)),
                ),
            ],
          ),

          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              numberOfParticles: 25,
              colors: const [AppColors.gold, AppColors.mint, AppColors.coral, AppColors.skyBlue],
            ),
          ),
        ],
      ),
    );
  }
}
