import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/audio_service.dart';
import '../../../services/progress_service.dart';
import '../../shared/widgets/ad_banner_widget.dart';
import '../home_controller.dart';

class _LearnModule {
  final String title;
  final String subtitle;
  final String emoji;
  final String route;
  final List<Color> gradient;
  final Color pastelBg;
  final String badgeText;
  final List<String> ageGroups; // 'toddler', 'preschool', 'explorer'
  final String Function()? progressLabel;
  final double Function()? progressValue;

  const _LearnModule({
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.route,
    required this.gradient,
    required this.pastelBg,
    required this.badgeText,
    required this.ageGroups,
    this.progressLabel,
    this.progressValue,
  });
}

class LearnTabView extends StatefulWidget {
  final HomeController controller;
  const LearnTabView({super.key, required this.controller});

  @override
  State<LearnTabView> createState() => _LearnTabViewState();
}

class _LearnTabViewState extends State<LearnTabView> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _modulesSectionKey = GlobalKey();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToFilteredModules() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _modulesSectionKey.currentContext;
      if (ctx != null && mounted) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeInOutCubic,
          alignment: 0.05,
        );
      }
    });
  }

  List<_LearnModule> get _modules => [
        _LearnModule(
          title: "Alphabet Phonics",
          subtitle: "A–Z phonics sounds & words",
          emoji: "🔤",
          route: AppRoutes.alphabet,
          gradient: AppColors.alphabetGradient,
          pastelBg: AppColors.pastelRose,
          badgeText: "2–6 Yrs",
          ageGroups: const ['toddler', 'preschool', 'explorer'],
          progressLabel: () => "${ProgressService.to.visitedLetters.length}/26",
          progressValue: () => (ProgressService.to.visitedLetters.length / 26).clamp(0.0, 1.0),
        ),
        _LearnModule(
          title: "Numbers 1 to 100",
          subtitle: "Interactive counting & quantities",
          emoji: "🔢",
          route: AppRoutes.numbers,
          gradient: AppColors.numbersGradient,
          pastelBg: AppColors.pastelSky,
          badgeText: "2–6 Yrs",
          ageGroups: const ['toddler', 'preschool', 'explorer'],
          progressLabel: () => "${ProgressService.to.visitedNumbers.length}/100",
          progressValue: () => (ProgressService.to.visitedNumbers.length / 100).clamp(0.0, 1.0),
        ),
        _LearnModule(
          title: "हिंदी वर्णमाला",
          subtitle: "स्वर (अ–अः) व व्यंजन (क–ज्ञ) + क्विज़",
          emoji: "🪷",
          route: AppRoutes.hindiVarnamala,
          gradient: AppColors.hindiGradient,
          pastelBg: AppColors.pastelPeach,
          badgeText: "NEW • Hindi",
          ageGroups: const ['preschool', 'explorer'],
          progressLabel: () => "${ProgressService.to.visitedHindi.length}/49",
          progressValue: () => (ProgressService.to.visitedHindi.length / 49).clamp(0.0, 1.0),
        ),
        _LearnModule(
          title: "Good Habits & Safety",
          subtitle: "Daily habits, magic manners & safety rules",
          emoji: "🧼",
          route: AppRoutes.goodHabits,
          gradient: AppColors.habitsGradient,
          pastelBg: AppColors.pastelMint,
          badgeText: "BabyBillion",
          ageGroups: const ['toddler', 'preschool', 'explorer'],
          progressLabel: () => "${ProgressService.to.completedHabits.length}/15",
          progressValue: () => (ProgressService.to.completedHabits.length / 15).clamp(0.0, 1.0),
        ),
        _LearnModule(
          title: "Opposites World",
          subtitle: "Big vs Small, Hot vs Cold & Quiz",
          emoji: "↔️",
          route: AppRoutes.opposites,
          gradient: AppColors.purpleGradient,
          pastelBg: AppColors.pastelLavender,
          badgeText: "Preschool",
          ageGroups: const ['toddler', 'preschool'],
          progressLabel: () => "${ProgressService.to.visitedOpposites.length}/10",
          progressValue: () => (ProgressService.to.visitedOpposites.length / 10).clamp(0.0, 1.0),
        ),
        _LearnModule(
          title: "Our World & Helpers",
          subtitle: "Community helpers, vehicles & seasons",
          emoji: "🌍",
          route: AppRoutes.worldKnowledge,
          gradient: AppColors.skyGradient,
          pastelBg: AppColors.pastelSky,
          badgeText: "GK Pack",
          ageGroups: const ['preschool', 'explorer'],
          progressLabel: () => "${ProgressService.to.visitedWorldTopics.length}/17",
          progressValue: () => (ProgressService.to.visitedWorldTopics.length / 17).clamp(0.0, 1.0),
        ),
        _LearnModule(
          title: "Music & Piano Studio",
          subtitle: "Rainbow xylophone, songs & animal sounds",
          emoji: "🎹",
          route: AppRoutes.musicStudio,
          gradient: AppColors.musicGradient,
          pastelBg: AppColors.pastelYellow,
          badgeText: "Creative",
          ageGroups: const ['toddler', 'preschool', 'explorer'],
          progressLabel: () => "${ProgressService.to.musicNotesPlayedRx.value} notes",
          progressValue: () => (ProgressService.to.musicNotesPlayedRx.value / 40).clamp(0.0, 1.0),
        ),
        _LearnModule(
          title: "Colors, Shapes & Paint",
          subtitle: "Coloring book canvas & 2D shapes",
          emoji: "🎨",
          route: AppRoutes.colorsShapes,
          gradient: AppColors.colorsShapesGradient,
          pastelBg: AppColors.pastelPeach,
          badgeText: "Arts",
          ageGroups: const ['toddler', 'preschool'],
          progressLabel: () =>
              "${ProgressService.to.visitedColors.length + ProgressService.to.visitedShapes.length}/20",
          progressValue: () =>
              ((ProgressService.to.visitedColors.length + ProgressService.to.visitedShapes.length) / 20)
                  .clamp(0.0, 1.0),
        ),
        _LearnModule(
          title: "Letter Tracing",
          subtitle: "Guided step-by-step ABC writing",
          emoji: "✍️",
          route: AppRoutes.letterTracing,
          gradient: AppColors.alphabetGradient,
          pastelBg: AppColors.pastelRose,
          badgeText: "Writing",
          ageGroups: const ['preschool', 'explorer'],
          progressLabel: () => "${ProgressService.to.visitedLetters.length}/26",
          progressValue: () => (ProgressService.to.visitedLetters.length / 26).clamp(0.0, 1.0),
        ),
        _LearnModule(
          title: "Number Tracing",
          subtitle: "Draw digits 1–20 with finger trails",
          emoji: "🖊️",
          route: AppRoutes.numberTracing,
          gradient: AppColors.numbersGradient,
          pastelBg: AppColors.pastelSky,
          badgeText: "Writing",
          ageGroups: const ['preschool', 'explorer'],
          progressLabel: () => "${ProgressService.to.visitedNumbers.length.clamp(0, 20)}/20",
          progressValue: () => (ProgressService.to.visitedNumbers.length.clamp(0, 20) / 20).clamp(0.0, 1.0),
        ),
        _LearnModule(
          title: "Add & Subtract",
          subtitle: "Visual fruit counting math lessons",
          emoji: "➕",
          route: AppRoutes.earlyMath,
          gradient: AppColors.mintGradient,
          pastelBg: AppColors.pastelMint,
          badgeText: "5–8 Yrs",
          ageGroups: const ['explorer'],
          progressLabel: () => "${ProgressService.to.visitedNumbers.length.clamp(0, 25)}/25",
          progressValue: () => (ProgressService.to.visitedNumbers.length / 25).clamp(0.0, 1.0),
        ),
        _LearnModule(
          title: "Animal Kingdom",
          subtitle: "Real animal voices & wild facts",
          emoji: "🦁",
          route: AppRoutes.animals,
          gradient: AppColors.animalsGradient,
          pastelBg: AppColors.pastelYellow,
          badgeText: "Science",
          ageGroups: const ['toddler', 'preschool', 'explorer'],
          progressLabel: () => "${ProgressService.to.visitedAnimals.length}/24",
          progressValue: () => (ProgressService.to.visitedAnimals.length / 24).clamp(0.0, 1.0),
        ),
        _LearnModule(
          title: "Fruits & Veggies",
          subtitle: "Healthy food flashcards & nutrition",
          emoji: "🍓",
          route: AppRoutes.fruits,
          gradient: AppColors.fruitsVeggiesGradient,
          pastelBg: AppColors.pastelRose,
          badgeText: "Healthy",
          ageGroups: const ['toddler', 'preschool'],
          progressLabel: () => "${ProgressService.to.visitedFruits.length}/35",
          progressValue: () => (ProgressService.to.visitedFruits.length / 35).clamp(0.0, 1.0),
        ),
        _LearnModule(
          title: "Body Parts",
          subtitle: "Learn eyes, ears, hands & head",
          emoji: "🙋",
          route: AppRoutes.bodyParts,
          gradient: AppColors.peachGradient,
          pastelBg: AppColors.pastelPeach,
          badgeText: "2–5 Yrs",
          ageGroups: const ['toddler', 'preschool'],
        ),
        _LearnModule(
          title: "Space Explorer",
          subtitle: "Planets, Sun, Moon & astronauts",
          emoji: "🚀",
          route: AppRoutes.spaceExplorer,
          gradient: AppColors.adventureGradient,
          pastelBg: AppColors.pastelLavender,
          badgeText: "5–8 Yrs",
          ageGroups: const ['preschool', 'explorer'],
        ),
        _LearnModule(
          title: "First Words & Speech",
          subtitle: "Speak words & build vocabulary",
          emoji: "🗣️",
          route: AppRoutes.firstWords,
          gradient: AppColors.voiceGradient,
          pastelBg: AppColors.pastelSky,
          badgeText: "Speech",
          ageGroups: const ['toddler', 'preschool', 'explorer'],
          progressLabel: () => "${ProgressService.to.voicePracticeCountRx.value} spoken",
          progressValue: () => (ProgressService.to.voicePracticeCountRx.value / 15).clamp(0.0, 1.0),
        ),
        _LearnModule(
          title: "Voice Practice",
          subtitle: "Interactive speak-and-score mic",
          emoji: "🎤",
          route: AppRoutes.voice,
          gradient: AppColors.roseGradient,
          pastelBg: AppColors.pastelRose,
          badgeText: "Pronounce",
          ageGroups: const ['preschool', 'explorer'],
          progressLabel: () => "${ProgressService.to.voicePracticeCountRx.value}",
          progressValue: () => (ProgressService.to.voicePracticeCountRx.value / 15).clamp(0.0, 1.0),
        ),
        _LearnModule(
          title: "Nursery Rhymes",
          subtitle: "Animated sing-along classics",
          emoji: "🎵",
          route: AppRoutes.rhymes,
          gradient: AppColors.rhymesGradient,
          pastelBg: AppColors.pastelLavender,
          badgeText: "Sing Along",
          ageGroups: const ['toddler', 'preschool'],
          progressLabel: () => "${ProgressService.to.visitedRhymes.length}/8",
          progressValue: () => (ProgressService.to.visitedRhymes.length / 8).clamp(0.0, 1.0),
        ),
        _LearnModule(
          title: "Illustrated Storybooks",
          subtitle: "Interactive offline moral comics",
          emoji: "📖",
          route: AppRoutes.comicBooks,
          gradient: AppColors.goldGradient,
          pastelBg: AppColors.pastelYellow,
          badgeText: "Stories",
          ageGroups: const ['preschool', 'explorer'],
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Learning Academy 📚",
                  style: TextStyle(
                    fontFamily: 'FredokaOne',
                    fontSize: 28,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Pick an age group or explore all subjects!",
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 14),
                _buildAgeFilterBar(),
              ],
            ),
          ),
        ),

        SliverToBoxAdapter(
          key: _modulesSectionKey,
          child: Obx(() {
            final age = ProgressService.to.selectedAgeGroupRx.value;
            final list = age == 'all'
                ? _modules
                : _modules.where((m) => m.ageGroups.contains(age)).toList();

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: Column(
                children: list.map((mod) => _buildModuleCard(mod)).toList(),
              ),
            );
          }),
        ),

        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: AdBannerWidget(),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 110)),
      ],
    );
  }

  Widget _buildAgeFilterBar() {
    const items = [
      {'id': 'all', 'emoji': '🌟', 'label': 'All Ages', 'sub': 'Every subject & lesson'},
      {'id': 'toddler', 'emoji': '🍼', 'label': '2–3 Yrs (Toddlers)', 'sub': 'Colors, ABC, animals & shapes'},
      {'id': 'preschool', 'emoji': '🎒', 'label': '3–5 Yrs (Preschool)', 'sub': 'Phonics, Hindi, habits & rhyming'},
      {'id': 'explorer', 'emoji': '🚀', 'label': '5–8 Yrs (Explorer)', 'sub': 'Math, space, speech & stories'},
    ];
    return Obx(() {
      final current = ProgressService.to.selectedAgeGroupRx.value;
      return Column(
        children: items.map((item) {
          final selected = current == item['id'];
          return GestureDetector(
            onTap: () {
              HapticUtil.light();
              AudioService.to.playTap();
              ProgressService.to.setAgeGroup(item['id']!);
              _scrollToFilteredModules();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: selected ? Colors.white : Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected ? Colors.white : Colors.white.withValues(alpha: 0.28),
                ),
                boxShadow: selected ? AppColors.softShadow : null,
              ),
              child: Row(
                children: [
                  Text(item['emoji']!, style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['label']!,
                          style: TextStyle(
                            fontFamily: 'FredokaOne',
                            fontSize: 13.5,
                            color: selected ? AppColors.primary : Colors.white,
                          ),
                        ),
                        Text(
                          item['sub']!,
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                            color: selected
                                ? AppColors.textSecondary
                                : Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    selected ? Icons.check_circle_rounded : Icons.arrow_forward_ios_rounded,
                    size: selected ? 20 : 14,
                    color: selected ? AppColors.primary : Colors.white.withValues(alpha: 0.75),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      );
    });
  }

  Widget _buildModuleCard(_LearnModule mod) {
    return GestureDetector(
      onTap: () {
        HapticUtil.light();
        AudioService.to.playTap();
        Get.toNamed(mod.route);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: AppColors.clayShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: mod.pastelBg,
                borderRadius: BorderRadius.circular(18),
              ),
              alignment: Alignment.center,
              child: Text(mod.emoji, style: const TextStyle(fontSize: 32)),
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
                          mod.title,
                          style: const TextStyle(
                            fontFamily: 'FredokaOne',
                            fontSize: 16,
                            color: AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: mod.pastelBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          mod.badgeText,
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontWeight: FontWeight.w800,
                            fontSize: 10,
                            color: mod.gradient.first,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    mod.subtitle,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _buildStatusChip(mod),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: mod.gradient),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chevron_right_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(_LearnModule mod) {
    final progressValueFn = mod.progressValue;
    final progressLabelFn = mod.progressLabel;
    if (progressValueFn == null || progressLabelFn == null) {
      return _statusPill(mod.pastelBg, mod.gradient.first, "Tap to Explore ✨");
    }
    return Obx(() {
      final pct = progressValueFn();
      final lbl = progressLabelFn();
      return _statusPill(
        pct > 0 ? AppColors.pastelMint : mod.pastelBg,
        pct > 0 ? AppColors.mint : mod.gradient.first,
        pct > 0 ? "✓ $lbl Explored" : "Tap to Explore ✨",
      );
    });
  }

  Widget _statusPill(Color bgColor, Color textColor, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w800,
          fontSize: 11,
          color: textColor,
        ),
      ),
    );
  }
}
