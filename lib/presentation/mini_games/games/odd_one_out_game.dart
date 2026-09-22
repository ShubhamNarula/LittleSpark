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

class OddOneOutGame extends StatefulWidget {
  const OddOneOutGame({Key? key}) : super(key: key);

  @override
  State<OddOneOutGame> createState() => _OddOneOutGameState();
}

class _OddOneOutGameState extends State<OddOneOutGame> {
  final Random _random = Random();
  late ConfettiController _confetti;

  int _score = 0;
  int _round = 1;
  final int _totalRounds = 6;
  int? _selectedIdx;
  bool? _isCorrect;

  static const List<Map<String, dynamic>> _puzzles = [
    {
      'hint': 'Which one is NOT a fruit?',
      'items': ['🍎', '🍌', '🐶', '🍇'],
      'oddIndex': 2,
      'reason': 'Dog is an animal, not a fruit!',
    },
    {
      'hint': 'Which one CANNOT fly in the sky?',
      'items': ['✈️', '🦅', '🚀', '🐢'],
      'oddIndex': 3,
      'reason': 'Turtle crawls on land and swims, but cannot fly!',
    },
    {
      'hint': 'Which one is NOT red?',
      'items': ['🍓', '🍎', '🐸', '🍒'],
      'oddIndex': 2,
      'reason': 'Frog is green, not red!',
    },
    {
      'hint': 'Which one is NOT an animal?',
      'items': ['🦁', '🚗', '🐘', '🐼'],
      'oddIndex': 1,
      'reason': 'Car is a vehicle, not a wild animal!',
    },
    {
      'hint': 'Which one does NOT live in the ocean?',
      'items': ['🐬', '🐙', '🦁', '🐳'],
      'oddIndex': 2,
      'reason': 'Lion lives in the savanna, not in the ocean!',
    },
    {
      'hint': 'Which one is NOT cold and sweet?',
      'items': ['🍦', '🍧', '🍕', '🍨'],
      'oddIndex': 2,
      'reason': 'Pizza is warm and cheesy, not cold sweet ice cream!',
    },
  ];

  late Map<String, dynamic> _currentPuzzle;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _loadPuzzle();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _loadPuzzle() {
    _currentPuzzle = _puzzles[(_round - 1) % _puzzles.length];
    _selectedIdx = null;
    _isCorrect = null;
    TtsService.to.speak(_currentPuzzle['hint'] as String);
  }

  void _chooseItem(int index) {
    if (_isCorrect != null) return;

    final correct = index == _currentPuzzle['oddIndex'];
    setState(() {
      _selectedIdx = index;
      _isCorrect = correct;
    });

    if (correct) {
      _score += 15;
      HapticUtil.heavy();
      AudioService.to.playBadgeUnlock();
      ProgressService.to.addStar();
      ProgressService.to.addXP(15);
      TtsService.to.speak("Spot on! ${_currentPuzzle['reason']}");
    } else {
      HapticUtil.medium();
      TtsService.to.speak("Good try! Look again!");
    }

    Future.delayed(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      if (_round < _totalRounds) {
        setState(() {
          _round++;
          _loadPuzzle();
        });
      } else {
        _showGameOver();
      }
    });
  }

  void _showGameOver() {
    _confetti.play();
    ProgressService.to.recordGameScore('odd_one_out', _score);

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("🔍", style: TextStyle(fontSize: 56)),
              const SizedBox(height: 12),
              Text(
                "Detective Genius! 🔍",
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
                    _loadPuzzle();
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
    final items = _currentPuzzle['items'] as List<String>;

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
          "Odd One Out 🔍",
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
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.bgMid,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.purplePrimary.withOpacity(0.35)),
                      boxShadow: const [
                        BoxShadow(color: Color(0x08000000), blurRadius: 10, offset: Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text("🧩", style: TextStyle(fontSize: 40)),
                        const SizedBox(height: 10),
                        Text(
                          _currentPuzzle['hint'] as String,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.displaySmall.copyWith(color: AppColors.textPrimary, fontSize: 20),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 36),

                  // 4 options in 2x2 grid
                  Expanded(
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.1,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, i) {
                        final isSelected = _selectedIdx == i;
                        Color borderColor = Colors.white24;
                        if (isSelected && _isCorrect != null) {
                          borderColor = _isCorrect! ? AppColors.buttonGreen : AppColors.coral;
                        }

                        return GestureDetector(
                          onTap: () => _chooseItem(i),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.bgMid,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: borderColor, width: isSelected ? 3 : 1.5),
                              boxShadow: const [
                                BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4)),
                              ],
                            ),
                            child: Center(
                              child: Text(items[i], style: const TextStyle(fontSize: 56)),
                            ),
                          ),
                        );
                      },
                    ),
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
