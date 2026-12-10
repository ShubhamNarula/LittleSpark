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

class _HabitCard {
  final String id;
  final String category; // daily, manners, safety
  final String title;
  final String emoji;
  final String lesson;
  final Color bgColor;

  const _HabitCard({
    required this.id,
    required this.category,
    required this.title,
    required this.emoji,
    required this.lesson,
    required this.bgColor,
  });
}

class _HabitQuizItem {
  final String prompt;
  final String emoji;
  final List<String> options;
  final int correctIndex;

  const _HabitQuizItem({
    required this.prompt,
    required this.emoji,
    required this.options,
    required this.correctIndex,
  });
}

/// BabyBillion Inspired Good Habits, Magic Manners & Child Safety Module.
class GoodHabitsScreen extends StatefulWidget {
  const GoodHabitsScreen({super.key});

  @override
  State<GoodHabitsScreen> createState() => _GoodHabitsScreenState();
}

class _GoodHabitsScreenState extends State<GoodHabitsScreen> {
  final _rand = Random();
  late ConfettiController _confetti;

  /// 0 = Daily, 1 = Manners, 2 = Safety, 3 = Scenario Quiz
  int _tab = 0;
  int _quizIndex = 0;
  late List<_HabitQuizItem> _shuffledQuizzes;

  static const List<_HabitCard> _cards = [
    // Daily Habits
    _HabitCard(id: 'brush', category: 'daily', title: 'Brush Twice Daily', emoji: '🪥', lesson: 'Brush your teeth every morning and before bed to keep sugar bugs away!', bgColor: AppColors.pastelSky),
    _HabitCard(id: 'wash_hands', category: 'daily', title: 'Wash Your Hands', emoji: '🧼', lesson: 'Wash hands with soap before eating and after playtime!', bgColor: AppColors.pastelMint),
    _HabitCard(id: 'healthy_food', category: 'daily', title: 'Eat Fresh Fruits', emoji: '🥦', lesson: 'Veggies and fruits make your muscles and brain super strong!', bgColor: AppColors.pastelYellow),
    _HabitCard(id: 'sleep_early', category: 'daily', title: 'Sleep On Time', emoji: '😴', lesson: 'Early to bed and early to rise helps kids grow tall and bright!', bgColor: AppColors.pastelLavender),
    _HabitCard(id: 'clean_toys', category: 'daily', title: 'Tidy Up Toys', emoji: '🧸', lesson: 'Put your toys back in the toybox when playtime is done!', bgColor: AppColors.pastelPeach),
    _HabitCard(id: 'drink_water', category: 'daily', title: 'Drink Pure Water', emoji: '💧', lesson: 'Water keeps you fresh, energetic, and ready to play!', bgColor: AppColors.pastelSky),

    // Magic Manners
    _HabitCard(id: 'say_please', category: 'manners', title: 'Say Please', emoji: '🙏', lesson: 'Say Please politely whenever you ask someone for help or a toy!', bgColor: AppColors.pastelPeach),
    _HabitCard(id: 'thank_you', category: 'manners', title: 'Say Thank You', emoji: '💐', lesson: 'Say Thank You with a warm smile when anyone helps or gifts you!', bgColor: AppColors.pastelRose),
    _HabitCard(id: 'say_sorry', category: 'manners', title: 'Say Sorry Kindfully', emoji: '🤝', lesson: 'If you bump someone by mistake, say Sorry and check they are okay!', bgColor: AppColors.pastelMint),
    _HabitCard(id: 'share_toys', category: 'manners', title: 'Sharing Is Caring', emoji: '🎁', lesson: 'Sharing blocks and colors makes playtime twice as happy!', bgColor: AppColors.pastelYellow),
    _HabitCard(id: 'listen_elders', category: 'manners', title: 'Wait Your Turn', emoji: '✋', lesson: 'Listen when others speak and wait calmly for your turn!', bgColor: AppColors.pastelLavender),

    // Child Safety
    _HabitCard(id: 'safe_road', category: 'safety', title: 'Stop Look Listen', emoji: '🚦', lesson: 'Hold a parent hand, look both ways, and cross only on green walk!', bgColor: AppColors.pastelYellow),
    _HabitCard(id: 'no_strangers', category: 'safety', title: 'Stay With Parents', emoji: '👨‍👩‍👧', lesson: 'Never walk away or take snacks from strangers without Mummy or Papa!', bgColor: AppColors.pastelRose),
    _HabitCard(id: 'good_touch', category: 'safety', title: 'My Body Safety Rule', emoji: '🛡️', lesson: 'Say NO loudly and tell a trusted parent right away if anything feels uncomfortable!', bgColor: AppColors.pastelSky),
    _HabitCard(id: 'no_fire', category: 'safety', title: 'Hands Off Sockets & Fire', emoji: '🔌', lesson: 'Never touch electric switches, hot stoves, or sharp scissors alone!', bgColor: AppColors.pastelPeach),
  ];

