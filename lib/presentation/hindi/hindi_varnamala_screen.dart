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

class _HindiChar {
  final String char;
  final String translit;
  final String word;
  final String meaning;
  final String emoji;
  final Color bgColor;

  const _HindiChar({
    required this.char,
    required this.translit,
    required this.word,
    required this.meaning,
    required this.emoji,
    required this.bgColor,
  });
}

/// BabyBillion Inspired Hindi Varnamala (स्वर अ–अः & व्यंजन क–ज्ञ) with Hindi Voice & Quiz.
class HindiVarnamalaScreen extends StatefulWidget {
  const HindiVarnamalaScreen({super.key});

  @override
  State<HindiVarnamalaScreen> createState() => _HindiVarnamalaScreenState();
}

class _HindiVarnamalaScreenState extends State<HindiVarnamalaScreen> {
  final _rand = Random();
  late ConfettiController _confetti;

  /// 0 = Swar, 1 = Vyanjan, 2 = Quiz
  int _tab = 0;

  // Quiz state
  late _HindiChar _quizTarget;
  List<_HindiChar> _quizOptions = [];
  int _quizRound = 0;
  final int _quizTotal = 5;

  static const List<_HindiChar> _swar = [
    _HindiChar(char: 'अ', translit: 'a', word: 'अनार', meaning: 'Pomegranate', emoji: '🍎', bgColor: AppColors.pastelPeach),
    _HindiChar(char: 'आ', translit: 'aa', word: 'आम', meaning: 'Mango', emoji: '🥭', bgColor: AppColors.pastelYellow),
    _HindiChar(char: 'इ', translit: 'i', word: 'इमली', meaning: 'Tamarind', emoji: '🫘', bgColor: AppColors.pastelMint),
    _HindiChar(char: 'ई', translit: 'ee', word: 'ईख', meaning: 'Sugarcane', emoji: '🎋', bgColor: AppColors.pastelSky),
    _HindiChar(char: 'उ', translit: 'u', word: 'उल्लू', meaning: 'Owl', emoji: '🦉', bgColor: AppColors.pastelLavender),
    _HindiChar(char: 'ऊ', translit: 'oo', word: 'ऊन', meaning: 'Wool', emoji: '🧶', bgColor: AppColors.pastelRose),
    _HindiChar(char: 'ऋ', translit: 'ri', word: 'ऋषि', meaning: 'Sage', emoji: '🧘', bgColor: AppColors.pastelPeach),
    _HindiChar(char: 'ए', translit: 'e', word: 'एड़ी', meaning: 'Heel', emoji: '🦶', bgColor: AppColors.pastelYellow),
    _HindiChar(char: 'ऐ', translit: 'ai', word: 'ऐनक', meaning: 'Glasses', emoji: '👓', bgColor: AppColors.pastelSky),
    _HindiChar(char: 'ओ', translit: 'o', word: 'ओखली', meaning: 'Mortar', emoji: '🥣', bgColor: AppColors.pastelMint),
    _HindiChar(char: 'औ', translit: 'au', word: 'औरत', meaning: 'Woman', emoji: '👩', bgColor: AppColors.pastelRose),
    _HindiChar(char: 'अं', translit: 'am', word: 'अंगूर', meaning: 'Grapes', emoji: '🍇', bgColor: AppColors.pastelLavender),
    _HindiChar(char: 'अः', translit: 'aha', word: 'प्रातः', meaning: 'Morning', emoji: '🌅', bgColor: AppColors.pastelYellow),
  ];

