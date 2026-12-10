import 'dart:async';
import '../../profile/widgets/parent_zone_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/audio_service.dart';
import '../../../services/progress_service.dart';
import '../../../services/tts_service.dart';
import '../../shared/widgets/ad_banner_widget.dart';
import '../../shared/widgets/bouncy_tap_widget.dart';
import '../home_controller.dart';

class HomeTabView extends StatefulWidget {
  final HomeController controller;

  const HomeTabView({super.key, required this.controller});

  @override
  State<HomeTabView> createState() => _HomeTabViewState();
}

class _HomeTabViewState extends State<HomeTabView> {
  int _avatarTapCount = 0;
  String? _avatarSpeechBubble;
  Timer? _bubbleTimer;
  int _starTapCount = 0;
  bool _showStarSparkles = false;
  final GlobalKey _recommendedKey = GlobalKey();

  void _scrollToRecommended() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _recommendedKey.currentContext;
      if (ctx != null && mounted) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeInOutCubic,
          alignment: 0.15,
        );
      }
    });
  }

  @override
  void dispose() {
    _bubbleTimer?.cancel();
    super.dispose();
  }

  void _onAvatarTapped() {
    HapticUtil.medium();
    AudioService.to.playStar();
    setState(() {
      _avatarTapCount++;
      final greetings = [
        "Yay! Let's learn! ⭐",
        "You're a superstar! 🌟",
        "Ready for an adventure? 🚀",
        "High five, champ! ✋",
        "Keep shining bright! ✨",
      ];
      _avatarSpeechBubble = greetings[_avatarTapCount % greetings.length];
    });

    if (Get.isRegistered<TtsService>()) {
      TtsService.to.speak(_avatarSpeechBubble!);
    }

    _bubbleTimer?.cancel();
    _bubbleTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _avatarSpeechBubble = null);
      }
    });
  }

  void _onStarTapped() {
    HapticUtil.heavy();
    AudioService.to.playStar();
    setState(() {
      _starTapCount++;
      _showStarSparkles = true;
    });

    Timer(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() => _showStarSparkles = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── 1. Top Bar: Hamburger Menu, Child Lock & Search ────────
          _buildTopBar(context),
          const SizedBox(height: 10.0),

          // ── 2. Hero Header: Greeting + 3D Mascot Character ────────
          _buildHeroGreeting(),
          const SizedBox(height: 12.0),

          // ── 2b. Age Mode Switcher (BabyBillion Curriculum Filter) ─
          _buildAgeModeSelector(),
          const SizedBox(height: 12.0),

          // ── 3. Animated Hero Feature Banner (With Motion & Particles)
          const AnimatedHeroBanner(),
          const SizedBox(height: 16.0),

          // ── 4. Quick Category Icons (Stories, Math, Science, Arts) ─
          _buildQuickCategories(),
          const SizedBox(height: 16.0),

          // ── 5. Daily Goal Card with 3D Smiling Star ────────────────
          _buildDailyGoalCard(),
          const SizedBox(height: 16.0),

          // ── 6. Continue Learning Section ───────────────────────────
          _buildContinueLearning(),
          const SizedBox(height: 14.0),

          // ── 7. De-Congested In-Feed Mobile Ad Card ─────────────────
          _buildAdBannerSection(),
          const SizedBox(height: 14.0),

          // ── 8. Recommended for You Section ─────────────────────────
          _buildRecommendedSection(),
          const SizedBox(height: 36.0),
        ],
      ),
    );
  }

  // ── Top Bar ──────────────────────────────────────────────────────
  Widget _buildTopBar(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Parent Menu Button
        BouncyTapWidget(
          onTap: () {
            Get.dialog(const ParentZoneDialog());
          },
          child: Container(
            width: 44.0,
            height: 44.0,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.0),
              border: Border.all(color: AppColors.cardBorder, width: 1.0),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.menu_rounded,
              color: AppColors.textPrimary,
              size: 24.0,
            ),
          ),
        ),

        // Title / Logo Tag
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "LittleSpark",
              style: AppTextStyles.headingMedium.copyWith(
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(width: 4),
            const Text("✨", style: TextStyle(fontSize: 16.0))
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .scale(begin: const Offset(0.8, 0.8), end: const Offset(1.2, 1.2), duration: 1200.ms),
          ],
        ),

        // Right Action Row (Search / Explore Jump)
        BouncyTapWidget(
          onTap: () {
            widget.controller.changeTab(1); // Jump to Learn tab
          },
          child: Container(
            width: 44.0,
            height: 44.0,
            decoration: const BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x127C5CFC),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.search_rounded,
              color: AppColors.primary,
              size: 22.0,
            ),
          ),
        ),
      ],
    );
  }

  // ── Hero Greeting with Interactive 3D Character ─────────────────
  Widget _buildHeroGreeting() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Left text column
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Hi, Champ! 👋",
                style: AppTextStyles.headingSmall.copyWith(
                  color: Colors.white,
                  fontSize: 18.0,
                ),
              ),
              const SizedBox(height: 4.0),
              Text(
                "Ready to learn\nsomething awesome\ntoday?",
                style: AppTextStyles.headingLarge.copyWith(
                  fontSize: 22.0,
                  height: 1.2,
                  color: AppColors.gold,
                ),
              ),
            ],
          ),
        ),

        // Right 3D Character Avatar Mascot (Interactive & Talks on tap!)
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // Floating Speech Bubble when tapped
            if (_avatarSpeechBubble != null)
              Positioned(
                top: -30.0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14.0),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x28000000),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Text(
                    _avatarSpeechBubble!,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 11.0,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                )
                    .animate()
                    .scale(curve: Curves.elasticOut, duration: 400.ms)
                    .fadeIn(),
              ),

            BouncyTapWidget(
              onTap: _onAvatarTapped,
              child: Container(
                width: 100.0,
                height: 110.0,
                alignment: Alignment.center,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Soft background glow
                    Container(
                      width: 80.0,
                      height: 80.0,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [Color(0x33EDE9FE), Colors.transparent],
                        ),
                      ),
                    ),
                    // 3D Avatar representation
                    Container(
                      width: 85.0,
                      height: 85.0,
                      decoration: BoxDecoration(
                        color: AppColors.pastelLavender,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary.withOpacity(0.3), width: 2.0),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1F7C5CFC),
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Obx(() => Text(
                              widget.controller.selectedAvatar.value,
                              style: const TextStyle(fontSize: 48.0),
                            )),
                      ),
                    )
                        .animate(key: ValueKey(_avatarTapCount))
                        .rotate(
                          begin: 0,
                          end: _avatarTapCount > 0 ? 1.0 : 0.0,
                          duration: 600.ms,
                          curve: Curves.easeInOutBack,
                        )
                        .scale(
                          begin: const Offset(1, 1),
                          end: const Offset(1.15, 1.15),
                          duration: 300.ms,
                          curve: Curves.easeOutBack,
                        )
                        .then()
                        .scale(
                          begin: const Offset(1.15, 1.15),
                          end: const Offset(1, 1),
                          duration: 300.ms,
                        ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── Age Mode Selector (Vertical List — Zero Horizontal Clipping) ──
  Widget _buildAgeModeSelector() {
    const items = [
      {'id': 'all', 'emoji': '🌟', 'label': 'All Ages', 'sub': 'Full kids learning playground'},
      {'id': 'toddler', 'emoji': '🍼', 'label': '2–3 Yrs (Toddlers)', 'sub': 'Animals, fruits, colors & shapes'},
      {'id': 'preschool', 'emoji': '🎒', 'label': '3–5 Yrs (Preschool)', 'sub': 'Phonics, Hindi, habits & games'},
      {'id': 'explorer', 'emoji': '🚀', 'label': '5–8 Yrs (Explorer)', 'sub': 'Math, space, speech & stories'},
    ];
    return Obx(() {
      final current = widget.controller.selectedAgeGroup.value;
      return Column(
        children: items.map((item) {
          final selected = current == item['id'];
          return Padding(
            padding: const EdgeInsets.only(bottom: 7.0),
            child: BouncyTapWidget(
              onTap: () {
                HapticUtil.light();
                AudioService.to.playTap();
                widget.controller.setAgeGroup(item['id']!);
                _scrollToRecommended();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 9.0),
                decoration: BoxDecoration(
                  color: selected ? Colors.white : Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(18.0),
                  border: Border.all(
                    color: selected ? Colors.white : Colors.white.withValues(alpha: 0.30),
                  ),
                  boxShadow: selected ? AppColors.softShadow : null,
                ),
                child: Row(
                  children: [
                    Text(item['emoji']!, style: const TextStyle(fontSize: 19.0)),
                    const SizedBox(width: 10.0),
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
                              fontSize: 11.0,
                              color: selected
                                  ? AppColors.textSecondary
                                  : Colors.white.withValues(alpha: 0.82),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      selected ? Icons.check_circle_rounded : Icons.arrow_forward_ios_rounded,
                      size: selected ? 20.0 : 14.0,
                      color: selected ? AppColors.primary : Colors.white.withValues(alpha: 0.78),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      );
    });
  }

  // ── Quick Category Grid (Music, Eggs, Hindi, Habits + Basics) ───
  Widget _buildQuickCategories() {
    final topRow = [
      {
        'title': 'Music',
        'icon': '🎹',
        'bg': AppColors.pastelYellow,
        'route': AppRoutes.musicStudio,
      },
      {
        'title': 'Eggs',
        'icon': '🥚',
        'bg': AppColors.pastelPeach,
        'route': AppRoutes.surpriseEggs,
      },
      {
        'title': 'Hindi',
        'icon': '🪷',
        'bg': AppColors.pastelRose,
        'route': AppRoutes.hindiVarnamala,
      },
      {
        'title': 'Habits',
        'icon': '🧼',
        'bg': AppColors.pastelMint,
        'route': AppRoutes.goodHabits,
      },
    ];

    final bottomRow = [
      {
        'title': 'Letters',
        'icon': '🔤',
        'bg': AppColors.pastelRose,
        'route': AppRoutes.alphabet,
      },
      {
        'title': 'Math',
        'icon': '🔢',
        'bg': AppColors.pastelSky,
        'route': AppRoutes.numbers,
      },
      {
        'title': 'Shadow',
        'icon': '🔍',
        'bg': AppColors.pastelMint,
        'route': AppRoutes.shadowMatch,
      },
      {
        'title': 'Comics',
        'icon': '📖',
        'bg': AppColors.pastelLavender,
        'route': AppRoutes.comicBooks,
      },
    ];

    Widget buildRow(List<Map<String, Object>> rowItems, int rowOffset) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: rowItems.asMap().entries.map((entry) {
          final index = entry.key + rowOffset;
          final cat = entry.value;
          final title = cat['title'] as String;
          final icon = cat['icon'] as String;
          final bg = cat['bg'] as Color;
          final route = cat['route'] as String;

          return Expanded(
            child: BouncyTapWidget(
              onTap: () {
                Get.toNamed(route);
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4.0),
                padding: const EdgeInsets.symmetric(vertical: 11.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20.0),
                  border: Border.all(color: AppColors.cardBorder, width: 1.0),
                  boxShadow: AppColors.clayShadow,
                ),
                child: Column(
                  children: [
                    Container(
                      width: 46.0,
                      height: 46.0,
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(15.0),
                      ),
                      child: Center(
                        child: Text(icon, style: const TextStyle(fontSize: 23.0))
                            .animate(onPlay: (c) => c.repeat(reverse: true))
                            .scale(
                              begin: const Offset(0.92, 0.92),
                              end: const Offset(1.08, 1.08),
                              duration: (1300 + index * 150).ms,
                              curve: Curves.easeInOut,
                            ),
                      ),
                    ),
                    const SizedBox(height: 6.0),
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 12.0,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            )
                .animate()
                .fadeIn(delay: (index * 55).ms, duration: 300.ms)
                .slideY(begin: 0.12, curve: Curves.easeOutBack),
          );
        }).toList(),
      );
    }

    return Column(
      children: [
        buildRow(topRow, 0),
        const SizedBox(height: 10.0),
        buildRow(bottomRow, 4),
      ],
    );
  }

  // ── Today's Fun Quest Card (No static progress bars) ──────────
  Widget _buildDailyGoalCard() {
    return Obx(() {
      final completed = widget.controller.dailyChallengeCompleted.value;
      final claimed = ProgressService.to.dailyChallengeClaimed;
      final challengeText = (widget.controller.currentChallengeInfo?['text'] as String?) ??
          "Explore letters, numbers or games today!";

      return BouncyTapWidget(
        onTap: _onStarTapped,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 16.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24.0),
            border: Border.all(color: AppColors.cardBorder, width: 1.0),
            boxShadow: AppColors.clayShadow,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Flexible(
                          child: Text(
                            "Today's Fun Activity",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'FredokaOne',
                              fontSize: 16.0,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8.0),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
                          decoration: BoxDecoration(
                            color: completed ? AppColors.pastelMint : AppColors.pastelYellow,
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          child: Text(
                            completed ? (claimed ? "Done 🎉" : "Ready! 🎁") : "Daily Pick ✨",
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 11.0,
                              fontWeight: FontWeight.w800,
                              color: completed ? const Color(0xFF059669) : const Color(0xFFD97706),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5.0),
                    Text(
                      completed
                          ? "Yay! Tap the badge to celebrate! 🎉"
                          : challengeText,
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 13.0,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14.0),
            // Interactive 3D Smiling Star (Celebrates on tap!)
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                if (_showStarSparkles)
                  Positioned(
                    top: -16.0,
                    right: -10.0,
                    child: const Text("✨", style: TextStyle(fontSize: 18.0))
                        .animate()
                        .scale(begin: const Offset(0, 0), end: const Offset(1.4, 1.4), duration: 400.ms)
                        .fadeOut(delay: 500.ms, duration: 400.ms),
                  ),
                if (_showStarSparkles)
                  Positioned(
                    bottom: -14.0,
                    left: -12.0,
                    child: const Text("🌟", style: TextStyle(fontSize: 16.0))
                        .animate()
                        .scale(begin: const Offset(0, 0), end: const Offset(1.3, 1.3), duration: 400.ms)
                        .fadeOut(delay: 600.ms, duration: 400.ms),
                  ),
                Container(
                  width: 54.0,
                  height: 54.0,
                  decoration: const BoxDecoration(
                    color: AppColors.pastelYellow,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x22FFD13B),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text("🎯", style: TextStyle(fontSize: 32.0)),
                  ),
                )
                    .animate(key: ValueKey(_starTapCount))
                    .rotate(
                      begin: 0,
                      end: _starTapCount > 0 ? 1.0 : 0.0,
                      duration: 600.ms,
                      curve: Curves.easeOutBack,
                    )
                    .scale(
                      begin: const Offset(1, 1),
                      end: const Offset(1.25, 1.25),
                      duration: 250.ms,
                    )
                    .then()
                    .scale(
                      begin: const Offset(1.25, 1.25),
                      end: const Offset(1, 1),
                      duration: 250.ms,
                    ),
              ],
            ),
          ],
        ),
      ),
    );
    });
  }

  // ── De-Congested In-Feed Mobile Ad Card ─────────────────────────
  Widget _buildAdBannerSection() {
    return const AdBannerWidget(
      margin: EdgeInsets.zero,
      showHeader: true,
    );
  }

  // ── Continue Learning Section ───────────────────────────────────
  Widget _buildContinueLearning() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Continue Learning",
              style: AppTextStyles.headingSmall.copyWith(
                fontSize: 17.0,
                color: Colors.white,
              ),
            ),
            BouncyTapWidget(
              onTap: () {
                widget.controller.changeTab(1); // Jump to Learn
              },
              child: const Text(
                "See all",
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 13.0,
                  fontWeight: FontWeight.w800,
                  color: AppColors.gold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10.0),
        // Continue Learning Card
        BouncyTapWidget(
          onTap: () {
            Get.toNamed(AppRoutes.comicBooks);
          },
          child: Container(
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22.0),
              border: Border.all(color: AppColors.cardBorder, width: 1.0),
              boxShadow: AppColors.clayShadow,
            ),
            child: Row(
              children: [
                // Thumbnail with gentle bobbing
                Container(
                  width: 56.0,
                  height: 56.0,
                  decoration: BoxDecoration(
                    color: AppColors.pastelYellow,
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  child: Center(
                    child: const Text("🦁", style: TextStyle(fontSize: 32.0))
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .scale(begin: const Offset(0.92, 0.92), end: const Offset(1.08, 1.08), duration: 1400.ms),
                  ),
                ),
                const SizedBox(width: 14.0),
                // Title & subtitle
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "The Jungle Adventure",
                        style: TextStyle(
                          fontFamily: 'FredokaOne',
                          fontSize: 15.0,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 3.0),
                      Text(
                        "Interactive Moral Storybook ✨",
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 12.0,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12.0),
                // Animated Pulsing Halo Play Button
                Stack(
                  alignment: Alignment.center,
                  children: [
                    // Radiating pulsing halo
                    Container(
                      width: 48.0,
                      height: 48.0,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withOpacity(0.25),
                      ),
                    )
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .scale(begin: const Offset(0.85, 0.85), end: const Offset(1.24, 1.24), duration: 1100.ms),
                    Container(
                      width: 40.0,
                      height: 40.0,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x337C5CFC),
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 24.0,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Recommended For You Section (Age-Tailored + Scroll Target) ─
  Widget _buildRecommendedSection() {
    return Obx(() {
      final age = widget.controller.selectedAgeGroup.value;
      final isToddler = age == 'toddler';
      final isPreschool = age == 'preschool';
      final isExplorer = age == 'explorer';

      final card1 = isToddler
          ? _buildRecommendedCard(
              title: "Animal Kingdom",
              category: "2–3 Yrs Sounds",
              emoji: "🦁",
              bgColor: AppColors.pastelYellow,
              route: AppRoutes.animals,
              isDino: true,
            )
          : (isPreschool
              ? _buildRecommendedCard(
                  title: "हिंदी वर्णमाला",
                  category: "3–5 Yrs Hindi",
                  emoji: "🪷",
                  bgColor: AppColors.pastelPeach,
                  route: AppRoutes.hindiVarnamala,
                  isRocket: true,
                )
              : _buildRecommendedCard(
                  title: "Space Explorer",
                  category: isExplorer ? "5–8 Yrs Science" : "Science",
                  emoji: "🚀",
                  bgColor: AppColors.pastelSky,
                  route: AppRoutes.spaceExplorer,
                  isRocket: true,
                ));

      final card2 = isToddler
          ? _buildRecommendedCard(
              title: "Fruits & Veggies",
              category: "2–3 Yrs Healthy",
              emoji: "🍓",
              bgColor: AppColors.pastelRose,
              route: AppRoutes.fruits,
            )
          : (isPreschool
              ? _buildRecommendedCard(
                  title: "Good Habits",
                  category: "3–5 Yrs Manners",
                  emoji: "🧼",
                  bgColor: AppColors.pastelMint,
                  route: AppRoutes.goodHabits,
                )
              : (isExplorer
                  ? _buildRecommendedCard(
                      title: "Add & Subtract",
                      category: "5–8 Yrs Math",
                      emoji: "➕",
                      bgColor: AppColors.pastelMint,
                      route: AppRoutes.earlyMath,
                    )
                  : _buildRecommendedCard(
                      title: "Dino World",
                      category: "Animals",
                      emoji: "🦖",
                      bgColor: AppColors.pastelPeach,
                      route: AppRoutes.animals,
                      isDino: true,
                    )));

      return Container(
        key: _recommendedKey,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    age == 'all' ? "Recommended for You" : "Picked for Your Age ✨",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.headingSmall.copyWith(
                      fontSize: 17.0,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8.0),
                BouncyTapWidget(
                  onTap: () {
                    widget.controller.changeTab(1); // Jump to Learn
                  },
                  child: const Text(
                    "See all",
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 13.0,
                      fontWeight: FontWeight.w800,
                      color: AppColors.gold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10.0),
            Row(
              children: [
                Expanded(child: card1),
                const SizedBox(width: 12.0),
                Expanded(child: card2),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildRecommendedCard({
    required String title,
    required String category,
    required String emoji,
    required Color bgColor,
    required String route,
    bool isRocket = false,
    bool isDino = false,
  }) {
    Widget emojiWidget = Text(emoji, style: const TextStyle(fontSize: 42.0));
    if (isRocket) {
      emojiWidget = emojiWidget
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .moveY(begin: 0, end: -5, duration: 1200.ms, curve: Curves.easeInOut)
          .rotate(begin: -0.04, end: 0.04, duration: 1600.ms);
    } else if (isDino) {
      emojiWidget = emojiWidget
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .rotate(begin: -0.06, end: 0.06, duration: 1300.ms, curve: Curves.easeInOut)
          .scale(begin: const Offset(0.95, 0.95), end: const Offset(1.05, 1.05), duration: 1100.ms);
    }

    return BouncyTapWidget(
      onTap: () {
        Get.toNamed(route);
      },
      child: Container(
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22.0),
          border: Border.all(color: AppColors.cardBorder, width: 1.0),
          boxShadow: AppColors.clayShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 80.0,
              width: double.infinity,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: Center(
                child: emojiWidget,
              ),
            ),
            const SizedBox(height: 10.0),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'FredokaOne',
                fontSize: 14.0,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2.0),
            Text(
              category,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 12.0,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────────────
// ── Animated Hero Feature Banner (With Auto-Slide & 3D Bobbing) ────
// ───────────────────────────────────────────────────────────────────
class AnimatedHeroBanner extends StatefulWidget {
  const AnimatedHeroBanner({super.key});

  @override
  State<AnimatedHeroBanner> createState() => _AnimatedHeroBannerState();
}

class _AnimatedHeroBannerState extends State<AnimatedHeroBanner> {
  late final PageController _pageController;
  Timer? _autoTimer;
  int _currentIndex = 0;

  final List<Map<String, dynamic>> _slides = const [
    {
      'badge': '✨ NEW FEATURE',
      'title': 'Interactive Comic Books!',
      'subtitle': 'Flip 3D pages & listen to fun stories 🎧📖',
      'button': 'Read Stories',
      'primaryEmoji': '📖',
      'secondaryEmoji': '🦖',
      'gradient': [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
      'accent': Color(0xFF7C3AED),
      'route': AppRoutes.comicBooks,
    },
    {
      'badge': '✍️ TRACING FUN',
      'title': 'Trace Letters & Numbers!',
      'subtitle': 'Draw step-by-step with glowing finger trails ✍️✨',
      'button': 'Start Tracing',
      'primaryEmoji': '🅰️',
      'secondaryEmoji': '✏️',
      'gradient': [Color(0xFF7C3AED), Color(0xFF4338CA)],
      'accent': Color(0xFF6366F1),
      'route': AppRoutes.alphabet,
    },
    {
      'badge': '🚀 SPACE QUEST',
      'title': 'Space Explorer Quest!',
      'subtitle': 'Blast off into planets, stars & rockets 🪐✨',
      'button': 'Launch Quest',
      'primaryEmoji': '🪐',
      'secondaryEmoji': '🚀',
      'gradient': [Color(0xFF6366F1), Color(0xFF4F46E5)],
      'accent': Color(0xFF4338CA),
      'route': AppRoutes.spaceExplorer,
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _startTimer();
  }

  void _startTimer() {
    _autoTimer?.cancel();
    _autoTimer = Timer.periodic(const Duration(milliseconds: 4500), (timer) {
      if (!mounted) return;
      final nextIndex = (_currentIndex + 1) % _slides.length;
      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 148.0,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _slides.length,
            onPageChanged: (index) {
              setState(() => _currentIndex = index);
            },
            itemBuilder: (context, index) {
              final slide = _slides[index];
              final gradient = slide['gradient'] as List<Color>;
              final accent = slide['accent'] as Color;

              return GestureDetector(
                onTap: () {
                  HapticUtil.medium();
                  AudioService.to.playTap();
                  Get.toNamed(slide['route'] as String);
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2.0),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: gradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24.0),
                    boxShadow: [
                      BoxShadow(
                        color: gradient.first.withOpacity(0.4),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Sparkling Background Accents
                      Positioned(
                        top: 2.0,
                        right: 80.0,
                        child: Text(
                          "✨",
                          style: TextStyle(
                            fontSize: 14.0,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        )
                            .animate(onPlay: (c) => c.repeat(reverse: true))
                            .scale(begin: const Offset(0.7, 0.7), end: const Offset(1.3, 1.3), duration: 1200.ms),
                      ),
                      Positioned(
                        bottom: 8.0,
                        left: 110.0,
                        child: Text(
                          "⭐",
                          style: TextStyle(
                            fontSize: 12.0,
                            color: AppColors.gold.withOpacity(0.8),
                          ),
                        )
                            .animate(onPlay: (c) => c.repeat(reverse: true))
                            .scale(begin: const Offset(0.8, 0.8), end: const Offset(1.2, 1.2), duration: 1600.ms),
                      ),

                      // Main Banner Content
                      Row(
                        children: [
                          // Left Details Column
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Badge
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.22),
                                    borderRadius: BorderRadius.circular(10.0),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.4),
                                      width: 1.0,
                                    ),
                                  ),
                                  child: Text(
                                    slide['badge'] as String,
                                    style: const TextStyle(
                                      fontFamily: 'Nunito',
                                      fontSize: 10.0,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),

                                // Title
                                Text(
                                  slide['title'] as String,
                                  style: const TextStyle(
                                    fontFamily: 'FredokaOne',
                                    fontSize: 16.0,
                                    color: Colors.white,
                                    height: 1.15,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),

                                // Subtitle
                                Text(
                                  slide['subtitle'] as String,
                                  style: TextStyle(
                                    fontFamily: 'Nunito',
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withOpacity(0.9),
                                    height: 1.2,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),

                                // Action Pill Button
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 5.0),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20.0),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x1F000000),
                                        blurRadius: 6,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        slide['button'] as String,
                                        style: TextStyle(
                                          fontFamily: 'Nunito',
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w900,
                                          color: accent,
                                        ),
                                      ),
                                      const SizedBox(width: 4.0),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 13.0,
                                        color: accent,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10.0),

                          // Right Floating 3D Animated Mascots
                          SizedBox(
                            width: 80.0,
                            height: 90.0,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Background Soft Glow
                                Container(
                                  width: 72.0,
                                  height: 72.0,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withOpacity(0.18),
                                  ),
                                ),
                                // Primary Mascot
                                Positioned(
                                  bottom: 4.0,
                                  child: Text(
                                    slide['primaryEmoji'] as String,
                                    style: const TextStyle(fontSize: 44.0),
                                  )
                                      .animate(onPlay: (c) => c.repeat(reverse: true))
                                      .moveY(begin: 0, end: -5, duration: 1500.ms, curve: Curves.easeInOut),
                                ),
                                // Secondary Floating Accent Mascot
                                Positioned(
                                  top: 0.0,
                                  right: 4.0,
                                  child: Text(
                                    slide['secondaryEmoji'] as String,
                                    style: const TextStyle(fontSize: 22.0),
                                  )
                                      .animate(onPlay: (c) => c.repeat(reverse: true))
                                      .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.15, 1.15), duration: 1300.ms)
                                      .moveY(begin: 0, end: -3, duration: 1200.ms),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8.0),

        // Animated Dot Indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_slides.length, (index) {
            final isActive = _currentIndex == index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3.0),
              height: 5.0,
              width: isActive ? 20.0 : 6.0,
              decoration: BoxDecoration(
                color: isActive ? Colors.white : Colors.white.withOpacity(0.35),
                borderRadius: BorderRadius.circular(4.0),
              ),
            );
          }),
        ),
      ],
    );
  }
}
