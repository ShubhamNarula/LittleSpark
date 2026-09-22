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

class MissingNumberGame extends StatefulWidget {
  const MissingNumberGame({Key? key}) : super(key: key);

  @override
  State<MissingNumberGame> createState() => _MissingNumberGameState();
}

class _MissingNumberGameState extends State<MissingNumberGame> {
  final Random _random = Random();
  late ConfettiController _confetti;

  int _score = 0;
  int _round = 1;
  final int _totalRounds = 6;
  int? _selectedIdx;
  bool? _isCorrect;

  late List<int?> _sequence;
  late int _missingValue;
  late List<int> _options;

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
    final start = _random.nextInt(15) + 1;
    final missingPos = _random.nextInt(3) + 1; // index 1, 2, or 3
    final seq = <int?>[];

    for (int i = 0; i < 5; i++) {
      if (i == missingPos) {
        seq.add(null);
        _missingValue = start + i;
      } else {
        seq.add(start + i);
      }
    }

    final set = <int>{_missingValue};
    while (set.length < 3) {
      final offset = _random.nextInt(5) - 2;
      final opt = max(1, _missingValue + (offset == 0 ? 1 : offset));
      set.add(opt);
    }

    _sequence = seq;
    _options = set.toList()..shuffle(_random);
    _selectedIdx = null;
    _isCorrect = null;

    TtsService.to.speak("What number is missing in the pattern?");
  }

  void _chooseOption(int index) {
    if (_isCorrect != null) return;

    final opt = _options[index];
    final correct = opt == _missingValue;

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
      TtsService.to.speak("Correct! $_missingValue fits right in!");
    } else {
      HapticUtil.medium();
      TtsService.to.speak("Check the sequence numbers again!");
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
    ProgressService.to.recordGameScore('missing_number', _score);

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("🔢", style: TextStyle(fontSize: 56)),
              const SizedBox(height: 12),
              Text(
                "Math Whiz! 🌟",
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
                    _generateRound();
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
          "Missing Number 🔢",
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
                    "Find the missing number in the sequence:",
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 36),

                  // Row of numbers
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: _sequence.map((val) {
                      final isMissing = val == null;
                      return Container(
                        width: 58,
                        height: 68,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: isMissing ? AppColors.warningOrange.withOpacity(0.15) : AppColors.bgMid,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isMissing ? AppColors.warningOrange : AppColors.borderLight,
                            width: isMissing ? 2.5 : 1.5,
                          ),
                          boxShadow: const [
                            BoxShadow(color: Color(0x06000000), blurRadius: 4, offset: Offset(0, 2)),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            isMissing && _selectedIdx != null && _isCorrect != null && _isCorrect!
                                ? "$_missingValue"
                                : (val != null ? "$val" : "?"),
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: isMissing ? AppColors.warningOrange : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 60),

                  Text(
                    "Tap the correct number:",
                    style: AppTextStyles.titleMedium.copyWith(color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 20),

                  // 3 Options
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
                              colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                            ),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: borderColor, width: isSelected ? 3 : 1),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFF59E0B).withOpacity(0.4),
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
