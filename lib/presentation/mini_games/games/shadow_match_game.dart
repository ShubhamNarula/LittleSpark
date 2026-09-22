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

class ShadowMatchGame extends StatefulWidget {
  const ShadowMatchGame({Key? key}) : super(key: key);

  @override
  State<ShadowMatchGame> createState() => _ShadowMatchGameState();
}

class _ShadowMatchGameState extends State<ShadowMatchGame> {
  final Random _random = Random();
  late ConfettiController _confetti;

  int _score = 0;
  int _round = 1;
  final int _totalRounds = 6;
  int? _selectedIdx;
  bool? _isCorrect;

  static const List<Map<String, String>> _items = [
    {'name': 'Elephant', 'emoji': '🐘'},
    {'name': 'Giraffe', 'emoji': '🦒'},
    {'name': 'Lion', 'emoji': '🦁'},
    {'name': 'Monkey', 'emoji': '🐒'},
    {'name': 'Dolphin', 'emoji': '🐬'},
    {'name': 'Rocket', 'emoji': '🚀'},
    {'name': 'Airplane', 'emoji': '✈️'},
    {'name': 'Turtle', 'emoji': '🐢'},
    {'name': 'Butterfly', 'emoji': '🦋'},
  ];

  late Map<String, String> _target;
  late List<Map<String, String>> _options;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _generateRound();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _generateRound() {
    final pool = List<Map<String, String>>.from(_items)..shuffle(_random);
    _target = pool[0];
    final opt1 = pool[1];
    final opt2 = pool[2];

    _options = [_target, opt1, opt2]..shuffle(_random);
    _selectedIdx = null;
    _isCorrect = null;

    TtsService.to.speak("Find the match for this shadow!");
  }

  void _chooseOption(int index) {
    if (_isCorrect != null) return;

    final chosen = _options[index];
    final correct = chosen['name'] == _target['name'];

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
      TtsService.to.speak("Great shadow match! ${_target['name']}!");
    } else {
      HapticUtil.medium();
      TtsService.to.speak("Look closely at the shape and try again!");
    }

    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      if (_round < _totalRounds) {
        setState(() {
          _round++;
          _generateRound();
        });
      } else {
        _showGameOver();
      }
    });
  }

  void _showGameOver() {
    _confetti.play();
    ProgressService.to.recordGameScore('shadow_match', _score);

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("🏆", style: TextStyle(fontSize: 56)),
              const SizedBox(height: 12),
              Text(
                "Shadow Master! 🌟",
                style: AppTextStyles.displaySmall.copyWith(color: AppColors.gold, fontSize: 22),
              ),
              const SizedBox(height: 8),
              Text("Your Score: $_score Points", style: const TextStyle(color: Colors.white, fontSize: 16)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Get.back();
                  setState(() {
                    _score = 0;
                    _round = 1;
                    _generateRound();
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonGreen,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                ),
                child: const Text("Play Again 🔄", style: TextStyle(fontWeight: FontWeight.bold)),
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
          "Shadow Match 👤",
          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 20),
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                "Round $_round/$_totalRounds",
                style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold),
              ),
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
                    "Can you spot the silhouette's friend?",
                    style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
                  ),
                  const SizedBox(height: 24),

                  // Shadow Silhouette Box
                  Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      color: AppColors.bgMid,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.lavender.withOpacity(0.5), width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.lavender.withOpacity(0.2),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Center(
                      child: ColorFiltered(
                        colorFilter: const ColorFilter.mode(Colors.black87, BlendMode.srcIn),
                        child: Text(_target['emoji']!, style: const TextStyle(fontSize: 80)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 48),

                  Text(
                    "Tap the matching colorful item:",
                    style: AppTextStyles.titleMedium.copyWith(color: AppColors.gold),
                  ),
                  const SizedBox(height: 20),

                  // 3 colorful options
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(_options.length, (i) {
                      final item = _options[i];
                      final isSelected = _selectedIdx == i;
                      Color borderColor = Colors.white24;
                      if (isSelected && _isCorrect != null) {
                        borderColor = _isCorrect! ? AppColors.buttonGreen : AppColors.coral;
                      }

                      return GestureDetector(
                        onTap: () => _chooseOption(i),
                        child: Container(
                          width: 92,
                          height: 92,
                          decoration: BoxDecoration(
                            color: AppColors.bgMid,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: borderColor, width: isSelected ? 3 : 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(item['emoji']!, style: const TextStyle(fontSize: 48)),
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
