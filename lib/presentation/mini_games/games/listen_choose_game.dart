import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/audio_service.dart';
import '../../../services/kid_voice_service.dart';
import '../../../services/progress_service.dart';
import '../../../services/skill_mastery_service.dart';
import '../../shared/widgets/gradient_app_bar.dart';

class ListenQuestion {
  final String word;
  final String prompt;
  final String correctEmoji;
  final List<String> optionEmojis;
  final List<String> optionLabels;
  final int correctIndex;

  const ListenQuestion({
    required this.word,
    required this.prompt,
    required this.correctEmoji,
    required this.optionEmojis,
    required this.optionLabels,
    required this.correctIndex,
  });
}

class ListenChooseGame extends StatefulWidget {
  const ListenChooseGame({Key? key}) : super(key: key);

  @override
  State<ListenChooseGame> createState() => _ListenChooseGameState();
}

class _ListenChooseGameState extends State<ListenChooseGame> {
  final Random _random = Random();
  late ConfettiController _confetti;

  int _score = 0;
  int _combo = 0;
  int _round = 1;
  final int _totalRounds = 8;
  int? _selectedAnswerIndex;
  bool? _isCorrect;
  String _feedbackMessage = '';

  late ListenQuestion _currentQuestion;

  static const List<Map<String, dynamic>> _pool = [
    {'word': 'Apple', 'emoji': '🍎'},
    {'word': 'Banana', 'emoji': '🍌'},
    {'word': 'Cat', 'emoji': '🐱'},
    {'word': 'Dog', 'emoji': '🐶'},
    {'word': 'Elephant', 'emoji': '🐘'},
    {'word': 'Frog', 'emoji': '🐸'},
    {'word': 'Grapes', 'emoji': '🍇'},
    {'word': 'Lion', 'emoji': '🦁'},
    {'word': 'Moon', 'emoji': '🌙'},
    {'word': 'Star', 'emoji': '⭐'},
    {'word': 'Turtle', 'emoji': '🐢'},
    {'word': 'Whale', 'emoji': '🐳'},
    {'word': 'Zebra', 'emoji': '🦓'},
    {'word': 'Rainbow', 'emoji': '🌈'},
    {'word': 'Ice Cream', 'emoji': '🍦'},
  ];

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _generateQuestion();
  }

  void _generateQuestion() {
    final poolCopy = List<Map<String, dynamic>>.from(_pool)..shuffle(_random);
    final target = poolCopy[0];
    final option1 = poolCopy[1];
    final option2 = poolCopy[2];

    final options = [target, option1, option2]..shuffle(_random);
    final correctIdx = options.indexOf(target);

    _currentQuestion = ListenQuestion(
      word: target['word'] as String,
      prompt: "Can you find ${target['word']}?",
      correctEmoji: target['emoji'] as String,
      optionEmojis: options.map((e) => e['emoji'] as String).toList(),
      optionLabels: options.map((e) => e['word'] as String).toList(),
      correctIndex: correctIdx,
    );

    _selectedAnswerIndex = null;
    _isCorrect = null;
    _feedbackMessage = '';

    _playAudioCue();
  }

  void _playAudioCue() {
    Future.delayed(const Duration(milliseconds: 300), () {
      KidVoiceService.to.speak(_currentQuestion.prompt);
    });
  }

  void _handleOptionTap(int index) {
    if (_selectedAnswerIndex != null) return;

    HapticUtil.light();
    final isCorrect = index == _currentQuestion.correctIndex;

    setState(() {
      _selectedAnswerIndex = index;
      _isCorrect = isCorrect;
    });

    if (isCorrect) {
      _score += 10 + (_combo * 5);
      _combo++;

      HapticUtil.heavy();
      AudioService.to.playStar();

      if (_combo >= 3) {
        AudioService.to.playCombo();
      }

      _feedbackMessage = _combo >= 3
          ? "🔥 $_combo COMBO! Spectacular!"
          : "🎉 Wonderful! That's ${_currentQuestion.word}!";

      ProgressService.to.addXP(15);
      ProgressService.to.addStar();
      SkillMasteryService.to.recordAttempt(
        skillId: 'listening_${_currentQuestion.word.toLowerCase()}',
        category: 'vocabulary',
        title: 'Listen ${_currentQuestion.word}',
        isCorrect: true,
      );

      KidVoiceService.to.speak("Great job! ${_currentQuestion.word}!");

      Future.delayed(const Duration(milliseconds: 1400), () {
        if (mounted) {
          if (_round < _totalRounds) {
            setState(() {
              _round++;
              _generateQuestion();
            });
          } else {
            _showCompletionDialog();
          }
        }
      });
    } else {
      _combo = 0;
      _feedbackMessage = "✨ Almost! Listen again and try!";
      KidVoiceService.to.speak("Almost! Listen once more.");
      SkillMasteryService.to.recordAttempt(
        skillId: 'listening_${_currentQuestion.word.toLowerCase()}',
        category: 'vocabulary',
        title: 'Listen ${_currentQuestion.word}',
        isCorrect: false,
      );

      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          setState(() {
            _selectedAnswerIndex = null;
            _isCorrect = null;
            _feedbackMessage = '';
          });
          _playAudioCue();
        }
      });
    }
  }

  void _showCompletionDialog() {
    _confetti.play();
    ProgressService.to.addCoins(30);
    ProgressService.to.addXP(50);
    ProgressService.to.incrementMiniGamesPlayed();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.0)),
        title: const Text(
          "🏆 Listening Champion! 🏆",
          style: TextStyle(fontFamily: 'FredokaOne', color: AppColors.gold, fontSize: 24.0),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("🎧", style: TextStyle(fontSize: 50.0)),
            const SizedBox(height: 12.0),
            Text(
              "You scored $_score points!\nEarned +50 XP & +30 Coins 🪙",
              style: AppTextStyles.bodyMediumBold.copyWith(color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mint,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
                padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 12.0),
              ),
              child: const Text(
                "Continue 🚀",
                style: TextStyle(fontFamily: 'FredokaOne', color: AppColors.bgDark, fontSize: 16.0),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Stack(
        children: [
          Column(
            children: [
              GradientAppBar(
                title: "Listen & Choose 🎧",
                gradient: const [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                showLeading: true,
              ),

              // Header progress and combo tracker
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(14.0),
                      ),
                      child: Text(
                        "Round $_round / $_totalRounds",
                        style: AppTextStyles.bodySmallBold.copyWith(color: Colors.white70),
                      ),
                    ),
                    if (_combo > 1)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                        decoration: BoxDecoration(
                          color: Colors.deepOrange.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(14.0),
                          border: Border.all(color: Colors.deepOrange),
                        ),
                        child: Text(
                          "🔥 $_combo Combo!",
                          style: AppTextStyles.bodySmallBold.copyWith(color: Colors.amberAccent),
                        ),
                      ).animate().scale(duration: 200.ms),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14.0),
                        border: Border.all(color: AppColors.gold.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          const Text("⭐", style: TextStyle(fontSize: 14.0)),
                          const SizedBox(width: 4.0),
                          Text(
                            "$_score",
                            style: AppTextStyles.bodySmallBold.copyWith(color: AppColors.gold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 12.0),

                      // Giant Speaker Replay Button
                      GestureDetector(
                        onTap: _playAudioCue,
                        child: Container(
                          width: 140.0,
                          height: 140.0,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFEC4899).withOpacity(0.4),
                                blurRadius: 20.0,
                                spreadRadius: 4.0,
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.volume_up_rounded,
                              size: 72.0,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                            begin: const Offset(0.96, 0.96),
                            end: const Offset(1.04, 1.04),
                            duration: 1500.ms,
                            curve: Curves.easeInOut,
                          ),
                      const SizedBox(height: 16.0),

                      Text(
                        "Tap speaker to hear again 🔊",
                        style: AppTextStyles.bodyMedium.copyWith(color: Colors.white60),
                      ),
                      const SizedBox(height: 24.0),

                      // Choices grid
                      Column(
                        children: List.generate(_currentQuestion.optionEmojis.length, (index) {
                          final emoji = _currentQuestion.optionEmojis[index];
                          final label = _currentQuestion.optionLabels[index];
                          final isSelected = _selectedAnswerIndex == index;
                          final isCorrect = index == _currentQuestion.correctIndex;

                          Color cardBg = AppColors.bgMid;
                          Color borderColor = Colors.white.withOpacity(0.12);

                          if (isSelected) {
                            if (isCorrect) {
                              cardBg = AppColors.mint.withOpacity(0.25);
                              borderColor = AppColors.mint;
                            } else {
                              cardBg = Colors.orangeAccent.withOpacity(0.25);
                              borderColor = Colors.orangeAccent;
                            }
                          }

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14.0),
                            child: GestureDetector(
                              onTap: () => _handleOptionTap(index),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                                decoration: BoxDecoration(
                                  color: cardBg,
                                  borderRadius: BorderRadius.circular(22.0),
                                  border: Border.all(color: borderColor, width: 2.0),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 8.0,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      emoji,
                                      style: const TextStyle(fontSize: 40.0),
                                    ),
                                    const SizedBox(width: 18.0),
                                    Expanded(
                                      child: Text(
                                        label,
                                        style: AppTextStyles.bodyLargeBold.copyWith(
                                          fontSize: 20.0,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    if (isSelected)
                                      Icon(
                                        isCorrect ? Icons.check_circle_rounded : Icons.replay_rounded,
                                        color: isCorrect ? AppColors.mint : Colors.orangeAccent,
                                        size: 28.0,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ).animate(delay: (index * 60).ms).slideX(begin: 0.2, duration: 250.ms);
                        }),
                      ),

                      if (_feedbackMessage.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            _feedbackMessage,
                            style: AppTextStyles.bodyLargeBold.copyWith(
                              color: _isCorrect == true ? AppColors.mint : Colors.orangeAccent,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              numberOfParticles: 30,
              colors: const [AppColors.gold, AppColors.mint, AppColors.coral, AppColors.skyBlue],
            ),
          ),
        ],
      ),
    );
  }
}
