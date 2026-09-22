import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:confetti/confetti.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/haptic_util.dart';
import '../../services/audio_service.dart';
import '../../services/tts_service.dart';
import '../../services/progress_service.dart';

class WordBuilderScreen extends StatefulWidget {
  const WordBuilderScreen({Key? key}) : super(key: key);

  @override
  State<WordBuilderScreen> createState() => _WordBuilderScreenState();
}

class _WordBuilderScreenState extends State<WordBuilderScreen> {
  late ConfettiController _confettiController;

  final List<Map<String, dynamic>> _wordList = [
    {'word': 'CAT', 'emoji': '🐱', 'hint': 'A cute furry pet that purrs!'},
    {'word': 'DOG', 'emoji': '🐶', 'hint': 'A loyal friend who barks!'},
    {'word': 'SUN', 'emoji': '☀️', 'hint': 'Shines bright in the daytime!'},
    {'word': 'APPLE', 'emoji': '🍎', 'hint': 'A sweet, crunchy red fruit!'},
    {'word': 'STAR', 'emoji': '⭐', 'hint': 'Twinkles in the night sky!'},
    {'word': 'FISH', 'emoji': '🐟', 'hint': 'Swims gracefully in the water!'},
    {'word': 'BIRD', 'emoji': '🐦', 'hint': 'Has feathers and sings in trees!'},
  ];

  int _currentIndex = 0;
  List<String?> _placedLetters = [];
  List<Map<String, dynamic>> _availableTiles = [];
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _loadWord();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _loadWord() {
    final current = _wordList[_currentIndex];
    final String target = current['word'] as String;

    final letters = target.split('')..shuffle();
    setState(() {
      _placedLetters = List<String?>.filled(target.length, null);
      _availableTiles = List.generate(letters.length, (i) => {
        'id': i,
        'char': letters[i],
        'used': false,
      });
      _isSuccess = false;
    });

    TtsService.to.speak("Spell ${current['word']}");
  }

  void _onTileTapped(int tileIndex) {
    if (_isSuccess) return;
    final tile = _availableTiles[tileIndex];
    if (tile['used'] == true) return;

    // Find first empty slot
    final emptySlot = _placedLetters.indexOf(null);
    if (emptySlot != -1) {
      HapticUtil.selection();
      AudioService.to.playButtonTap();
      setState(() {
        _placedLetters[emptySlot] = tile['char'] as String;
        tile['used'] = true;
      });
      _checkCompletion();
    }
  }

  void _onSlotTapped(int slotIndex) {
    if (_isSuccess) return;
    final char = _placedLetters[slotIndex];
    if (char == null) return;

    HapticUtil.selection();
    // Return to available
    setState(() {
      _placedLetters[slotIndex] = null;
      final tile = _availableTiles.firstWhere((t) => t['char'] == char && t['used'] == true);
      tile['used'] = false;
    });
  }

  void _checkCompletion() {
    if (_placedLetters.contains(null)) return;

    final built = _placedLetters.join('');
    final target = _wordList[_currentIndex]['word'] as String;

    if (built == target) {
      // Success!
      HapticUtil.heavy();
      AudioService.to.playBadgeUnlock();
      _confettiController.play();
      ProgressService.to.addStar();
      ProgressService.to.addXP(20);
      TtsService.to.speak("Awesome! $target!");

      setState(() => _isSuccess = true);

      Future.delayed(const Duration(milliseconds: 2500), () {
        if (!mounted) return;
        setState(() {
          _currentIndex = (_currentIndex + 1) % _wordList.length;
          _loadWord();
        });
      });
    } else {
      // Try again
      HapticUtil.medium();
      TtsService.to.speak("Not quite, let's try again!");
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = _wordList[_currentIndex];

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
          "Word Builder 🧩",
          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 20),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.lightbulb_rounded, color: AppColors.gold),
            onPressed: () {
              HapticUtil.light();
              TtsService.to.speak(current['hint'] as String);
            },
            tooltip: 'Hint',
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.textSecondary),
            onPressed: () {
              HapticUtil.selection();
              _loadWord();
            },
          ),
        ],
      ),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // Emoji Visual & Clue
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.purplePrimary.withOpacity(0.12),
                      border: Border.all(color: AppColors.purplePrimary.withOpacity(0.4), width: 2),
                      boxShadow: const [
                        BoxShadow(color: Color(0x08000000), blurRadius: 10, offset: Offset(0, 4)),
                      ],
                    ),
                    child: Center(
                      child: Text(current['emoji'] as String, style: const TextStyle(fontSize: 72)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    current['hint'] as String,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary, fontSize: 15),
                  ),
                  const SizedBox(height: 32),

                  // Word Construction Slots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_placedLetters.length, (i) {
                      final letter = _placedLetters[i];
                      return GestureDetector(
                        onTap: () => _onSlotTapped(i),
                        child: Container(
                          width: 52,
                          height: 60,
                          margin: const EdgeInsets.symmetric(horizontal: 5),
                          decoration: BoxDecoration(
                            color: letter != null ? AppColors.purplePrimary : AppColors.bgMid,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: letter != null ? AppColors.gold : AppColors.borderLight,
                              width: 2,
                            ),
                            boxShadow: const [
                              BoxShadow(color: Color(0x06000000), blurRadius: 4, offset: Offset(0, 2)),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              letter ?? "_",
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: letter != null ? Colors.white : AppColors.textMuted,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 48),

                  Text(
                    "Tap letters to build the word:",
                    style: AppTextStyles.titleMedium.copyWith(color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 16),

                  // Available Tiles
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: List.generate(_availableTiles.length, (i) {
                      final tile = _availableTiles[i];
                      final isUsed = tile['used'] as bool;

                      return GestureDetector(
                        onTap: () => _onTileTapped(i),
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity: isUsed ? 0.25 : 1.0,
                          child: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF06B6D4), Color(0xFF0891B2)],
                              ),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: isUsed
                                  ? null
                                  : [
                                      BoxShadow(
                                        color: const Color(0xFF06B6D4).withOpacity(0.4),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                            ),
                            child: Center(
                              child: Text(
                                tile['char'] as String,
                                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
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

          // Confetti Celebration
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            colors: const [AppColors.gold, AppColors.lavender, AppColors.coral, AppColors.buttonGreen],
          ),
        ],
      ),
    );
  }
}
