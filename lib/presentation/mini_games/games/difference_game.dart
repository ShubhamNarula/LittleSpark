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

class DifferenceGame extends StatefulWidget {
  const DifferenceGame({Key? key}) : super(key: key);

  @override
  State<DifferenceGame> createState() => _DifferenceGameState();
}

class _DifferenceGameState extends State<DifferenceGame> {
  final Random _random = Random();
  late ConfettiController _confetti;

  int _score = 0;
  int _round = 1;
  final int _totalRounds = 5;

  late List<String> _sceneA;
  late List<String> _sceneB;
  late int _diffIndex;
  int? _tappedIdx;
  bool? _isCorrect;

  static const List<String> _pool = ['🌞', '🌳', '🏡', '🚗', '🐶', '🐱', '🌸', '🎈', '⭐'];

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _generateScene();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _generateScene() {
    final shuffled = List<String>.from(_pool)..shuffle(_random);
    _sceneA = shuffled.sublist(0, 4);
    _sceneB = List<String>.from(_sceneA);

    _diffIndex = _random.nextInt(4);
    // Change item at _diffIndex in sceneB
    String replacement = '🍦';
    for (final item in _pool) {
      if (!_sceneA.contains(item)) {
        replacement = item;
        break;
      }
    }
    _sceneB[_diffIndex] = replacement;

    _tappedIdx = null;
    _isCorrect = null;

    TtsService.to.speak("Find the item that is different on the right side!");
  }

  void _onTapDifference(int index) {
    if (_isCorrect != null) return;

    final correct = index == _diffIndex;
    setState(() {
      _tappedIdx = index;
      _isCorrect = correct;
    });

    if (correct) {
      _score += 20;
      HapticUtil.heavy();
      AudioService.to.playBadgeUnlock();
      ProgressService.to.addStar();
      ProgressService.to.addXP(15);
      TtsService.to.speak("Sharp eyes! You found the difference!");
    } else {
      HapticUtil.medium();
      TtsService.to.speak("Look closely between both sides!");
    }

    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      if (_round < _totalRounds) {
        setState(() {
          _round++;
          _generateScene();
        });
      } else {
        _showGameOver();
      }
    });
  }

  void _showGameOver() {
    _confetti.play();
    ProgressService.to.recordGameScore('difference_game', _score);

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("🔎✨", style: TextStyle(fontSize: 56)),
              const SizedBox(height: 12),
              Text(
                "Sharp Eyes! 🔎",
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
                    _generateScene();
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
          "Find The Difference 🔎",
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
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    "Tap the changed item on the RIGHT panel:",
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 24),

                  Expanded(
                    child: Row(
                      children: [
                        // Left Scene (Reference)
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.bgMid,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: AppColors.lavender.withOpacity(0.3)),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: _sceneA.map((emoji) {
                                return Text(emoji, style: const TextStyle(fontSize: 44));
                              }).toList(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),

                        // Right Scene (Interactive)
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.bgMid,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: AppColors.gold.withOpacity(0.4), width: 1.5),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: List.generate(_sceneB.length, (idx) {
                                final emoji = _sceneB[idx];
                                final isSelected = _tappedIdx == idx;
                                Color border = Colors.transparent;
                                if (isSelected && _isCorrect != null) {
                                  border = _isCorrect! ? AppColors.buttonGreen : AppColors.coral;
                                }

                                return GestureDetector(
                                  onTap: () => _onTapDifference(idx),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(color: border, width: 3),
                                    ),
                                    padding: const EdgeInsets.all(4),
                                    child: Text(emoji, style: const TextStyle(fontSize: 44)),
                                  ),
                                );
                              }),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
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
