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

class SimonSaysGame extends StatefulWidget {
  const SimonSaysGame({Key? key}) : super(key: key);

  @override
  State<SimonSaysGame> createState() => _SimonSaysGameState();
}

class _SimonSaysGameState extends State<SimonSaysGame> {
  final Random _random = Random();
  late ConfettiController _confetti;

  final List<int> _sequence = [];
  int _userStep = 0;
  int? _activePad;
  bool _isPlayingSequence = false;
  int _score = 0;

  final List<Map<String, dynamic>> _pads = [
    {'color': const Color(0xFFEF4444), 'name': 'Red', 'emoji': '🔴'},
    {'color': const Color(0xFF10B981), 'name': 'Green', 'emoji': '🟢'},
    {'color': const Color(0xFF3B82F6), 'name': 'Blue', 'emoji': '🔵'},
    {'color': const Color(0xFFF59E0B), 'name': 'Yellow', 'emoji': '🟡'},
  ];

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _startNewGame();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _startNewGame() {
    _sequence.clear();
    _score = 0;
    _nextRound();
  }

  Future<void> _nextRound() async {
    _userStep = 0;
    _sequence.add(_random.nextInt(4));
    setState(() => _isPlayingSequence = true);

    TtsService.to.speak("Watch the pattern!");
    await Future.delayed(const Duration(milliseconds: 1000));

    for (final padIndex in _sequence) {
      if (!mounted) return;
      setState(() => _activePad = padIndex);
      AudioService.to.playButtonTap();
      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      setState(() => _activePad = null);
      await Future.delayed(const Duration(milliseconds: 300));
    }

    if (!mounted) return;
    setState(() => _isPlayingSequence = false);
    TtsService.to.speak("Your turn!");
  }

  void _onPadTapped(int index) {
    if (_isPlayingSequence) return;

    HapticUtil.selection();
    AudioService.to.playButtonTap();

    if (_sequence[_userStep] == index) {
      // Correct step
      _userStep++;
      if (_userStep == _sequence.length) {
        // Completed this round!
        _score += 10;
        HapticUtil.heavy();
        AudioService.to.playBadgeUnlock();
        ProgressService.to.addStar();
        ProgressService.to.addXP(10);
        TtsService.to.speak("Awesome memory!");

        if (_sequence.length >= 6) {
          _showWinDialog();
        } else {
          Future.delayed(const Duration(milliseconds: 1000), _nextRound);
        }
      }
    } else {
      // Mistake
      HapticUtil.medium();
      TtsService.to.speak("Oops! Good try!");
      _showGameOver();
    }
  }

  void _showWinDialog() {
    _confetti.play();
    ProgressService.to.recordGameScore('simon_says', _score);

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("🧠✨", style: TextStyle(fontSize: 56)),
              const SizedBox(height: 12),
              Text(
                "Memory Genius! 🌟",
                style: AppTextStyles.displaySmall.copyWith(color: AppColors.gold, fontSize: 22),
              ),
              const SizedBox(height: 8),
              Text("Score: $_score Points", style: const TextStyle(color: Colors.white, fontSize: 16)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Get.back();
                  _startNewGame();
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

  void _showGameOver() {
    ProgressService.to.recordGameScore('simon_says', _score);

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("💫", style: TextStyle(fontSize: 56)),
              const SizedBox(height: 12),
              Text(
                "Good Effort!",
                style: AppTextStyles.displaySmall.copyWith(color: AppColors.gold, fontSize: 22),
              ),
              const SizedBox(height: 8),
              Text("Score: $_score Points", style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Get.back();
                  _startNewGame();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.purplePrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                ),
                child: const Text("Try Again 🔄", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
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
          "Simon Says 🔴🟢",
          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 20),
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                "Pattern Length: ${_sequence.length}",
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
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _isPlayingSequence ? "Watch Carefully! 👀" : "Repeat the pattern! 👆",
                    style: AppTextStyles.displaySmall.copyWith(
                      color: _isPlayingSequence ? AppColors.gold : AppColors.buttonGreen,
                      fontSize: 22,
                    ),
                  ),
                  const SizedBox(height: 36),

                  // 2x2 Glowing Color Pads
                  SizedBox(
                    width: 280,
                    height: 280,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: 4,
                      itemBuilder: (context, index) {
                        final pad = _pads[index];
                        final isActive = _activePad == index;
                        final color = pad['color'] as Color;

                        return GestureDetector(
                          onTap: () => _onPadTapped(index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            decoration: BoxDecoration(
                              color: isActive ? Colors.white : color,
                              borderRadius: BorderRadius.circular(28),
                              boxShadow: [
                                BoxShadow(
                                  color: color.withOpacity(isActive ? 0.9 : 0.4),
                                  blurRadius: isActive ? 28 : 10,
                                  spreadRadius: isActive ? 6 : 0,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(pad['emoji'] as String, style: const TextStyle(fontSize: 48)),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 36),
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
