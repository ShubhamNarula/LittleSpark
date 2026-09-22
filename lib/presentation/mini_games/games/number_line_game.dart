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

class NumberLineGame extends StatefulWidget {
  const NumberLineGame({Key? key}) : super(key: key);

  @override
  State<NumberLineGame> createState() => _NumberLineGameState();
}

class _NumberLineGameState extends State<NumberLineGame> {
  final Random _random = Random();
  late ConfettiController _confetti;

  int _score = 0;
  int _round = 1;
  final int _totalRounds = 5;

  int _frogPosition = 1;
  int _targetPosition = 6;
  bool _isSuccess = false;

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
    setState(() {
      _frogPosition = _random.nextInt(3) + 1; // 1 - 3
      _targetPosition = _random.nextInt(4) + 6; // 6 - 9
      _isSuccess = false;
    });

    TtsService.to.speak("Help the frog hop to $_targetPosition!");
  }

  void _hopForward() {
    if (_isSuccess || _frogPosition >= 10) return;

    HapticUtil.selection();
    AudioService.to.playButtonTap();

    setState(() {
      _frogPosition++;
    });

    TtsService.to.speak("$_frogPosition");

    if (_frogPosition == _targetPosition) {
      HapticUtil.heavy();
      AudioService.to.playBadgeUnlock();
      ProgressService.to.addStar();
      ProgressService.to.addXP(15);
      _score += 20;

      setState(() => _isSuccess = true);
      TtsService.to.speak("Ribbit! Reached $_targetPosition!");

      Future.delayed(const Duration(milliseconds: 1800), () {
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
  }

  void _hopBackward() {
    if (_isSuccess || _frogPosition <= 0) return;

    HapticUtil.selection();
    AudioService.to.playButtonTap();

    setState(() {
      _frogPosition--;
    });

    TtsService.to.speak("$_frogPosition");
  }

  void _showGameOver() {
    _confetti.play();
    ProgressService.to.recordGameScore('number_line', _score);

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("🐸", style: TextStyle(fontSize: 56)),
              const SizedBox(height: 12),
              Text(
                "Hop Master! 🌟",
                style: AppTextStyles.displaySmall.copyWith(color: AppColors.gold, fontSize: 22),
              ),
              const SizedBox(height: 8),
              Text("Score: $_score Points", style: const TextStyle(color: Colors.white, fontSize: 16)),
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
          "Number Line 🐸",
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
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.bgMid,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.buttonGreen.withOpacity(0.4)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          "Target: Hop to $_targetPosition 🎯",
                          style: AppTextStyles.displaySmall.copyWith(color: AppColors.gold, fontSize: 24),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Current Spot: $_frogPosition",
                          style: const TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),

                  // Number Line Visualization (0 to 10)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: List.generate(11, (idx) {
                        final isFrogHere = _frogPosition == idx;
                        final isTargetHere = _targetPosition == idx;

                        return Container(
                          width: 54,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          child: Column(
                            children: [
                              SizedBox(
                                height: 44,
                                child: Center(
                                  child: isFrogHere
                                      ? const Text("🐸", style: TextStyle(fontSize: 32))
                                      : (isTargetHere ? const Text("🎯", style: TextStyle(fontSize: 24)) : null),
                                ),
                              ),
                              Container(
                                width: 44,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: isFrogHere ? AppColors.buttonGreen : (isTargetHere ? AppColors.gold.withOpacity(0.3) : AppColors.bgMid),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isFrogHere || isTargetHere ? AppColors.gold : Colors.white24,
                                    width: 2,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    "$idx",
                                    style: TextStyle(
                                      color: isFrogHere ? Colors.white : Colors.white70,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),

                  const Spacer(),

                  // Hop controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _hopBackward,
                        icon: const Icon(Icons.arrow_back),
                        label: const Text("Hop Back -1"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.coral,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        ),
                      ),
                      const SizedBox(width: 20),
                      ElevatedButton.icon(
                        onPressed: _hopForward,
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text("Hop Forward +1"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.buttonGreen,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        ),
                      ),
                    ],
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
