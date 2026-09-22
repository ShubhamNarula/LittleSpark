import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/haptic_util.dart';
import '../../services/audio_service.dart';
import '../../services/kid_voice_service.dart';
import '../../services/progress_service.dart';
import '../../services/skill_mastery_service.dart';
import '../shared/widgets/gradient_app_bar.dart';

class PlanetInfo {
  final String name;
  final String emoji;
  final String tag;
  final String fact;
  final int colorHex;

  const PlanetInfo({
    required this.name,
    required this.emoji,
    required this.tag,
    required this.fact,
    required this.colorHex,
  });
}

class SpaceExplorerScreen extends StatefulWidget {
  const SpaceExplorerScreen({Key? key}) : super(key: key);

  @override
  State<SpaceExplorerScreen> createState() => _SpaceExplorerScreenState();
}

class _SpaceExplorerScreenState extends State<SpaceExplorerScreen> {
  late ConfettiController _confetti;

  static const List<PlanetInfo> _planets = [
    PlanetInfo(name: 'Sun', emoji: '☀️', tag: 'Giant Star', fact: 'The Sun gives warmth and bright golden light to our entire solar system!', colorHex: 0xFFF59E0B),
    PlanetInfo(name: 'Mercury', emoji: '🪨', tag: 'Smallest Planet', fact: 'Mercury is the closest planet to the Sun and has rocky craters!', colorHex: 0xFF94A3B8),
    PlanetInfo(name: 'Venus', emoji: '🌟', tag: 'Brightest Planet', fact: 'Venus is very warm with thick swirling golden clouds!', colorHex: 0xFFFBBF24),
    PlanetInfo(name: 'Earth', emoji: '🌍', tag: 'Our Home', fact: 'Earth has sparkling blue oceans, green trees, and all of us!', colorHex: 0xFF10B981),
    PlanetInfo(name: 'Moon', emoji: '🌙', tag: 'Night Light', fact: 'The Moon orbits Earth and shines softly during the peaceful night.', colorHex: 0xFFCBD5E1),
    PlanetInfo(name: 'Mars', emoji: '🔴', tag: 'Red Planet', fact: 'Mars is known as the Red Planet because its soil is rusty red!', colorHex: 0xFFEF4444),
    PlanetInfo(name: 'Jupiter', emoji: '🪐', tag: 'Biggest Planet', fact: 'Jupiter is the largest planet and has a giant swirling red storm!', colorHex: 0xFFD97706),
    PlanetInfo(name: 'Saturn', emoji: '🪐', tag: 'Ringed Planet', fact: 'Saturn has stunning rings made of glistening ice and space dust!', colorHex: 0xFFF59E0B),
    PlanetInfo(name: 'Uranus', emoji: '🧊', tag: 'Ice Giant', fact: 'Uranus is a cool cyan ice giant that spins on its side!', colorHex: 0xFF06B6D4),
    PlanetInfo(name: 'Neptune', emoji: '🌊', tag: 'Windy Blue', fact: 'Neptune is a deep blue planet with wild howling supersonic winds!', colorHex: 0xFF3B82F6),
  ];

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    KidVoiceService.to.speak("Welcome Space Explorer! Tap any planet to explore the solar system!");
  }

  void _onPlanetTap(PlanetInfo planet) {
    HapticUtil.light();
    AudioService.to.playTap();

    KidVoiceService.to.speak("${planet.name}. ${planet.fact}");

    ProgressService.to.addXP(15);
    ProgressService.to.addStar();
    SkillMasteryService.to.recordAttempt(
      skillId: 'space_${planet.name.toLowerCase()}',
      category: 'vocabulary',
      title: 'Space: ${planet.name}',
      isCorrect: true,
    );

    _showPlanetDialog(planet);
  }

  void _showPlanetDialog(PlanetInfo planet) {
    final color = Color(planet.colorHex);

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.0)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(planet.emoji, style: const TextStyle(fontSize: 64.0)),
              const SizedBox(height: 12.0),
              Text(
                planet.name,
                style: AppTextStyles.displaySmall.copyWith(fontSize: 28.0, color: color),
              ),
              const SizedBox(height: 4.0),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Text(
                  planet.tag,
                  style: AppTextStyles.bodySmallBold.copyWith(color: color),
                ),
              ),
              const SizedBox(height: 16.0),
              Text(
                planet.fact,
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textPrimary, fontSize: 16.0),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20.0),
              ElevatedButton.icon(
                onPressed: () => KidVoiceService.to.speak(planet.fact),
                icon: const Icon(Icons.volume_up_rounded),
                label: const Text("Listen to Fact 🚀"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
                ),
              ),
            ],
          ),
        ),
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
                title: "Space Explorer 🚀",
                gradient: const [Color(0xFF312E81), Color(0xFF8B5CF6)],
                showLeading: true,
              ),

              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16.0),
                  physics: const BouncingScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14.0,
                    mainAxisSpacing: 14.0,
                    childAspectRatio: 1.1,
                  ),
                  itemCount: _planets.length,
                  itemBuilder: (ctx, i) {
                    final planet = _planets[i];
                    final color = Color(planet.colorHex);

                    return GestureDetector(
                      onTap: () => _onPlanetTap(planet),
                      child: Container(
                        padding: const EdgeInsets.all(14.0),
                        decoration: BoxDecoration(
                          color: AppColors.bgMid,
                          borderRadius: BorderRadius.circular(24.0),
                          border: Border.all(color: color.withOpacity(0.35), width: 1.5),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x08000000),
                              blurRadius: 8.0,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Text(planet.emoji, style: const TextStyle(fontSize: 38.0)),
                            ),
                            const SizedBox(height: 6.0),
                            Text(
                              planet.name,
                              style: AppTextStyles.bodyLargeBold.copyWith(color: AppColors.textPrimary, fontSize: 17.0),
                            ),
                            Text(
                              planet.tag,
                              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary, fontSize: 11.0),
                            ),
                          ],
                        ),
                      ),
                    ).animate(delay: (i * 35).ms).scale(duration: 250.ms);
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
              numberOfParticles: 25,
              colors: const [AppColors.gold, AppColors.mint, AppColors.coral, AppColors.skyBlue],
            ),
          ),
        ],
      ),
    );
  }
}
