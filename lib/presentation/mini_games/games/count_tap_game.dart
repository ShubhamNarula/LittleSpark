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

class CountTapGame extends StatefulWidget {
  const CountTapGame({Key? key}) : super(key: key);

  @override
  State<CountTapGame> createState() => _CountTapGameState();
}

class _CountTapGameState extends State<CountTapGame> {
  final Random _random = Random();
  late ConfettiController _confetti;

  int _targetCount = 5;
  int _tappedCount = 0;
  int _round = 1;
  final int _totalRounds = 5;
  String _currentEmoji = '⭐';
  bool _isSuccess = false;

  final List<String> _emojis = ['⭐', '🎈', '🍎', '🐱', '🦋', '🍓', '🚗'];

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
      _targetCount = _random.nextInt(5) + 3; // 3 to 7
      _tappedCount = 0;
      _currentEmoji = _emojis[_random.nextInt(_emojis.length)];
      _isSuccess = false;
    });

    TtsService.to.speak("Tap $_targetCount times!");
  }

  void _onTapObject() {
    if (_isSuccess) return;

    HapticUtil.selection();
    AudioService.to.playButtonTap();

    setState(() {
      _tappedCount++;
    });

    TtsService.to.speak("$_tappedCount");

    if (_tappedCount == _targetCount) {
      // Success!
      HapticUtil.heavy();
      AudioService.to.playBadgeUnlock();
      ProgressService.to.addStar();
      ProgressService.to.addXP(10);
      TtsService.to.speak("Awesome! Exactly $_targetCount!");

      setState(() => _isSuccess = true);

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
    } else if (_tappedCount > _targetCount) {
      HapticUtil.medium();
      TtsService.to.speak("Oops, too many! Let's reset.");
      setState(() => _tappedCount = 0);
    }
  }

  void _showGameOver() {
    _confetti.play();
    ProgressService.to.recordGameScore('count_tap', _totalRounds * 10);

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("🎉", style: TextStyle(fontSize: 56)),
              const SizedBox(height: 12),
              Text(
                "Counting Champion! 🌟",
                style: AppTextStyles.displaySmall.copyWith(color: AppColors.gold, fontSize: 22),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Get.back();
                  setState(() {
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
          "Count & Tap 👆",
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
                      border: Border.all(color: AppColors.purplePrimary.withOpacity(0.35)),
                      boxShadow: const [
                        BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          "Goal: Tap $_targetCount Times!",
                          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 24),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Tapped: $_tappedCount / $_targetCount",
                          style: TextStyle(
                            color: _tappedCount == _targetCount ? AppColors.buttonGreen : AppColors.textSecondary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),

                  // Big Tap Target
                  GestureDetector(
                    onTap: _onTapObject,
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.purplePrimary, Color(0xFF6D28D9)],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.purplePrimary.withOpacity(0.4),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(_currentEmoji, style: const TextStyle(fontSize: 96)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text("Tap me!", style: TextStyle(color: AppColors.textSecondary, fontSize: 16, fontWeight: FontWeight.bold)),

                  const Spacer(),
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
