import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../shared/widgets/gradient_app_bar.dart';
import '../../shared/widgets/magical_living_background.dart';
import '../../shared/widgets/game_reward_dialog.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/ad_service.dart';
import '../../../services/audio_service.dart';
import '../../../services/kid_voice_service.dart';
import '../../../services/progress_service.dart';
import '../../../services/sticker_service.dart';
import '../../../services/skill_mastery_service.dart';

class _SurpriseCollectible {
  final String name;
  final String emoji;
  final String fact;
  final String stickerCategory;

  const _SurpriseCollectible({
    required this.name,
    required this.emoji,
    required this.fact,
    required this.stickerCategory,
  });
}

class _EggSlot {
  final String themeName;
  final Color primaryColor;
  final Color spotColor;
  final _SurpriseCollectible surprise;
  int taps;
  bool hatched;

  _EggSlot({
    required this.themeName,
    required this.primaryColor,
    required this.spotColor,
    required this.surprise,
    this.taps = 0,
    this.hatched = false,
  });
}

/// RV AppStudios / Surprise Eggs Hatching Adventure.
/// Tap colorful eggs 3 times to crack and hatch toy collectibles, facts, stickers & coins!
class SurpriseEggsGame extends StatefulWidget {
  const SurpriseEggsGame({super.key});

  @override
  State<SurpriseEggsGame> createState() => _SurpriseEggsGameState();
}

class _SurpriseEggsGameState extends State<SurpriseEggsGame> {
  final _rand = Random();
  late ConfettiController _confetti;

  List<_EggSlot> _basket = [];
  _SurpriseCollectible? _lastHatched;
  int _hatchedInBasket = 0;

  static const List<_SurpriseCollectible> _pool = [
    _SurpriseCollectible(name: 'Baby T-Rex', emoji: '🦖', fact: 'T-Rex lived millions of years ago and had giant teeth!', stickerCategory: 'animals'),
    _SurpriseCollectible(name: 'Sparkle Unicorn', emoji: '🦄', fact: 'Unicorns love rainbows and spreading magic!', stickerCategory: 'stars'),
    _SurpriseCollectible(name: 'Space Rocket', emoji: '🚀', fact: 'Rockets fly astronauts all the way to the moon!', stickerCategory: 'space'),
    _SurpriseCollectible(name: 'Sunny Lion', emoji: '🦁', fact: 'Lions are the kings of the savannah and roar very loudly!', stickerCategory: 'animals'),
    _SurpriseCollectible(name: 'Blue Whale', emoji: '🐋', fact: 'Blue whales are the biggest animals in the whole ocean!', stickerCategory: 'animals'),
    _SurpriseCollectible(name: 'Fire Truck', emoji: '🚒', fact: 'Fire trucks rush with sirens to help keep everyone safe!', stickerCategory: 'world'),
    _SurpriseCollectible(name: 'Monarch Butterfly', emoji: '🦋', fact: 'Butterflies taste flowers with their tiny feet!', stickerCategory: 'animals'),
    _SurpriseCollectible(name: 'Cute Panda', emoji: '🐼', fact: 'Giant pandas love munching crisp green bamboo all day!', stickerCategory: 'animals'),
    _SurpriseCollectible(name: 'Saturn Planet', emoji: '🪐', fact: 'Saturn has sparkling rings made of ice and rocks!', stickerCategory: 'space'),
    _SurpriseCollectible(name: 'Happy Penguin', emoji: '🐧', fact: 'Penguins cannot fly, but they are super fast swimmers!', stickerCategory: 'animals'),
    _SurpriseCollectible(name: 'Rainbow Frog', emoji: '🐸', fact: 'Frogs leap super far with their strong back legs!', stickerCategory: 'animals'),
    _SurpriseCollectible(name: 'Teddy Bear', emoji: '🧸', fact: 'Teddy bears give the warmest hugs before bedtime!', stickerCategory: 'rewards'),
  ];

