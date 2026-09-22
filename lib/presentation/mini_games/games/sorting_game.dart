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

class SortingGame extends StatefulWidget {
  const SortingGame({Key? key}) : super(key: key);

  @override
  State<SortingGame> createState() => _SortingGameState();
}

class _SortingGameState extends State<SortingGame> {
  final Random _random = Random();
  late ConfettiController _confetti;

  int _score = 0;
  int _round = 1;
  final int _totalRounds = 6;

  static const List<Map<String, dynamic>> _itemPool = [
    {'name': 'Apple', 'emoji': '🍎', 'category': 'fruit'},
    {'name': 'Lion', 'emoji': '🦁', 'category': 'animal'},
    {'name': 'Banana', 'emoji': '🍌', 'category': 'fruit'},
    {'name': 'Elephant', 'emoji': '🐘', 'category': 'animal'},
    {'name': 'Grapes', 'emoji': '🍇', 'category': 'fruit'},
    {'name': 'Dog', 'emoji': '🐶', 'category': 'animal'},
    {'name': 'Strawberry', 'emoji': '🍓', 'category': 'fruit'},
    {'name': 'Panda', 'emoji': '🐼', 'category': 'animal'},
  ];

  late Map<String, dynamic> _currentItem;
  bool? _isCorrect;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _loadItem();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _loadItem() {
    _currentItem = _itemPool[(_round - 1) % _itemPool.length];
    _isCorrect = null;
    TtsService.to.speak("Where does ${_currentItem['name']} belong?");
  }

  void _chooseCategory(String category) {
    if (_isCorrect != null) return;

    final correct = category == _currentItem['category'];
    setState(() => _isCorrect = correct);

    if (correct) {
      _score += 15;
      HapticUtil.heavy();
      AudioService.to.playBadgeUnlock();
      ProgressService.to.addStar();
      ProgressService.to.addXP(15);
      TtsService.to.speak("Sorted! ${_currentItem['name']} is an $category!");
    } else {
      HapticUtil.medium();
      TtsService.to.speak("Try sorting into the other bin!");
    }

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      if (_round < _totalRounds) {
        setState(() {
          _round++;
          _loadItem();
        });
      } else {
        _showGameOver();
      }
    });
  }

  void _showGameOver() {
    _confetti.play();
    ProgressService.to.recordGameScore('sorting_game', _score);

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("🧺", style: TextStyle(fontSize: 56)),
              const SizedBox(height: 12),
              Text(
                "Sorting Champion! 🌟",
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
                    _loadItem();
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
          "Sorting Bins 🍎🦁",
          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 20),
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text("Item $_round/$_totalRounds", style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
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
                    "Sort the item into the right bin:",
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 36),

                  // Current Item Box
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      color: AppColors.bgMid,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: AppColors.purplePrimary.withOpacity(0.4), width: 2),
                      boxShadow: const [
                        BoxShadow(color: Color(0x08000000), blurRadius: 12, offset: Offset(0, 4)),
                      ],
                    ),
                    child: Center(
                      child: Text(_currentItem['emoji'] as String, style: const TextStyle(fontSize: 72)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _currentItem['name'] as String,
                    style: AppTextStyles.displaySmall.copyWith(color: AppColors.textPrimary, fontSize: 22),
                  ),
                  const Spacer(),

                  // 2 Bins: Fruits vs Animals
                  Row(
                    children: [
                      // Fruit Bin
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _chooseCategory('fruit'),
                          child: Container(
                            height: 140,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                              ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFF59E0B).withOpacity(0.35),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text("🍎", style: TextStyle(fontSize: 48)),
                                SizedBox(height: 8),
                                Text("FRUITS BIN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Animal Bin
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _chooseCategory('animal'),
                          child: Container(
                            height: 140,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF10B981), Color(0xFF059669)],
                              ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF10B981).withOpacity(0.35),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text("🦁", style: TextStyle(fontSize: 48)),
                                SizedBox(height: 8),
                                Text("ANIMALS BIN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                              ],
                            ),
                          ),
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
