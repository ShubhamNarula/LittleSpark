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

class RhymingMatchGame extends StatefulWidget {
  const RhymingMatchGame({Key? key}) : super(key: key);

  @override
  State<RhymingMatchGame> createState() => _RhymingMatchGameState();
}

class _RhymingMatchGameState extends State<RhymingMatchGame> {
  final Random _random = Random();
  late ConfettiController _confetti;

  int _score = 0;
  int _round = 1;
  final int _totalRounds = 6;
  int? _selectedIdx;
  bool? _isCorrect;

  static const List<Map<String, dynamic>> _pairs = [
    {
      'target': 'CAT',
      'emoji': '🐱',
      'rhyme': 'HAT',
      'rhymeEmoji': '🎩',
      'distractors': [
        {'word': 'DOG', 'emoji': '🐶'},
        {'word': 'SUN', 'emoji': '☀️'},
      ],
    },
    {
      'target': 'STAR',
      'emoji': '⭐',
      'rhyme': 'CAR',
      'rhymeEmoji': '🚗',
      'distractors': [
        {'word': 'MOON', 'emoji': '🌙'},
        {'word': 'BIRD', 'emoji': '🐦'},
      ],
    },
    {
      'target': 'FOX',
      'emoji': '🦊',
      'rhyme': 'BOX',
      'rhymeEmoji': '📦',
      'distractors': [
        {'word': 'LION', 'emoji': '🦁'},
        {'word': 'FISH', 'emoji': '🐟'},
      ],
    },
    {
      'target': 'BEE',
      'emoji': '🐝',
      'rhyme': 'TREE',
      'rhymeEmoji': '🌳',
      'distractors': [
        {'word': 'ANT', 'emoji': '🐜'},
        {'word': 'FROG', 'emoji': '🐸'},
      ],
    },
    {
      'target': 'PIG',
      'emoji': '🐷',
      'rhyme': 'WIG',
      'rhymeEmoji': '🦱',
      'distractors': [
        {'word': 'COW', 'emoji': '🐮'},
        {'word': 'SHEEP', 'emoji': '🐑'},
      ],
    },
    {
      'target': 'BEAR',
      'emoji': '🐻',
      'rhyme': 'PEAR',
      'rhymeEmoji': '🍐',
      'distractors': [
        {'word': 'APPLE', 'emoji': '🍎'},
        {'word': 'GRAPES', 'emoji': '🍇'},
      ],
    },
  ];

  late Map<String, dynamic> _currentPair;
  late List<Map<String, String>> _options;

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
    final correctOpt = {'word': _currentPair['rhyme'] as String, 'emoji': _currentPair['rhymeEmoji'] as String};
    final distractors = (_currentPair['distractors'] as List<dynamic>).cast<Map<String, String>>();

    _options = [correctOpt, ...distractors]..shuffle(_random);
    _selectedIdx = null;
    _isCorrect = null;

    TtsService.to.speak("What rhymes with ${_currentPair['target']}?");
  }

  void _chooseOption(int index) {
    if (_isCorrect != null) return;

    final opt = _options[index];
    final correct = opt['word'] == _currentPair['rhyme'];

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
      TtsService.to.speak("Yes! ${_currentPair['target']} rhymes with ${opt['word']}!");
    } else {
      HapticUtil.medium();
      TtsService.to.speak("Not quite, listen to the ending sound!");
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
    ProgressService.to.recordGameScore('rhyming_match', _score);

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("🎵", style: TextStyle(fontSize: 56)),
              const SizedBox(height: 12),
              Text(
                "Rhyme Master! 🌟",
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
          "Rhyming Match 🎵",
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
                        Text(_currentPair['emoji'] as String, style: const TextStyle(fontSize: 64)),
                        const SizedBox(height: 10),
                        Text(
                          "What rhymes with ${_currentPair['target']}?",
                          textAlign: TextAlign.center,
                          style: AppTextStyles.displaySmall.copyWith(color: AppColors.textPrimary, fontSize: 22),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 48),

                  // 3 Rhyme Choices
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(_options.length, (i) {
                      final item = _options[i];
                      final isSelected = _selectedIdx == i;
                      Color borderColor = AppColors.borderLight;
                      if (isSelected && _isCorrect != null) {
                        borderColor = _isCorrect! ? AppColors.buttonGreen : AppColors.coral;
                      }

                      return GestureDetector(
                        onTap: () => _chooseOption(i),
                        child: Container(
                          width: 96,
                          height: 110,
                          decoration: BoxDecoration(
                            color: AppColors.bgMid,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: borderColor, width: isSelected ? 3 : 1.5),
                            boxShadow: const [
                              BoxShadow(color: Color(0x08000000), blurRadius: 10, offset: Offset(0, 4)),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(item['emoji']!, style: const TextStyle(fontSize: 44)),
                              const SizedBox(height: 8),
                              Text(
                                item['word']!,
                                style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                            ],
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
