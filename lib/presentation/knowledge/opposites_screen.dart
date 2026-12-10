import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:confetti/confetti.dart';
import '../shared/widgets/gradient_app_bar.dart';
import '../shared/widgets/magical_living_background.dart';
import '../shared/widgets/game_reward_dialog.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/haptic_util.dart';
import '../../services/ad_service.dart';
import '../../services/audio_service.dart';
import '../../services/kid_voice_service.dart';
import '../../services/progress_service.dart';
import '../../services/skill_mastery_service.dart';

class _OppositePair {
  final String id;
  final String leftWord;
  final String leftEmoji;
  final String rightWord;
  final String rightEmoji;
  final Color leftBg;
  final Color rightBg;

  const _OppositePair({
    required this.id,
    required this.leftWord,
    required this.leftEmoji,
    required this.rightWord,
    required this.rightEmoji,
    required this.leftBg,
    required this.rightBg,
  });
}

/// BabyBillion Inspired Visual Opposites Learning & Quiz Module.
class OppositesScreen extends StatefulWidget {
  const OppositesScreen({super.key});

  @override
  State<OppositesScreen> createState() => _OppositesScreenState();
}

class _OppositesScreenState extends State<OppositesScreen> {
  final _rand = Random();
  late ConfettiController _confetti;

  bool _quizMode = false;
  int _quizRound = 0;
  final int _quizTotal = 5;
  late _OppositePair _quizPair;
  List<Map<String, String>> _quizChoices = [];