  static const List<Map<String, dynamic>> _eggThemes = [
    {'name': 'Ruby Egg', 'primary': Color(0xFFEF4444), 'spot': Color(0xFFFCA5A5)},
    {'name': 'Sky Egg', 'primary': Color(0xFF3B82F6), 'spot': Color(0xFF93C5FD)},
    {'name': 'Emerald Egg', 'primary': Color(0xFF10B981), 'spot': Color(0xFF6EE7B7)},
    {'name': 'Sunburst Egg', 'primary': Color(0xFFF59E0B), 'spot': Color(0xFFFDE68A)},
    {'name': 'Berry Egg', 'primary': Color(0xFFEC4899), 'spot': Color(0xFFF9A8D4)},
    {'name': 'Violet Egg', 'primary': Color(0xFF8B5CF6), 'spot': Color(0xFFC4B5FD)},
  ];

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    AdService.to.beginActivity();
    _fillNewBasket();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      KidVoiceService.to.speak("Tap each surprise egg three times to hatch it!");
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _fillNewBasket() {
    final shuffled = List<_SurpriseCollectible>.from(_pool)..shuffle(_rand);
    setState(() {
      _hatchedInBasket = 0;
      _lastHatched = null;
      _basket = List.generate(6, (i) {
        final theme = _eggThemes[i % _eggThemes.length];
        return _EggSlot(
          themeName: theme['name'] as String,
          primaryColor: theme['primary'] as Color,
          spotColor: theme['spot'] as Color,
          surprise: shuffled[i],
        );
      });
    });
  }

