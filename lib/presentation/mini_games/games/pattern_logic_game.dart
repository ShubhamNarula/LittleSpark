import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/audio_service.dart';
import '../../../services/kid_voice_service.dart';
import '../../../services/progress_service.dart';
import '../../../services/skill_mastery_service.dart';
import '../../shared/widgets/game_reward_dialog.dart';
import '../../shared/widgets/gradient_app_bar.dart';
import '../../shared/widgets/magical_living_background.dart';

enum _LogicMode { pattern, oddOneOut, sequence }

class _LogicPuzzle {
  final _LogicMode mode;
  final String title;
  final List<String> displayItems;
  final List<String> options;
  final int correctIndex;
  final String hint;

  const _LogicPuzzle({
    required this.mode,
    required this.title,
    required this.displayItems,
    required this.options,
    required this.correctIndex,
    required this.hint,
  });
}

/// Procedural Infinite Pattern, Sequence & Odd-One-Out Logic Game.
/// Replaces static 7-question limit with dynamic randomized rounds & bright Montessori Toybox UI.
class PatternLogicGame extends StatefulWidget {
  const PatternLogicGame({super.key});

  @override
  State<PatternLogicGame> createState() => _PatternLogicGameState();
}

class _PatternLogicGameState extends State<PatternLogicGame> {
  final Random _rand = Random();
  late ConfettiController _confetti;

  int _score = 0;
  int _combo = 0;
  int _round = 1;
  final int _totalRounds = 8;
  int? _selectedIdx;
  bool? _isCorrect;
  String _feedback = '';

  late _LogicPuzzle _puzzle;

  static const List<List<String>> _patternThemes = [
    ['🍎', '🍌', '🍇'],
    ['⭐', '🌙', '☀️'],
    ['🔵', '🔴', '🟢'],
    ['🦁', '🐘', '🐵'],
    ['🚗', '🚀', '🚂'],
    ['🌸', '🌻', '🌷'],
    ['🐶', '🐱', '🐰'],
    ['🔺', '🟦', '🟡'],
  ];

