import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/audio_service.dart';
import '../../../services/tts_service.dart';
import '../../../services/progress_service.dart';

class SubtractionRaceGame extends StatefulWidget {
  const SubtractionRaceGame({Key? key}) : super(key: key);

  @override
  State<SubtractionRaceGame> createState() => _SubtractionRaceGameState();
}

class _SubtractionRaceGameState extends State<SubtractionRaceGame> {
  final Random _random = Random();
  late ConfettiController _confetti;

  int _score = 0;
  int _rocketProgress = 0; // 0 to 5 boosts
  final int _targetBoosts = 5;

  late int _num1;
  late int _num2;
  late int _correctAnswer;
  late List<int> _options;
  int? _selectedIdx;
  bool? _isCorrect;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _generateQuestion();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _generateQuestion() {
    final a = _random.nextInt(8) + 2;
    final b = _random.nextInt(a - 1) + 1;
    _num1 = a;
    _num2 = b;
    _correctAnswer = _num1 - _num2;

    final set = <int>{_correctAnswer};
    while (set.length < 3) {
      final offset = _random.nextInt(5) - 2;
      final opt = max(0, _correctAnswer + (offset == 0 ? 1 : offset));
      set.add(opt);
    }

    _options = set.toList()..shuffle(_random);
    _selectedIdx = null;
    _isCorrect = null;

    TtsService.to.speak("What is $_num1 minus $_num2?");
  }

  void _chooseOption(int index) {
    if (_isCorrect != null) return;

    final opt = _options[index];
    final correct = opt == _correctAnswer;

    setState(() {
      _selectedIdx = index;
      _isCorrect = correct;
    });

    if (correct) {
      _score += 20;
      _rocketProgress++;
      HapticUtil.heavy();
      AudioService.to.playBadgeUnlock();
      ProgressService.to.addStar();
      ProgressService.to.addXP(15);
      TtsService.to.speak("Rocket booster fired! $_correctAnswer!");
    } else {
      HapticUtil.medium();
      TtsService.to.speak("Check your takeaway subtraction!");
    }

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      if (_rocketProgress >= _targetBoosts) {
        _showFinishLine();
      } else {
        setState(() => _generateQuestion());
      }
    });
  }

  void _showFinishLine() {
    _confetti.play();
    ProgressService.to.recordGameScore('subtraction_race', _score);

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("🚀✨", style: TextStyle(fontSize: 56)),
              const SizedBox(height: 12),
              Text(
                "Mission Reached! 🪐",
                style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 22),
              ),
              const SizedBox(height: 8),
              Text("Score: $_score Points", style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Get.back();
                  setState(() {
                    _score = 0;
                    _rocketProgress = 0;
                    _generateQuestion();
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonGreen,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                ),
                child: const Text("Fly Again 🔄", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  @override
  Widget build(BuildContext context) {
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
          "Subtraction Race 🚀",
          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 20),
        ),
      ),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Space Race Track Progress
                  Container(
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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("🌌 Rocket Orbit", style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 15)),
                            Text("Thrusts: $_rocketProgress/$_targetBoosts", style: const TextStyle(color: AppColors.warningOrange, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: _rocketProgress / _targetBoosts,
                            minHeight: 12,
                            backgroundColor: AppColors.bgLight,
                            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF06B6D4)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Math Question Box
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 36),
                    decoration: BoxDecoration(
                      color: AppColors.bgMid,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: const Color(0xFF06B6D4).withOpacity(0.5), width: 2),
                      boxShadow: const [
                        BoxShadow(color: Color(0x08000000), blurRadius: 12, offset: Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          "$_num1 - $_num2 = ?",
                          style: AppTextStyles.displayLarge.copyWith(color: AppColors.textPrimary, fontSize: 48),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  Text(
                    "Tap the correct answer to thrust:",
                    style: AppTextStyles.titleMedium.copyWith(color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 20),

                  // 3 Option Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(_options.length, (i) {
                      final opt = _options[i];
                      final isSelected = _selectedIdx == i;
                      Color borderColor = Colors.white24;
                      if (isSelected && _isCorrect != null) {
                        borderColor = _isCorrect! ? AppColors.buttonGreen : AppColors.coral;
                      }

                      return GestureDetector(
                        onTap: () => _chooseOption(i),
                        child: Container(
                          width: 88,
                          height: 80,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF06B6D4), Color(0xFF0891B2)],
                            ),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: borderColor, width: isSelected ? 3 : 1),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF06B6D4).withOpacity(0.4),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              "$opt",
                              style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
          ConfettiWidget(
            confettiController: _confetti,
            blastDirectionality: BlastDirectionality.explosive,
            colors: const [AppColors.gold, AppColors.coral, AppColors.buttonGreen],
          ),
        ],
      ),
    );
  }
}