  static const List<_HindiChar> _vyanjan = [
    _HindiChar(char: 'क', translit: 'ka', word: 'कबूतर', meaning: 'Pigeon', emoji: '🕊️', bgColor: AppColors.pastelSky),
    _HindiChar(char: 'ख', translit: 'kha', word: 'खरगोश', meaning: 'Rabbit', emoji: '🐇', bgColor: AppColors.pastelRose),
    _HindiChar(char: 'ग', translit: 'ga', word: 'गमला', meaning: 'Flower Pot', emoji: '🪴', bgColor: AppColors.pastelMint),
    _HindiChar(char: 'घ', translit: 'gha', word: 'घर', meaning: 'Home', emoji: '🏠', bgColor: AppColors.pastelPeach),
    _HindiChar(char: 'ङ', translit: 'nga', word: 'रंग', meaning: 'Colors', emoji: '🎨', bgColor: AppColors.pastelLavender),
    _HindiChar(char: 'च', translit: 'cha', word: 'चम्मच', meaning: 'Spoon', emoji: '🥄', bgColor: AppColors.pastelYellow),
    _HindiChar(char: 'छ', translit: 'chha', word: 'छतरी', meaning: 'Umbrella', emoji: '☂️', bgColor: AppColors.pastelSky),
    _HindiChar(char: 'ज', translit: 'ja', word: 'जहाज', meaning: 'Ship', emoji: '🚢', bgColor: AppColors.pastelMint),
    _HindiChar(char: 'झ', translit: 'jha', word: 'झंडा', meaning: 'Flag', emoji: '🇮🇳', bgColor: AppColors.pastelPeach),
    _HindiChar(char: 'ञ', translit: 'nya', word: 'ज्ञान', meaning: 'Knowledge', emoji: '📖', bgColor: AppColors.pastelLavender),
    _HindiChar(char: 'ट', translit: 'ta', word: 'टमाटर', meaning: 'Tomato', emoji: '🍅', bgColor: AppColors.pastelRose),
    _HindiChar(char: 'ठ', translit: 'tha', word: 'ठठेरा', meaning: 'Potsmith', emoji: '🥣', bgColor: AppColors.pastelYellow),
    _HindiChar(char: 'ड', translit: 'da', word: 'डमरू', meaning: 'Drum', emoji: '🥁', bgColor: AppColors.pastelPeach),
    _HindiChar(char: 'ढ', translit: 'dha', word: 'ढोलक', meaning: 'Dholak', emoji: '🪘', bgColor: AppColors.pastelMint),
    _HindiChar(char: 'ण', translit: 'na', word: 'फण', meaning: 'Hood', emoji: '🐍', bgColor: AppColors.pastelSky),
    _HindiChar(char: 'त', translit: 'ta', word: 'तरबूज', meaning: 'Watermelon', emoji: '🍉', bgColor: AppColors.pastelRose),
    _HindiChar(char: 'थ', translit: 'tha', word: 'थर्मस', meaning: 'Flask', emoji: '🥤', bgColor: AppColors.pastelSky),
    _HindiChar(char: 'द', translit: 'da', word: 'दवात', meaning: 'Inkpot', emoji: '🖋️', bgColor: AppColors.pastelLavender),
    _HindiChar(char: 'ध', translit: 'dha', word: 'धनुष', meaning: 'Bow', emoji: '🏹', bgColor: AppColors.pastelYellow),
    _HindiChar(char: 'न', translit: 'na', word: 'नल', meaning: 'Tap', emoji: '🚰', bgColor: AppColors.pastelMint),
    _HindiChar(char: 'प', translit: 'pa', word: 'पतंग', meaning: 'Kite', emoji: '🪁', bgColor: AppColors.pastelPeach),
    _HindiChar(char: 'फ', translit: 'pha', word: 'फल', meaning: 'Fruits', emoji: '🍓', bgColor: AppColors.pastelRose),
    _HindiChar(char: 'ब', translit: 'ba', word: 'बत्तख', meaning: 'Duck', emoji: '🦆', bgColor: AppColors.pastelYellow),
    _HindiChar(char: 'भ', translit: 'bha', word: 'भालू', meaning: 'Bear', emoji: '🐻', bgColor: AppColors.pastelLavender),
    _HindiChar(char: 'म', translit: 'ma', word: 'मछली', meaning: 'Fish', emoji: '🐟', bgColor: AppColors.pastelSky),
    _HindiChar(char: 'य', translit: 'ya', word: 'यज्ञ', meaning: 'Fire Lamp', emoji: '🪔', bgColor: AppColors.pastelPeach),
    _HindiChar(char: 'र', translit: 'ra', word: 'रथ', meaning: 'Chariot', emoji: '🛞', bgColor: AppColors.pastelYellow),
    _HindiChar(char: 'ल', translit: 'la', word: 'लट्टू', meaning: 'Spinning Top', emoji: '🪀', bgColor: AppColors.pastelMint),
    _HindiChar(char: 'व', translit: 'va', word: 'वन', meaning: 'Forest', emoji: '🌲', bgColor: AppColors.pastelSky),
    _HindiChar(char: 'श', translit: 'sha', word: 'शलगम', meaning: 'Turnip', emoji: '🥗', bgColor: AppColors.pastelRose),
    _HindiChar(char: 'ष', translit: 'shha', word: 'षट्कोण', meaning: 'Hexagon', emoji: '⬡', bgColor: AppColors.pastelLavender),
    _HindiChar(char: 'स', translit: 'sa', word: 'सेब', meaning: 'Apple', emoji: '🍎', bgColor: AppColors.pastelPeach),
    _HindiChar(char: 'ह', translit: 'ha', word: 'हाथी', meaning: 'Elephant', emoji: '🐘', bgColor: AppColors.pastelMint),
    _HindiChar(char: 'क्ष', translit: 'ksha', word: 'क्षत्रिय', meaning: 'Warrior', emoji: '🛡️', bgColor: AppColors.pastelYellow),
    _HindiChar(char: 'त्र', translit: 'tra', word: 'त्रिशूल', meaning: 'Trident', emoji: '🔱', bgColor: AppColors.pastelSky),
    _HindiChar(char: 'ज्ञ', translit: 'gya', word: 'ज्ञानी', meaning: 'Scholar', emoji: '🎓', bgColor: AppColors.pastelLavender),
  ];

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    AdService.to.beginActivity();
    _setupQuizQuestion(speak: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      KidVoiceService.to.speak("आओ, हिंदी वर्णमाला सीखें!", languageCode: 'hi-IN');
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _onTapCard(_HindiChar item) {
    HapticUtil.light();
    AudioService.to.playTap();
    ProgressService.to.addVisitedHindi(item.char);
    ProgressService.to.addCoins(2);
    SkillMasteryService.to.recordAttempt(
      skillId: 'hindi_${item.translit}',
      category: 'hindi',
      title: '${item.char} - ${item.word}',
      isCorrect: true,
    );
    KidVoiceService.to.speak(
      "${item.char}, से ${item.word}!",
      languageCode: 'hi-IN',
    );
  }

  void _setupQuizQuestion({bool speak = true}) {
    final combined = [..._swar, ..._vyanjan];
    combined.shuffle(_rand);
    _quizTarget = combined.first;
    _quizOptions = [combined[0], combined[1], combined[2], combined[3]]..shuffle(_rand);
    if (speak) {
      KidVoiceService.to.speak(
        "पहचानो, ${_quizTarget.char}, से ${_quizTarget.word}!",
        languageCode: 'hi-IN',
      );
    }
  }

  void _onQuizAnswer(_HindiChar picked) {
    if (picked.char == _quizTarget.char) {
      HapticUtil.medium();
      AudioService.to.playStar();
      ProgressService.to.addCoins(6);
      ProgressService.to.addVisitedHindi(picked.char);
      _confetti.play();

      if (_quizRound + 1 >= _quizTotal) {
        ProgressService.to.addStar();
        ProgressService.to.addXP(25);
        GameRewardDialog.show(
          context,
          title: "शाबाश! Hindi Star! 🇮🇳",
          subtitle: "You mastered every Hindi Varnamala challenge!",
          emoji: "🪷",
          coinsEarned: 30,
          starsEarned: 1,
          onPlayAgain: () {
            setState(() => _quizRound = 0);
            _setupQuizQuestion(speak: true);
          },
        );
      } else {
        setState(() => _quizRound++);
        Future.delayed(const Duration(milliseconds: 900), () {
          if (mounted && _tab == 2) {
            setState(() => _setupQuizQuestion(speak: true));
          }
        });
      }
    } else {
      HapticUtil.heavy();
      AudioService.to.playSoftOops();
      KidVoiceService.to.speak("फिर से कोशिश करो!", languageCode: 'hi-IN');
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalChars = _swar.length + _vyanjan.length;
    final listToShow = _tab == 0 ? _swar : _vyanjan;

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: MagicalLivingBackground(
        child: Stack(
          children: [
            Column(
              children: [
                GradientAppBar(
                  title: "हिंदी वर्णमाला 🪷",
                  gradient: AppColors.hindiGradient,
                  showLeading: true,
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Obx(() => Text(
                          "${ProgressService.to.visitedHindi.length}/$totalChars",
                          style: const TextStyle(
                            fontFamily: 'FredokaOne',
                            fontSize: 12,
                            color: AppColors.textPrimary,
                          ),
                        )),
                  ),
                ),

                // Tabs
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      _tabPill(0, "स्वर (अ–अः)"),
                      const SizedBox(width: 8),
                      _tabPill(1, "व्यंजन (क–ज्ञ)"),
                      const SizedBox(width: 8),
                      _tabPill(2, "🎯 Quiz"),
                    ],
                  ),
                ),

                Expanded(
                  child: _tab == 2
                      ? _buildQuizView()
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.96,
                          ),
                          itemCount: listToShow.length,
                          itemBuilder: (_, idx) {
                            final item = listToShow[idx];
                            return Obx(() {
                              final seen = ProgressService.to.visitedHindi
                                  .contains(item.char);
                              return GestureDetector(
                                onTap: () => _onTapCard(item),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(22),
                                    border: seen
                                        ? Border.all(
                                            color: AppColors.mint,
                                            width: 2.5,
                                          )
                                        : null,
                                    boxShadow: AppColors.clayShadow,
                                  ),
                                  child: Stack(
                                    children: [
                                      if (seen)
                                        const Align(
                                          alignment: Alignment.topRight,
                                          child: Icon(
                                            Icons.check_circle_rounded,
                                            color: AppColors.mint,
                                            size: 20,
                                          ),
                                        ),
                                      Center(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Container(
                                              width: 64,
                                              height: 64,
                                              decoration: BoxDecoration(
                                                color: item.bgColor,
                                                borderRadius: BorderRadius.circular(18),
                                              ),
                                              alignment: Alignment.center,
                                              child: Text(
                                                item.char,
                                                style: const TextStyle(
                                                  fontSize: 34,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Text(item.emoji,
                                                    style: const TextStyle(fontSize: 18)),
                                                const SizedBox(width: 5),
                                                Flexible(
                                                  child: Text(
                                                    item.word,
                                                    style: const TextStyle(
                                                      fontFamily: 'FredokaOne',
                                                      fontSize: 15,
                                                      color: AppColors.textPrimary,
                                                    ),
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Text(
                                              "${item.translit} • ${item.meaning}",
                                              style: const TextStyle(
                                                fontFamily: 'Nunito',
                                                fontWeight: FontWeight.w700,
                                                fontSize: 11,
                                                color: AppColors.textSecondary,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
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
            if (idx == 2) {
              _quizRound = 0;
              _setupQuizQuestion(speak: true);
            }
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 11),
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
                fontSize: 12,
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
                  "Question ${_quizRound + 1} of $_quizTotal",
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(_quizTarget.emoji, style: const TextStyle(fontSize: 54)),
                const SizedBox(height: 8),
                Text(
                  "Find: ${_quizTarget.word} (${_quizTarget.meaning})",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'FredokaOne',
                    fontSize: 20,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () => KidVoiceService.to.speak(
                    "${_quizTarget.char}, से ${_quizTarget.word}!",
                    languageCode: 'hi-IN',
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.pastelPeach,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      "🔊 सुनें (Listen Again)",
                      style: TextStyle(
                        fontFamily: 'FredokaOne',
                        fontSize: 13,
                        color: Color(0xFFEA580C),
                      ),
                    ),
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
              childAspectRatio: 1.25,
              children: _quizOptions.map((opt) {
                return GestureDetector(
                  onTap: () => _onQuizAnswer(opt),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: AppColors.clayShadow,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          opt.char,
                          style: const TextStyle(
                            fontSize: 44,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          opt.translit,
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
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