  static const List<List<String>> _oddGroups = [
    ['🦁', '🐯', '🐻', '🐶'], // Animals
    ['🍎', '🍌', '🍓', '🍇'], // Fruits
    ['🚗', '🚌', '🚂', '✈️'], // Vehicles
    ['🎸', '🎹', '🥁', '🎺'], // Music
    ['⚽', '🏀', '🎾', '🏈'], // Sports
  ];

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _generatePuzzle();
  }

  void _generatePuzzle() {
    final kind = _round % 3;
    if (kind == 1) {
      _puzzle = _buildPatternPuzzle();
    } else if (kind == 2) {
      _puzzle = _buildOddOneOutPuzzle();
    } else {
      _puzzle = _buildSequencePuzzle();
    }

    _selectedIdx = null;
    _isCorrect = null;
    _feedback = '';

    Future.delayed(const Duration(milliseconds: 280), () {
      if (mounted) KidVoiceService.to.speak(_puzzle.title);
    });
  }

  _LogicPuzzle _buildPatternPuzzle() {
    final theme = List<String>.from(_patternThemes[_rand.nextInt(_patternThemes.length)])..shuffle(_rand);
    final type = _rand.nextInt(3);
    late List<String> seq;
    late String answer;

    if (type == 0) {
      // AB AB ?
      seq = [theme[0], theme[1], theme[0], theme[1], '?'];
      answer = theme[0];
    } else if (type == 1) {
      // AAB AAB -> A
      seq = [theme[0], theme[0], theme[1], theme[0], theme[0], '?'];
      answer = theme[1];
    } else {
      // ABC ABC -> A
      seq = [theme[0], theme[1], theme[2], theme[0], theme[1], '?'];
      answer = theme[2];
    }

    final opts = List<String>.from(theme)..shuffle(_rand);
    return _LogicPuzzle(
      mode: _LogicMode.pattern,
      title: "What comes next in the pattern?",
      displayItems: seq,
      options: opts,
      correctIndex: opts.indexOf(answer),
      hint: "Look at how the pictures repeat!",
    );
  }

  _LogicPuzzle _buildOddOneOutPuzzle() {
    final groupIndices = List.generate(_oddGroups.length, (i) => i)..shuffle(_rand);
    final mainGroup = List<String>.from(_oddGroups[groupIndices[0]])..shuffle(_rand);
    final oddGroup = List<String>.from(_oddGroups[groupIndices[1]])..shuffle(_rand);

    final oddItem = oddGroup.first;
    final items = [mainGroup[0], mainGroup[1], mainGroup[2], oddItem]..shuffle(_rand);

    return _LogicPuzzle(
      mode: _LogicMode.oddOneOut,
      title: "Which one does NOT belong?",
      displayItems: items,
      options: items,
      correctIndex: items.indexOf(oddItem),
      hint: "Three match together, one is different!",
    );
  }

  _LogicPuzzle _buildSequencePuzzle() {
    if (_rand.nextBool()) {
      final start = _rand.nextInt(15) + 1;
      final answer = '${start + 4}';
      final opts = [answer, '${start + 5}', '${start + 3}']..shuffle(_rand);
      return _LogicPuzzle(
        mode: _LogicMode.sequence,
        title: "Find the missing number!",
        displayItems: ['$start', '${start + 1}', '${start + 2}', '${start + 3}', '?'],
        options: opts,
        correctIndex: opts.indexOf(answer),
        hint: "Count forward one by one!",
      );
    } else {
      const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
      final startIdx = _rand.nextInt(letters.length - 6);
      final answer = letters[startIdx + 4];
      final opts = [answer, letters[startIdx + 5], letters[startIdx + 6]]..shuffle(_rand);
      return _LogicPuzzle(
        mode: _LogicMode.sequence,
        title: "Find the missing letter!",
        displayItems: [
          letters[startIdx],
          letters[startIdx + 1],
          letters[startIdx + 2],
          letters[startIdx + 3],
          '?',
        ],
        options: opts,
        correctIndex: opts.indexOf(answer),
        hint: "Say your ABCs in order!",
      );
    }
  }

  void _onTapOption(int idx) {
    if (_selectedIdx != null) return;
    HapticUtil.light();

    final isCorrect = idx == _puzzle.correctIndex;
    setState(() {
      _selectedIdx = idx;
      _isCorrect = isCorrect;
    });

    if (isCorrect) {
      _combo++;
      _score += 15 + (_combo * 3);
      AudioService.to.playStar();
      ProgressService.to.addCoins(3);
      SkillMasteryService.to.recordAttempt(
        skillId: 'logic_${_puzzle.mode.name}',
        category: 'logic',
        title: 'Logic: ${_puzzle.mode.name}',
        isCorrect: true,
      );
      KidVoiceService.to.speak("Brilliant!");
      _feedback = "🌟 Spot on! +${15 + (_combo * 3)} pts";

      Future.delayed(const Duration(milliseconds: 1100), () {
        if (!mounted) return;
        if (_round < _totalRounds) {
          setState(() {
            _round++;
            _generatePuzzle();
          });
        } else {
          _confetti.play();
          ProgressService.to.incrementMiniGamesPlayed();
          ProgressService.to.updateGameHighScore('pattern_logic', _score);
          ProgressService.to.addStar();
          ProgressService.to.addXP(30);
          ProgressService.to.addCoins(20);

          GameRewardDialog.show(
            context,
            title: "Logic Master! 🧠",
            subtitle: "You scored $_score points solving patterns!",
            emoji: "🧩",
            coinsEarned: 20,
            starsEarned: 1,
            onPlayAgain: () {
              setState(() {
                _round = 1;
                _score = 0;
                _combo = 0;
              });
              _generatePuzzle();
            },
          );
        }
      });
    } else {
      _combo = 0;
      AudioService.to.playSoftOops();
      KidVoiceService.to.speak(_puzzle.hint);
      _feedback = "💡 ${_puzzle.hint}";
      Future.delayed(const Duration(milliseconds: 1300), () {
        if (mounted) {
          setState(() {
            _selectedIdx = null;
            _isCorrect = null;
            _feedback = '';
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: MagicalLivingBackground(
        child: Stack(
          children: [
            Column(
              children: [
                GradientAppBar(
                  title: "Pattern & Logic 🧩",
                  gradient: AppColors.peachGradient,
                  showLeading: true,
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                    child: Text(
                      "$_round/$_totalRounds",
                      style: const TextStyle(fontFamily: 'FredokaOne', fontSize: 13, color: AppColors.textPrimary),
                    ),
                  ),
                ),

                Expanded(
                  child: SafeArea(
                    top: false,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          // Question Card
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(26),
                              boxShadow: AppColors.clayShadow,
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.pastelLavender,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        _puzzle.mode == _LogicMode.oddOneOut ? "ODD ONE OUT" : "COMPLETE SEQUENCE",
                                        style: const TextStyle(
                                          fontFamily: 'Nunito',
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      "⭐ $_score",
                                      style: const TextStyle(
                                        fontFamily: 'FredokaOne',
                                        fontSize: 16,
                                        color: AppColors.yellowAccent,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  _puzzle.title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontFamily: 'FredokaOne',
                                    fontSize: 21,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 18),

                                // Sequence / Odd items tray (only show if not OddOneOut where options ARE the items)
                                if (_puzzle.mode != _LogicMode.oddOneOut)
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    alignment: WrapAlignment.center,
                                    children: _puzzle.displayItems.map((it) {
                                      final isQ = it == '?';
                                      return Container(
                                        width: 52,
                                        height: 52,
                                        decoration: BoxDecoration(
                                          color: isQ ? AppColors.pastelYellow : AppColors.scaffoldBg,
                                          borderRadius: BorderRadius.circular(14),
                                          border: Border.all(
                                            color: isQ ? AppColors.gold : AppColors.cardBorder,
                                            width: isQ ? 2.5 : 1.5,
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            it,
                                            style: TextStyle(
                                              fontFamily: 'FredokaOne',
                                              fontSize: 24,
                                              color: isQ ? AppColors.yellowAccent : AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                              ],
                            ),
                          ).animate(key: ValueKey(_round)).fadeIn(duration: 250.ms).scale(begin: const Offset(0.95, 0.95)),

                          const SizedBox(height: 24),
                          const Text(
                            "👇 Tap the right answer! 👇",
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),

                          Wrap(
                            spacing: 14,
                            runSpacing: 14,
                            alignment: WrapAlignment.center,
                            children: List.generate(_puzzle.options.length, (i) {
                              final opt = _puzzle.options[i];
                              final selected = _selectedIdx == i;
                              final correct = i == _puzzle.correctIndex;

                              Color bg = Colors.white;
                              Color border = AppColors.cardBorder;
                              if (selected) {
                                bg = correct ? AppColors.pastelMint : AppColors.pastelPeach;
                                border = correct ? AppColors.mint : AppColors.coral;
                              }

                              return GestureDetector(
                                onTap: () => _onTapOption(i),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 86,
                                  height: 86,
                                  decoration: BoxDecoration(
                                    color: bg,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(color: border, width: 3),
                                    boxShadow: AppColors.clayShadow,
                                  ),
                                  child: Center(
                                    child: Text(
                                      opt,
                                      style: const TextStyle(
                                        fontFamily: 'FredokaOne',
                                        fontSize: 36,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),

                          if (_feedback.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Text(
                                _feedback,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: _isCorrect == true ? AppColors.mintAccent : AppColors.peachAccent,
                                ),
                              ),
                            ).animate().fadeIn(),
                          ],
                        ],
                      ),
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
                numberOfParticles: 26,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