  static const List<_HabitQuizItem> _quizPool = [
    _HabitQuizItem(
      prompt: 'Before eating lunch, what should you always do?',
      emoji: '🥪',
      options: ['🧼 Wash hands with soap', '🥾 Jump in mud'],
      correctIndex: 0,
    ),
    _HabitQuizItem(
      prompt: 'Your friend lends you their favorite crayon. What do you say?',
      emoji: '🖍️',
      options: ['😊 Thank You!', '😠 Give me more'],
      correctIndex: 0,
    ),
    _HabitQuizItem(
      prompt: 'The traffic signal turns Red at the crossing. What do you do?',
      emoji: '🚦',
      options: ['🛑 Stop & hold parent hand', '🏃 Run across alone'],
      correctIndex: 0,
    ),
    _HabitQuizItem(
      prompt: 'Playtime is over and blocks are on the floor. What helps most?',
      emoji: '🧱',
      options: ['🧸 Tidy up into the bin', '🙈 Leave them everywhere'],
      correctIndex: 0,
    ),
    _HabitQuizItem(
      prompt: 'If a stranger offers you candy at the park without Mummy or Papa:',
      emoji: '🍭',
      options: ['🚫 Say No & stay with parents', '🚶 Walk away with them'],
      correctIndex: 0,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    AdService.to.beginActivity();
    _shuffledQuizzes = List<_HabitQuizItem>.from(_quizPool)..shuffle(_rand);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      KidVoiceService.to.speak("Let's learn awesome good habits and magic manners!");
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _onTapHabit(_HabitCard card) {
    HapticUtil.light();
    AudioService.to.playTap();
    final selected = ProgressService.to.toggleHabitCompleted(card.id);
    if (selected) {
      ProgressService.to.addCoins(3);
      SkillMasteryService.to.recordAttempt(
        skillId: 'habit_${card.id}',
        category: 'habits',
        title: card.title,
        isCorrect: true,
      );
      KidVoiceService.to.speak("${card.title}. ${card.lesson}");
    } else {
      KidVoiceService.to.stop();
    }
  }

  void _speakHabitOnly(_HabitCard card) {
    HapticUtil.light();
    AudioService.to.playTap();
    KidVoiceService.to.speak("${card.title}. ${card.lesson}");
  }

  void _answerQuiz(int chosenIndex) {
    final item = _shuffledQuizzes[_quizIndex];
    if (chosenIndex == item.correctIndex) {
      HapticUtil.medium();
      AudioService.to.playStar();
      _confetti.play();
      ProgressService.to.addCoins(6);

      if (_quizIndex + 1 >= _shuffledQuizzes.length) {
        ProgressService.to.addStar();
        ProgressService.to.addXP(30);
        GameRewardDialog.show(
          context,
          title: "Kind & Smart Hero! 🌟",
          subtitle: "You made the safest and kindest choices!",
          emoji: "🏆",
          coinsEarned: 30,
          starsEarned: 1,
          onPlayAgain: () {
            setState(() {
              _quizIndex = 0;
              _shuffledQuizzes = List<_HabitQuizItem>.from(_quizPool)..shuffle(_rand);
            });
          },
        );
      } else {
        KidVoiceService.to.speak("Smart choice!");
        setState(() => _quizIndex++);
      }
    } else {
      HapticUtil.heavy();
      AudioService.to.playSoftOops();
      KidVoiceService.to.speak("Oops, let's pick the kind and safe choice!");
    }
  }

  @override
  Widget build(BuildContext context) {
    final filterCat = _tab == 0 ? 'daily' : (_tab == 1 ? 'manners' : 'safety');
    final filtered = _cards.where((c) => c.category == filterCat).toList();

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: MagicalLivingBackground(
        child: Stack(
          children: [
            Column(
              children: [
                GradientAppBar(
                  title: "Good Habits & Safety 🧼",
                  gradient: AppColors.habitsGradient,
                  showLeading: true,
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Obx(() => Text(
                          "${ProgressService.to.completedHabits.length}/${_cards.length}",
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
                      _tabButton(0, "🧼 Habits"),
                      const SizedBox(width: 6),
                      _tabButton(1, "🙏 Manners"),
                      const SizedBox(width: 6),
                      _tabButton(2, "🛡️ Safety"),
                      const SizedBox(width: 6),
                      _tabButton(3, "🎯 Quiz"),
                    ],
                  ),
                ),

                Expanded(
                  child: _tab == 3
                      ? _buildQuiz()
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (_, idx) {
                            final card = filtered[idx];
                            return Obx(() {
                              final done = ProgressService.to.completedHabits
                                  .contains(card.id);
                              return GestureDetector(
                                onTap: () => _onTapHabit(card),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(22),
                                    border: done
                                        ? Border.all(color: AppColors.mint, width: 2.5)
                                        : null,
                                    boxShadow: AppColors.clayShadow,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 64,
                                        height: 64,
                                        decoration: BoxDecoration(
                                          color: card.bgColor,
                                          borderRadius: BorderRadius.circular(18),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          card.emoji,
                                          style: const TextStyle(fontSize: 34),
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    card.title,
                                                    style: const TextStyle(
                                                      fontFamily: 'FredokaOne',
                                                      fontSize: 16,
                                                      color: AppColors.textPrimary,
                                                    ),
                                                  ),
                                                ),
                                                Icon(
                                                  done
                                                      ? Icons.check_circle_rounded
                                                      : Icons.radio_button_unchecked_rounded,
                                                  color: done
                                                      ? AppColors.mint
                                                      : AppColors.textSecondary.withValues(alpha: 0.45),
                                                  size: 22,
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              card.lesson,
                                              style: const TextStyle(
                                                fontFamily: 'Nunito',
                                                fontWeight: FontWeight.w700,
                                                fontSize: 13,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      GestureDetector(
                                        onTap: () => _speakHabitOnly(card),
                                        child: Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: card.bgColor,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.volume_up_rounded,
                                            color: AppColors.textPrimary,
                                            size: 20,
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

  Widget _tabButton(int idx, String label) {
    final active = _tab == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticUtil.light();
          AudioService.to.playTap();
          setState(() => _tab = idx);
          if (idx == 3) {
            KidVoiceService.to.speak(_shuffledQuizzes[_quizIndex].prompt);
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.white.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(16),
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
                fontSize: 11,
                color: active ? AppColors.primary : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuiz() {
    final q = _shuffledQuizzes[_quizIndex];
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
                  "Scenario ${_quizIndex + 1} of ${_shuffledQuizzes.length}",
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(q.emoji, style: const TextStyle(fontSize: 58)),
                const SizedBox(height: 12),
                Text(
                  q.prompt,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'FredokaOne',
                    fontSize: 18,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ...List.generate(q.options.length, (i) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GestureDetector(
                onTap: () => _answerQuiz(i),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: AppColors.clayShadow,
                  ),
                  child: Text(
                    q.options[i],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'FredokaOne',
                      fontSize: 16,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
