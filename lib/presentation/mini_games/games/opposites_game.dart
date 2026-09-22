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

class OppositesGame extends StatefulWidget {
  const OppositesGame({Key? key}) : super(key: key);

  @override
  State<OppositesGame> createState() => _OppositesGameState();
}

class _OppositesGameState extends State<OppositesGame> {
  final Random _random = Random();
  late ConfettiController _confetti;

  int _score = 0;
  int _round = 1;
  final int _totalRounds = 6;

  static const List<Map<String, dynamic>> _pairs = [
    {'word': 'BIG', 'emoji': '🐘', 'opposite': 'SMALL', 'oppEmoji': '🐜', 'distractors': ['HOT', 'FAST']},
    {'word': 'HOT', 'emoji': '☀️', 'opposite': 'COLD', 'oppEmoji': '🍦', 'distractors': ['UP', 'HAPPY']},
    {'word': 'UP', 'emoji': '🎈', 'opposite': 'DOWN', 'oppEmoji': '⚓', 'distractors': ['DAY', 'OLD']},
    {'word': 'FAST', 'emoji': '🐆', 'opposite': 'SLOW', 'oppEmoji': '🐢', 'distractors': ['OPEN', 'TALL']},
    {'word': 'DAY', 'emoji': '🌞', 'opposite': 'NIGHT', 'oppEmoji': '🌙', 'distractors': ['FULL', 'LIGHT']},
    {'word': 'HAPPY', 'emoji': '😄', 'opposite': 'SAD', 'oppEmoji': '😢', 'distractors': ['BIG', 'NEAR']},
  ];

  late Map<String, dynamic> _currentPair;
  late List<String> _options;
  int? _selectedIdx;
  bool? _isCorrect;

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
    _currentPair = _pairs[(_round - 1) % _pairs.length];
    final correct = _currentPair['opposite'] as String;
    final distractors = (_currentPair['distractors'] as List<dynamic>).cast<String>();

    _options = [correct, ...distractors]..shuffle(_random);
    _selectedIdx = null;
    _isCorrect = null;

    TtsService.to.speak("What is the opposite of ${_currentPair['word']}?");
  }

  void _chooseOption(int index) {
    if (_isCorrect != null) return;

    final opt = _options[index];
    final correct = opt == _currentPair['opposite'];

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
      TtsService.to.speak("Correct! $opt is the opposite of ${_currentPair['word']}!");
    } else {
      HapticUtil.medium();
      TtsService.to.speak("Try again!");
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
    ProgressService.to.recordGameScore('opposites_game', _score);

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("↔️", style: TextStyle(fontSize: 56)),
              const SizedBox(height: 12),
              Text(
                "Opposites Whiz! 🌟",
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
                    _loadRound();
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
          "Opposites Challenge ↔️",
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
                      border: Border.all(color: AppColors.coral.withOpacity(0.5)),
                    ),
                    child: Column(
                      children: [
                        Text(_currentPair['emoji'] as String, style: const TextStyle(fontSize: 64)),
                        const SizedBox(height: 8),
                        Text(
                          _currentPair['word'] as String,
                          style: AppTextStyles.displayLarge.copyWith(color: AppColors.coral, fontSize: 32),
                        ),
                        const SizedBox(height: 4),
                        const Text("What is the opposite?", style: TextStyle(color: Colors.white70, fontSize: 14)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // 3 Options
                  Column(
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
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: borderColor, width: isSelected ? 3 : 1),
                          ),
                          child: Center(
                            child: Text(
                              opt,
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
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
