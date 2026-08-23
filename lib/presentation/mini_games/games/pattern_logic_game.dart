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

enum LogicType { pattern, oddOneOut, sequence }

class LogicQuestion {
  final LogicType type;
  final String title;
  final List<String> sequenceItems; // e.g. ["🍎", "🍌", "🍎", "🍌", "?"]
  final List<String> options;
  final int correctIndex;
  final String hint;

  const LogicQuestion({
    required this.type,
    required this.title,
    required this.sequenceItems,
    required this.options,
    required this.correctIndex,
    required this.hint,
  });
}

class PatternLogicGame extends StatefulWidget {
  const PatternLogicGame({Key? key}) : super(key: key);

  @override
  State<PatternLogicGame> createState() => _PatternLogicGameState();
}

class _PatternLogicGameState extends State<PatternLogicGame> {
  final Random _random = Random();
  late ConfettiController _confetti;

  int _score = 0;
  int _combo = 0;
  int _round = 1;
  final int _totalRounds = 6;
  int? _selectedAnswerIndex;
  bool? _isCorrect;
  String _feedbackMessage = '';

  late LogicQuestion _currentQuestion;

  static const List<LogicQuestion> _allQuestions = [
    // Pattern 1
    LogicQuestion(
      type: LogicType.pattern,
      title: "What comes next in the pattern?",
      sequenceItems: ["🍎", "🍌", "🍎", "🍌", "?"],
      options: ["🍎", "🍌", "🍇"],
      correctIndex: 0,
      hint: "Apple, Banana, Apple, Banana... then Apple!",
    ),
    // Pattern 2
    LogicQuestion(
      type: LogicType.pattern,
      title: "Complete the star pattern! ⭐",
      sequenceItems: ["⭐", "🌙", "⭐", "🌙", "?"],
      options: ["☀️", "⭐", "🌙"],
      correctIndex: 1,
      hint: "Star, Moon, Star, Moon... next is Star!",
    ),
    // Odd one out 1
    LogicQuestion(
      type: LogicType.oddOneOut,
      title: "Find the odd one out! 🐾",
      sequenceItems: ["🐱", "🐶", "🦁", "🚗"],
      options: ["🐱", "🐶", "🦁", "🚗"],
      correctIndex: 3,
      hint: "Three are animals, but car is a vehicle!",
    ),
    // Odd one out 2
    LogicQuestion(
      type: LogicType.oddOneOut,
      title: "Which one does not belong?",
      sequenceItems: ["🍎", "🍇", "🍌", "🚀"],
      options: ["🍎", "🍇", "🍌", "🚀"],
      correctIndex: 3,
      hint: "Three are fruits, but rocket flies to space!",
    ),
    // Sequence 1
    LogicQuestion(
      type: LogicType.sequence,
      title: "Find the missing number! 🔢",
      sequenceItems: ["1", "2", "3", "4", "?"],
      options: ["5", "6", "7"],
      correctIndex: 0,
      hint: "1, 2, 3, 4... then comes 5!",
    ),
    // Pattern 3
    LogicQuestion(
      type: LogicType.pattern,
      title: "What comes next in the colors?",
      sequenceItems: ["🔵", "🔴", "🔵", "🔴", "?"],
      options: ["🟢", "🔵", "🔴"],
      correctIndex: 1,
      hint: "Blue, Red, Blue, Red... then Blue!",
    ),
    // Sequence 2
    LogicQuestion(
      type: LogicType.sequence,
      title: "Find the missing letter! 🔤",
      sequenceItems: ["A", "B", "C", "D", "?"],
      options: ["E", "F", "G"],
      correctIndex: 0,
      hint: "A, B, C, D... next is E!",
    ),
  ];

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _generateQuestion();
  }

  void _generateQuestion() {
    final idx = (_round - 1) % _allQuestions.length;
    _currentQuestion = _allQuestions[idx];

    _selectedAnswerIndex = null;
    _isCorrect = null;
    _feedbackMessage = '';

    Future.delayed(const Duration(milliseconds: 300), () {
      KidVoiceService.to.speak(_currentQuestion.title);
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
      _score += 15 + (_combo * 5);
      _combo++;

      HapticUtil.heavy();
      AudioService.to.playStar();
      if (_combo >= 3) {
        AudioService.to.playCombo();
      }

      _feedbackMessage = "🌟 Brilliant! ${_currentQuestion.hint}";
      ProgressService.to.addXP(20);
      ProgressService.to.addStar();
      SkillMasteryService.to.recordAttempt(
        skillId: 'logic_round_$_round',
        category: 'logic',
        title: 'Logic Pattern #$_round',
        isCorrect: true,
      );

      KidVoiceService.to.speak("Brilliant thinking!");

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
      _feedbackMessage = "✨ Almost! Look closely at the pattern.";
      KidVoiceService.to.speak("Almost! Look closely at the pattern.");
      SkillMasteryService.to.recordAttempt(
        skillId: 'logic_round_$_round',
        category: 'logic',
        title: 'Logic Pattern #$_round',
        isCorrect: false,
      );

      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          setState(() {
            _selectedAnswerIndex = null;
            _isCorrect = null;
            _feedbackMessage = '';
          });
        }
      });
    }
  }

  void _showCompletionDialog() {
    _confetti.play();
    ProgressService.to.addCoins(35);
    ProgressService.to.addXP(60);
    ProgressService.to.incrementMiniGamesPlayed();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.0)),
        title: const Text(
          "🧠 Logic Master! 🏆",
          style: TextStyle(fontFamily: 'FredokaOne', color: AppColors.gold, fontSize: 24.0),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("💡", style: TextStyle(fontSize: 50.0)),
            const SizedBox(height: 12.0),
            Text(
              "You scored $_score points!\nEarned +60 XP & +35 Coins 🪙",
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
                title: "Pattern & Logic 🧩",
                gradient: const [Color(0xFF3B82F6), Color(0xFF10B981)],
                showLeading: true,
              ),

              // Header stats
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
                        "Puzzle $_round / $_totalRounds",
                        style: AppTextStyles.bodySmallBold.copyWith(color: Colors.white70),
                      ),
                    ),
                    if (_combo > 1)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                        decoration: BoxDecoration(
                          color: Colors.amber.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(14.0),
                          border: Border.all(color: Colors.amber),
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
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                  child: Column(
                    children: [
                      // Question Title Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18.0),
                        decoration: BoxDecoration(
                          color: AppColors.bgMid,
                          borderRadius: BorderRadius.circular(22.0),
                          border: Border.all(color: Colors.white.withOpacity(0.12)),
                        ),
                        child: Text(
                          _currentQuestion.title,
                          style: AppTextStyles.displaySmall.copyWith(fontSize: 22.0),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 24.0),

                      // Sequence Row display
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(24.0),
                          border: Border.all(color: Colors.white.withOpacity(0.15)),
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 12.0,
                          runSpacing: 12.0,
                          children: _currentQuestion.sequenceItems.map((item) {
                            final isQuestion = item == '?';
                            return Container(
                              width: 56.0,
                              height: 56.0,
                              decoration: BoxDecoration(
                                color: isQuestion ? AppColors.gold.withOpacity(0.2) : Colors.white10,
                                borderRadius: BorderRadius.circular(16.0),
                                border: Border.all(
                                  color: isQuestion ? AppColors.gold : Colors.white.withOpacity(0.2),
                                  width: isQuestion ? 2.0 : 1.0,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  item,
                                  style: TextStyle(
                                    fontSize: isQuestion ? 28.0 : 26.0,
                                    fontWeight: FontWeight.bold,
                                    color: isQuestion ? AppColors.gold : Colors.white,
                                    fontFamily: 'FredokaOne',
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 32.0),

                      // Answer choices
                      Text(
                        "Tap the correct answer 👇",
                        style: AppTextStyles.bodyMedium.copyWith(color: Colors.white60),
                      ),
                      const SizedBox(height: 16.0),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_currentQuestion.options.length, (index) {
                          final opt = _currentQuestion.options[index];
                          final isSelected = _selectedAnswerIndex == index;
                          final isCorrect = index == _currentQuestion.correctIndex;

                          Color cardBg = AppColors.bgMid;
                          Color borderColor = Colors.white.withOpacity(0.15);

                          if (isSelected) {
                            if (isCorrect) {
                              cardBg = AppColors.mint.withOpacity(0.3);
                              borderColor = AppColors.mint;
                            } else {
                              cardBg = Colors.orangeAccent.withOpacity(0.3);
                              borderColor = Colors.orangeAccent;
                            }
                          }

                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: GestureDetector(
                              onTap: () => _handleOptionTap(index),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 80.0,
                                height: 80.0,
                                decoration: BoxDecoration(
                                  color: cardBg,
                                  borderRadius: BorderRadius.circular(20.0),
                                  border: Border.all(color: borderColor, width: 2.0),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 8.0,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    opt,
                                    style: const TextStyle(
                                      fontSize: 34.0,
                                      fontFamily: 'FredokaOne',
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ).animate(delay: (index * 60).ms).scale(duration: 250.ms);
                        }),
                      ),

                      if (_feedbackMessage.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 24.0),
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