  static const List<_OppositePair> _pairs = [
    _OppositePair(id: 'big_small', leftWord: 'Big', leftEmoji: '🐘', rightWord: 'Small', rightEmoji: '🐁', leftBg: AppColors.pastelPeach, rightBg: AppColors.pastelSky),
    _OppositePair(id: 'hot_cold', leftWord: 'Hot', leftEmoji: '🔥', rightWord: 'Cold', rightEmoji: '🧊', leftBg: AppColors.pastelRose, rightBg: AppColors.pastelSky),
    _OppositePair(id: 'fast_slow', leftWord: 'Fast', leftEmoji: '🐇', rightWord: 'Slow', rightEmoji: '🐢', leftBg: AppColors.pastelYellow, rightBg: AppColors.pastelMint),
    _OppositePair(id: 'day_night', leftWord: 'Day', leftEmoji: '☀️', rightWord: 'Night', rightEmoji: '🌙', leftBg: AppColors.pastelYellow, rightBg: AppColors.pastelLavender),
    _OppositePair(id: 'happy_sad', leftWord: 'Happy', leftEmoji: '😄', rightWord: 'Sad', rightEmoji: '😢', leftBg: AppColors.pastelMint, rightBg: AppColors.pastelSky),
    _OppositePair(id: 'up_down', leftWord: 'Up', leftEmoji: '⬆️', rightWord: 'Down', rightEmoji: '⬇️', leftBg: AppColors.pastelPeach, rightBg: AppColors.pastelLavender),
    _OppositePair(id: 'open_closed', leftWord: 'Open', leftEmoji: '📖', rightWord: 'Closed', rightEmoji: '📕', leftBg: AppColors.pastelMint, rightBg: AppColors.pastelRose),
    _OppositePair(id: 'full_empty', leftWord: 'Full', leftEmoji: '🧺', rightWord: 'Empty', rightEmoji: '🫙', leftBg: AppColors.pastelYellow, rightBg: AppColors.pastelSky),
    _OppositePair(id: 'loud_quiet', leftWord: 'Loud', leftEmoji: '🥁', rightWord: 'Quiet', rightEmoji: '🤫', leftBg: AppColors.pastelRose, rightBg: AppColors.pastelLavender),
    _OppositePair(id: 'clean_dirty', leftWord: 'Clean', leftEmoji: '✨', rightWord: 'Dirty', rightEmoji: '🥾', leftBg: AppColors.pastelSky, rightBg: AppColors.pastelPeach),
  ];

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    AdService.to.beginActivity();
    _setupQuiz(speak: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      KidVoiceService.to.speak("Tap opposite pairs to hear how they differ!");
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _onTapPair(_OppositePair pair) {
    HapticUtil.light();
    AudioService.to.playTap();
    ProgressService.to.addVisitedOpposite(pair.id);
    ProgressService.to.addCoins(2);
    SkillMasteryService.to.recordAttempt(
      skillId: 'opposite_${pair.id}',
      category: 'vocabulary',
      title: '${pair.leftWord} vs ${pair.rightWord}',
      isCorrect: true,
    );
    KidVoiceService.to.speak(
      "${pair.leftWord} is the opposite of ${pair.rightWord}!",
    );
  }

  void _setupQuiz({bool speak = true}) {
    final pool = List<_OppositePair>.from(_pairs)..shuffle(_rand);
    _quizPair = pool[0];
    _quizChoices = [
      {'word': pool[0].rightWord, 'emoji': pool[0].rightEmoji},
      {'word': pool[1].rightWord, 'emoji': pool[1].rightEmoji},
      {'word': pool[2].rightWord, 'emoji': pool[2].rightEmoji},
    ]..shuffle(_rand);
    if (speak) {
      KidVoiceService.to.speak("What is the opposite of ${_quizPair.leftWord}?");
    }
  }

  void _onQuizAnswer(String pickedWord) {
    if (pickedWord == _quizPair.rightWord) {
      HapticUtil.medium();
      AudioService.to.playStar();
      _confetti.play();
      ProgressService.to.addCoins(5);
      ProgressService.to.addVisitedOpposite(_quizPair.id);

      if (_quizRound + 1 >= _quizTotal) {
        ProgressService.to.addStar();
        ProgressService.to.addXP(25);
        GameRewardDialog.show(
          context,
          title: "Opposites Genius! ↔️",
          subtitle: "You spotted every opposite word pair!",
          emoji: "🌟",
          coinsEarned: 25,
          starsEarned: 1,
          onPlayAgain: () {
            setState(() => _quizRound = 0);
            _setupQuiz(speak: true);
          },
        );
      } else {
        setState(() => _quizRound++);
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted && _quizMode) {
            setState(() => _setupQuiz(speak: true));
          }
        });
      }
    } else {
      HapticUtil.heavy();
      AudioService.to.playSoftOops();
      KidVoiceService.to.speak("Try again! Opposite of ${_quizPair.leftWord}?");
    }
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
                  title: "Opposites World ↔️",
                  gradient: AppColors.purpleGradient,
                  showLeading: true,
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Obx(() => Text(
                          "${ProgressService.to.visitedOpposites.length}/${_pairs.length}",
                          style: const TextStyle(
                            fontFamily: 'FredokaOne',
                            fontSize: 12,
                            color: AppColors.textPrimary,
                          ),
                        )),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      _modeTab(false, "📖 Explore Pairs"),
                      const SizedBox(width: 10),
                      _modeTab(true, "🎯 Opposites Quiz"),
                    ],
                  ),
                ),

                Expanded(
                  child: _quizMode
                      ? _buildQuizView()
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          itemCount: _pairs.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (_, idx) {
                            final p = _pairs[idx];
                            return Obx(() {
                              final seen = ProgressService.to.visitedOpposites
                                  .contains(p.id);
                              return GestureDetector(
                                onTap: () => _onTapPair(p),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(24),
                                    border: seen
                                        ? Border.all(color: AppColors.mint, width: 2.5)
                                        : null,
                                    boxShadow: AppColors.clayShadow,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                          decoration: BoxDecoration(
                                            color: p.leftBg,
                                            borderRadius: BorderRadius.circular(18),
                                          ),
                                          child: Column(
                                            children: [
                                              Text(p.leftEmoji,
                                                  style: const TextStyle(fontSize: 34)),
                                              const SizedBox(height: 4),
                                              Text(
                                                p.leftWord,
                                                style: const TextStyle(
                                                  fontFamily: 'FredokaOne',
                                                  fontSize: 16,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const Padding(
                                        padding: EdgeInsets.symmetric(horizontal: 10),
                                        child: Text(
                                          "↔️",
                                          style: TextStyle(fontSize: 24),
                                        ),
                                      ),
                                      Expanded(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                          decoration: BoxDecoration(
                                            color: p.rightBg,
                                            borderRadius: BorderRadius.circular(18),
                                          ),
                                          child: Column(
                                            children: [
                                              Text(p.rightEmoji,
                                                  style: const TextStyle(fontSize: 34)),
                                              const SizedBox(height: 4),
                                              Text(
                                                p.rightWord,
                                                style: const TextStyle(
                                                  fontFamily: 'FredokaOne',
                                                  fontSize: 16,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            });
                          },
                        ),
                ),
              ],
            ),

            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confetti,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modeTab(bool quiz, String label) {
    final active = _quizMode == quiz;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticUtil.light();
          AudioService.to.playTap();
          setState(() {
            _quizMode = quiz;
            if (quiz) {
              _quizRound = 0;
              _setupQuiz(speak: true);
            }
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.white.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(18),
            boxShadow: active ? AppColors.softShadow : null,
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontFamily: 'FredokaOne',
                fontSize: 13,
                color: active ? AppColors.primary : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuizView() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              boxShadow: AppColors.clayShadow,
            ),
            child: Column(
              children: [
                Text(
                  "Round ${_quizRound + 1} of $_quizTotal",
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(_quizPair.leftEmoji, style: const TextStyle(fontSize: 58)),
                const SizedBox(height: 8),
                Text(
                  "What is the OPPOSITE of ${_quizPair.leftWord}?",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'FredokaOne',
                    fontSize: 19,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: _quizChoices.map((c) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: GestureDetector(
                    onTap: () => _onQuizAnswer(c['word']!),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: AppColors.clayShadow,
                      ),
                      child: Column(
                        children: [
                          Text(c['emoji']!, style: const TextStyle(fontSize: 40)),
                          const SizedBox(height: 8),
                          Text(
                            c['word']!,
                            style: const TextStyle(
                              fontFamily: 'FredokaOne',
                              fontSize: 16,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