  void _tapEgg(int idx) {
    final slot = _basket[idx];
    if (slot.hatched) {
      HapticUtil.light();
      KidVoiceService.to.speak("${slot.surprise.name}! ${slot.surprise.fact}");
      return;
    }

    if (slot.taps < 2) {
      HapticUtil.medium();
      AudioService.to.playEggCrack();
      setState(() => slot.taps++);
      return;
    }

    // 3rd tap: HATCH!
    HapticUtil.heavy();
    AudioService.to.playPop();
    Future.delayed(const Duration(milliseconds: 160), () => AudioService.to.playStar());
    _confetti.play();

    setState(() {
      slot.taps = 3;
      slot.hatched = true;
      _hatchedInBasket++;
      _lastHatched = slot.surprise;
    });

    ProgressService.to.addCoins(10);
    ProgressService.to.addXP(15);
    ProgressService.to.incrementHatchedEggs();
    StickerService.to.unlockRandomSticker(
      category: slot.surprise.stickerCategory,
      showOverlay: false,
    );
    SkillMasteryService.to.recordAttempt(
      skillId: 'egg_${slot.surprise.name.toLowerCase().replaceAll(' ', '_')}',
      category: 'discovery',
      title: slot.surprise.name,
      isCorrect: true,
    );

    KidVoiceService.to.speak("Yay! You hatched ${slot.surprise.name}! ${slot.surprise.fact}");

    if (_hatchedInBasket >= _basket.length) {
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (!mounted) return;
        ProgressService.to.addStar();
        ProgressService.to.incrementMiniGamesPlayed();
        GameRewardDialog.show(
          context,
          title: "Basket Hatched! 🐣",
          subtitle: "You discovered all 6 surprise toys & unlocked stickers!",
          emoji: slot.surprise.emoji,
          coinsEarned: 60,
          starsEarned: 1,
          onPlayAgain: _fillNewBasket,
        );
      });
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
                  title: "Surprise Eggs 🥚",
                  gradient: AppColors.goldGradient,
                  showLeading: true,
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Obx(() => Text(
                          "🥚 ${ProgressService.to.hatchedEggsCountRx.value}",
                          style: const TextStyle(
                            fontFamily: 'FredokaOne',
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                        )),
                  ),
                ),

                // Discovery Info Banner
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: AppColors.clayShadow,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppColors.pastelYellow,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _lastHatched?.emoji ?? "🥚",
                          style: const TextStyle(fontSize: 30),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _lastHatched != null
                                  ? "Found ${_lastHatched!.name}!"
                                  : "Tap Any Egg 3 Times!",
                              style: const TextStyle(
                                fontFamily: 'FredokaOne',
                                fontSize: 16,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              _lastHatched != null
                                  ? _lastHatched!.fact
                                  : "Crack eggs for surprise toys & stickers! ($_hatchedInBasket/6)",
                              style: const TextStyle(
                                fontFamily: 'Nunito',
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // 6-Egg Basket Grid
                Expanded(
                  child: SafeArea(
                    top: false,
                    child: GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.05,
                      ),
                    itemCount: _basket.length,
                    itemBuilder: (_, idx) {
                      final slot = _basket[idx];
                      return GestureDetector(
                        onTap: () => _tapEgg(idx),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                              color: slot.hatched
                                  ? slot.primaryColor
                                  : Colors.white,
                              width: 3,
                            ),
                            boxShadow: AppColors.clayShadow,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (slot.hatched) ...[
                                Text(
                                  slot.surprise.emoji,
                                  style: const TextStyle(fontSize: 58),
                                ).animate().scale(
                                      begin: const Offset(0.3, 0.3),
                                      end: const Offset(1.0, 1.0),
                                      duration: 450.ms,
                                      curve: Curves.elasticOut,
                                    ),
                                const SizedBox(height: 8),
                                Text(
                                  slot.surprise.name,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontFamily: 'FredokaOne',
                                    fontSize: 15,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const Text(
                                  "Tap to hear fact 🔊",
                                  style: TextStyle(
                                    fontFamily: 'Nunito',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ] else ...[
                                AnimatedRotation(
                                  turns: slot.taps == 0
                                      ? 0
                                      : (slot.taps == 1 ? -0.025 : 0.03),
                                  duration: const Duration(milliseconds: 140),
                                  child: CustomPaint(
                                    size: const Size(82, 102),
                                    painter: _EggPainter(
                                      primaryColor: slot.primaryColor,
                                      spotColor: slot.spotColor,
                                      crackLevel: slot.taps,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(3, (dotIdx) {
                                    final cracked = dotIdx < slot.taps;
                                    return Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 3),
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: cracked
                                            ? slot.primaryColor
                                            : AppColors.pastelLavender,
                                        shape: BoxShape.circle,
                                      ),
                                    );
                                  }),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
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
                shouldLoop: false,
                colors: const [
                  AppColors.gold,
                  AppColors.mint,
                  AppColors.skyBlue,
                  Colors.pinkAccent,
                  Colors.orangeAccent,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EggPainter extends CustomPainter {
  final Color primaryColor;
  final Color spotColor;
  final int crackLevel;

  _EggPainter({
    required this.primaryColor,
    required this.spotColor,
    required this.crackLevel,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final eggPath = Path()
      ..moveTo(w * 0.5, 0)
      ..cubicTo(w * 0.88, h * 0.05, w, h * 0.45, w * 0.96, h * 0.7)
      ..cubicTo(w * 0.92, h * 0.92, w * 0.72, h, w * 0.5, h)
      ..cubicTo(w * 0.28, h, w * 0.08, h * 0.92, w * 0.04, h * 0.7)
      ..cubicTo(0, h * 0.45, w * 0.12, h * 0.05, w * 0.5, 0)
      ..close();

    final gradientPaint = Paint()
      ..shader = LinearGradient(
        colors: [primaryColor.withValues(alpha: 0.82), primaryColor],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.save();
    canvas.clipPath(eggPath);
    canvas.drawPath(eggPath, gradientPaint);

    // Polka spots
    final spotPaint = Paint()..color = spotColor.withValues(alpha: 0.55);
    canvas.drawCircle(Offset(w * 0.28, h * 0.34), 10, spotPaint);
    canvas.drawCircle(Offset(w * 0.68, h * 0.48), 13, spotPaint);
    canvas.drawCircle(Offset(w * 0.38, h * 0.72), 11, spotPaint);
    canvas.drawCircle(Offset(w * 0.62, h * 0.22), 7, spotPaint);

    // Gloss shine
    final shinePaint = Paint()..color = Colors.white.withValues(alpha: 0.35);
    canvas.drawOval(
      Rect.fromLTWH(w * 0.22, h * 0.12, w * 0.16, h * 0.28),
      shinePaint,
    );

    // Crack zig-zags
    if (crackLevel >= 1) {
      final crackPaint = Paint()
        ..color = Colors.white
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      final p1 = Path()
        ..moveTo(w * 0.48, h * 0.35)
        ..lineTo(w * 0.36, h * 0.45)
        ..lineTo(w * 0.54, h * 0.52)
        ..lineTo(w * 0.42, h * 0.62);
      canvas.drawPath(p1, crackPaint);

      if (crackLevel >= 2) {
        final p2 = Path()
          ..moveTo(w * 0.12, h * 0.50)
          ..lineTo(w * 0.30, h * 0.44)
          ..lineTo(w * 0.54, h * 0.52)
          ..lineTo(w * 0.72, h * 0.42)
          ..lineTo(w * 0.88, h * 0.52);
        canvas.drawPath(p2, crackPaint);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _EggPainter old) =>
      old.crackLevel != crackLevel || old.primaryColor != primaryColor;
}
