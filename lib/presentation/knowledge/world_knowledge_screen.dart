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

class _WorldCard {
  final String id;
  final String category; // helpers, vehicles, seasons
  final String title;
  final String emoji;
  final String fact;
  final Color bgColor;

  const _WorldCard({
    required this.id,
    required this.category,
    required this.title,
    required this.emoji,
    required this.fact,
    required this.bgColor,
  });
}

/// BabyBillion Inspired General Knowledge: Community Helpers, Vehicles & Weather/Seasons.
class WorldKnowledgeScreen extends StatefulWidget {
  const WorldKnowledgeScreen({super.key});

  @override
  State<WorldKnowledgeScreen> createState() => _WorldKnowledgeScreenState();
}

class _WorldKnowledgeScreenState extends State<WorldKnowledgeScreen> {
  final _rand = Random();
  late ConfettiController _confetti;

  /// 0 = Helpers, 1 = Vehicles, 2 = Weather & Seasons, 3 = Quiz
  int _tab = 0;
  int _quizRound = 0;
  final int _quizTotal = 5;
  late _WorldCard _quizTarget;
  List<_WorldCard> _quizChoices = [];

  static const List<_WorldCard> _items = [
    // Community Helpers
    _WorldCard(id: 'doctor', category: 'helpers', title: 'Doctor', emoji: '👩‍⚕️', fact: 'Doctors help check our heartbeat and keep us healthy when we feel sick!', bgColor: AppColors.pastelSky),
    _WorldCard(id: 'firefighter', category: 'helpers', title: 'Firefighter', emoji: '👨‍🚒', fact: 'Firefighters bravely put out fires and rescue people and pets!', bgColor: AppColors.pastelRose),
    _WorldCard(id: 'teacher', category: 'helpers', title: 'Teacher', emoji: '👩‍🏫', fact: 'Teachers help children learn reading, math, art, and kindness!', bgColor: AppColors.pastelYellow),
    _WorldCard(id: 'farmer', category: 'helpers', title: 'Farmer', emoji: '👩‍🌾', fact: 'Farmers grow fresh fruits, wheat, and yummy vegetables for our meals!', bgColor: AppColors.pastelMint),
    _WorldCard(id: 'police', category: 'helpers', title: 'Police Officer', emoji: '👮', fact: 'Police officers keep our streets and neighborhoods safe for everyone!', bgColor: AppColors.pastelLavender),
    _WorldCard(id: 'astronaut', category: 'helpers', title: 'Astronaut', emoji: '👩‍🚀', fact: 'Astronauts fly rockets into outer space to explore stars and planets!', bgColor: AppColors.pastelPeach),

    // Vehicles
    _WorldCard(id: 'firetruck', category: 'vehicles', title: 'Fire Truck', emoji: '🚒', fact: 'Fire trucks carry tall ladders, water hoses, and loud sirens!', bgColor: AppColors.pastelRose),
    _WorldCard(id: 'airplane', category: 'vehicles', title: 'Airplane', emoji: '✈️', fact: 'Airplanes zoom above fluffy clouds to fly families across countries!', bgColor: AppColors.pastelSky),
    _WorldCard(id: 'train', category: 'vehicles', title: 'Train', emoji: '🚂', fact: 'Trains ride fast along metal tracks going choo choo across cities!', bgColor: AppColors.pastelYellow),
    _WorldCard(id: 'ship', category: 'vehicles', title: 'Cargo Ship', emoji: '🚢', fact: 'Ships sail smoothly across deep blue oceans!', bgColor: AppColors.pastelMint),
    _WorldCard(id: 'ambulance', category: 'vehicles', title: 'Ambulance', emoji: '🚑', fact: 'Ambulances rush patients safely to the hospital in emergencies!', bgColor: AppColors.pastelPeach),
    _WorldCard(id: 'rocket', category: 'vehicles', title: 'Space Rocket', emoji: '🚀', fact: 'Space rockets blast off with super power to reach the Moon!', bgColor: AppColors.pastelLavender),

    // Seasons & Weather
    _WorldCard(id: 'sunny', category: 'seasons', title: 'Sunny Summer', emoji: '☀️', fact: 'On sunny summer days, we wear cool clothes and drink cool water!', bgColor: AppColors.pastelYellow),
    _WorldCard(id: 'rainy', category: 'seasons', title: 'Rainy Monsoon', emoji: '🌧️', fact: 'Raindrops water thirsty trees! We use umbrellas and raincoats.', bgColor: AppColors.pastelSky),
    _WorldCard(id: 'winter', category: 'seasons', title: 'Snowy Winter', emoji: '⛄', fact: 'In chilly winter, we wear cozy sweaters, gloves, and warm hats!', bgColor: AppColors.pastelLavender),
    _WorldCard(id: 'spring', category: 'seasons', title: 'Blooming Spring', emoji: '🌸', fact: 'In spring, colorful flowers bloom and butterflies dance outside!', bgColor: AppColors.pastelRose),
    _WorldCard(id: 'rainbow', category: 'seasons', title: 'Rainbow Sky', emoji: '🌈', fact: 'Seven bright colors appear in the sky when sunshine meets rain!', bgColor: AppColors.pastelMint),
  ];

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    AdService.to.beginActivity();
    _setupQuiz(speak: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      KidVoiceService.to.speak("Explore our amazing world of helpers, vehicles, and weather!");
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _onTapTopic(_WorldCard card) {
    HapticUtil.light();
    AudioService.to.playTap();
    ProgressService.to.addVisitedWorldTopic(card.id);
    ProgressService.to.addCoins(2);
    SkillMasteryService.to.recordAttempt(
      skillId: 'world_${card.id}',
      category: 'discovery',
      title: card.title,
      isCorrect: true,
    );
    KidVoiceService.to.speak("${card.title}. ${card.fact}");
  }

  void _setupQuiz({bool speak = true}) {
    final pool = List<_WorldCard>.from(_items)..shuffle(_rand);
    _quizTarget = pool[0];
    _quizChoices = [pool[0], pool[1], pool[2], pool[3]]..shuffle(_rand);
    if (speak) {
      KidVoiceService.to.speak("Who or what is this? ${_quizTarget.fact}");
    }
  }

  void _answerQuiz(_WorldCard picked) {
    if (picked.id == _quizTarget.id) {
      HapticUtil.medium();
      AudioService.to.playStar();
      _confetti.play();
      ProgressService.to.addCoins(6);
      ProgressService.to.addVisitedWorldTopic(picked.id);

      if (_quizRound + 1 >= _quizTotal) {
        ProgressService.to.addStar();
        ProgressService.to.addXP(30);
        GameRewardDialog.show(
          context,
          title: "World Explorer! 🌍",
          subtitle: "You know our helpers, vehicles & seasons!",
          emoji: "🌍",
          coinsEarned: 30,
          starsEarned: 1,
          onPlayAgain: () {
            setState(() => _quizRound = 0);
            _setupQuiz(speak: true);
          },
        );
      } else {
        setState(() => _quizRound++);
        Future.delayed(const Duration(milliseconds: 900), () {
          if (mounted && _tab == 3) {
            setState(() => _setupQuiz(speak: true));
          }
        });
      }
    } else {
      HapticUtil.heavy();
      AudioService.to.playSoftOops();
      KidVoiceService.to.speak("Listen to the clue again!");
    }
  }

  @override
  Widget build(BuildContext context) {
    final cat = _tab == 0 ? 'helpers' : (_tab == 1 ? 'vehicles' : 'seasons');
    final filtered = _items.where((e) => e.category == cat).toList();

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: MagicalLivingBackground(
        child: Stack(
          children: [
            Column(
              children: [
                GradientAppBar(
                  title: "Our World 🌍",
                  gradient: AppColors.skyGradient,
                  showLeading: true,
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Obx(() => Text(
                          "${ProgressService.to.visitedWorldTopics.length}/${_items.length}",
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
                      _tabPill(0, "👩‍⚕️ Helpers"),
                      const SizedBox(width: 6),
                      _tabPill(1, "🚒 Vehicles"),
                      const SizedBox(width: 6),
                      _tabPill(2, "🌦️ Weather"),
                      const SizedBox(width: 6),
                      _tabPill(3, "🎯 Quiz"),
                    ],
                  ),
                ),

                Expanded(
                  child: _tab == 3
                      ? _buildQuizView()
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.90,
                          ),
                          itemCount: filtered.length,
                          itemBuilder: (_, idx) {
                            final item = filtered[idx];
                            return Obx(() {
                              final seen = ProgressService.to.visitedWorldTopics
                                  .contains(item.id);
                              return GestureDetector(
                                onTap: () => _onTapTopic(item),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(22),
                                    border: seen
                                        ? Border.all(color: AppColors.mint, width: 2.5)
                                        : null,
                                    boxShadow: AppColors.clayShadow,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 66,
                                        height: 66,
                                        decoration: BoxDecoration(
                                          color: item.bgColor,
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          item.emoji,
                                          style: const TextStyle(fontSize: 36),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        item.title,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontFamily: 'FredokaOne',
                                          fontSize: 15,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item.fact,
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: 'Nunito',
                                          fontWeight: FontWeight.w700,
                                          fontSize: 11,
                                          color: AppColors.textSecondary,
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

  Widget _tabPill(int idx, String label) {
    final active = _tab == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticUtil.light();
          AudioService.to.playTap();
          setState(() {
            _tab = idx;
            if (idx == 3) {
              _quizRound = 0;
              _setupQuiz(speak: true);
            }
          });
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

  Widget _buildQuizView() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Column(
        children: [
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
                Text(
                  "Riddle ${_quizRound + 1} of $_quizTotal",
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _quizTarget.fact,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'FredokaOne',
                    fontSize: 17,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 1.12,
              children: _quizChoices.map((opt) {
                return GestureDetector(
                  onTap: () => _answerQuiz(opt),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: AppColors.clayShadow,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(opt.emoji, style: const TextStyle(fontSize: 44)),
                        const SizedBox(height: 8),
                        Text(
                          opt.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'FredokaOne',
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
