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

class MissingLetterGame extends StatefulWidget {
  const MissingLetterGame({Key? key}) : super(key: key);

  @override
  State<MissingLetterGame> createState() => _MissingLetterGameState();
}

class _MissingLetterGameState extends State<MissingLetterGame> {
  final Random _random = Random();
  late ConfettiController _confetti;

  int _score = 0;
  int _round = 1;
  final int _totalRounds = 6;
  int? _selectedIdx;
  bool? _isCorrect;

  static const List<Map<String, dynamic>> _rounds = [
    {'letters': ['A', 'B', '?', 'D'], 'correct': 'C', 'options': ['C', 'E', 'F']},
    {'letters': ['E', 'F', '?', 'H'], 'correct': 'G', 'options': ['J', 'G', 'M']},
    {'letters': ['I', 'J', '?', 'L'], 'correct': 'K', 'options': ['P', 'H', 'K']},
    {'letters': ['M', 'N', '?', 'P'], 'correct': 'O', 'options': ['Q', 'O', 'S']},
    {'letters': ['R', 'S', '?', 'U'], 'correct': 'T', 'options': ['T', 'V', 'W']},
    {'letters': ['W', 'X', '?', 'Z'], 'correct': 'Y', 'options': ['U', 'Y', 'B']},
  ];

  late Map<String, dynamic> _currentRound;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _loadRound();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _loadRound() {
    _currentRound = _rounds[(_round - 1) % _rounds.length];
    _selectedIdx = null;
    _isCorrect = null;
    TtsService.to.speak("What letter is missing?");
  }

  void _chooseOption(int index) {
    if (_isCorrect != null) return;

    final opt = _currentRound['options'][index] as String;
    final correct = opt == _currentRound['correct'];

    setState(() {
      _selectedIdx = index;
      _isCorrect = correct;
    });

    if (correct) {
      _score += 10;
      HapticUtil.heavy();
      AudioService.to.playBadgeUnlock();
      ProgressService.to.addStar();
      ProgressService.to.addXP(15);
      TtsService.to.speak("Correct! $opt is the missing letter!");
    } else {
      HapticUtil.medium();
      TtsService.to.speak("Keep practicing your alphabet!");
    }

    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      if (_round < _totalRounds) {
        setState(() {
          _round++;
          _loadRound();
        });
      } else {
        _showGameOver();
      }
    });
  }

  void _showGameOver() {
    _confetti.play();
    ProgressService.to.recordGameScore('missing_letter', _score);

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("🔤", style: TextStyle(fontSize: 56)),
              const SizedBox(height: 12),
              Text(
                "Alphabet Star! 🌟",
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
                    _round = 1;
                    _loadRound();
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonGreen,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                ),
                child: const Text("Play Again 🔄", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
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
    final letters = _currentRound['letters'] as List<String>;
    final options = _currentRound['options'] as List<String>;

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
          "Missing Letter 🔤",
          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 20),
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text("Round $_round/$_totalRounds", style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    "Find the missing letter in the row:",
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 36),

                  // Row of letters
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: letters.map((char) {
                      final isMissing = char == '?';
                      return Container(
                        width: 64,
                        height: 72,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          color: isMissing ? AppColors.purplePrimary.withOpacity(0.15) : AppColors.bgMid,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isMissing ? AppColors.purplePrimary : AppColors.borderLight,
                            width: isMissing ? 2.5 : 1.5,
                          ),
                          boxShadow: const [
                            BoxShadow(color: Color(0x06000000), blurRadius: 4, offset: Offset(0, 2)),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            isMissing && _selectedIdx != null && _isCorrect != null && _isCorrect!
                                ? _currentRound['correct'] as String
                                : char,
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: isMissing ? AppColors.purplePrimary : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 60),

                  Text(
                    "Tap the correct letter:",
                    style: AppTextStyles.titleMedium.copyWith(color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 20),

                  // 3 Option buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(options.length, (i) {
                      final opt = options[i];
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
                              colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                            ),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: borderColor, width: isSelected ? 3 : 1),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF8B5CF6).withOpacity(0.4),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              opt,
                              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white),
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
