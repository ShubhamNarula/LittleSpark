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

class BeginningSoundGame extends StatefulWidget {
  const BeginningSoundGame({Key? key}) : super(key: key);

  @override
  State<BeginningSoundGame> createState() => _BeginningSoundGameState();
}

class _BeginningSoundGameState extends State<BeginningSoundGame> {
  final Random _random = Random();
  late ConfettiController _confetti;

  int _score = 0;
  int _round = 1;
  final int _totalRounds = 6;
  int? _selectedIdx;
  bool? _isCorrect;

  static const List<Map<String, dynamic>> _items = [
    {'name': 'Apple', 'emoji': '🍎', 'letter': 'A'},
    {'name': 'Ball', 'emoji': '⚽', 'letter': 'B'},
    {'name': 'Cat', 'emoji': '🐱', 'letter': 'C'},
    {'name': 'Dolphin', 'emoji': '🐬', 'letter': 'D'},
    {'name': 'Elephant', 'emoji': '🐘', 'letter': 'E'},
    {'name': 'Fish', 'emoji': '🐟', 'letter': 'F'},
    {'name': 'Grapes', 'emoji': '🍇', 'letter': 'G'},
    {'name': 'Hat', 'emoji': '🎩', 'letter': 'H'},
    {'name': 'Lion', 'emoji': '🦁', 'letter': 'L'},
    {'name': 'Sun', 'emoji': '☀️', 'letter': 'S'},
  ];

  late Map<String, dynamic> _currentItem;
  late List<String> _options;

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
    _currentItem = _items[(_round - 1) % _items.length];
    final correctLetter = _currentItem['letter'] as String;

    const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    final set = <String>{correctLetter};
    while (set.length < 3) {
      final randChar = alphabet[_random.nextInt(alphabet.length)];
      set.add(randChar);
    }

    _options = set.toList()..shuffle(_random);
    _selectedIdx = null;
    _isCorrect = null;

    TtsService.to.speak("What letter makes the beginning sound of ${_currentItem['name']}?");
  }

  void _chooseOption(int index) {
    if (_isCorrect != null) return;

    final opt = _options[index];
    final correct = opt == _currentItem['letter'];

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
      TtsService.to.speak("Super! $opt is for ${_currentItem['name']}!");
    } else {
      HapticUtil.medium();
      TtsService.to.speak("Listen carefully to the first sound!");
    }

    Future.delayed(const Duration(milliseconds: 1700), () {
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
    ProgressService.to.recordGameScore('beginning_sound', _score);

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("🌟", style: TextStyle(fontSize: 56)),
              const SizedBox(height: 12),
              Text(
                "Sound Master! 🌟",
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
          "Beginning Sound 🗣️",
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
                      border: Border.all(color: AppColors.coral.withOpacity(0.4)),
                      boxShadow: const [
                        BoxShadow(color: Color(0x08000000), blurRadius: 10, offset: Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(_currentItem['emoji'] as String, style: const TextStyle(fontSize: 72)),
                        const SizedBox(height: 10),
                        Text(
                          _currentItem['name'] as String,
                          style: AppTextStyles.displaySmall.copyWith(color: AppColors.textPrimary, fontSize: 26),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "What letter does it start with?",
                          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 50),

                  // 3 letter choices
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(_options.length, (i) {
                      final letter = _options[i];
                      final isSelected = _selectedIdx == i;
                      Color borderColor = Colors.white24;
                      if (isSelected && _isCorrect != null) {
                        borderColor = _isCorrect! ? AppColors.buttonGreen : AppColors.coral;
                      }

                      return GestureDetector(
                        onTap: () => _chooseOption(i),
                        child: Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF6B6B), Color(0xFFEE5253)],
                            ),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: borderColor, width: isSelected ? 3 : 1),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFF6B6B).withOpacity(0.4),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              letter,
                              style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white),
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
