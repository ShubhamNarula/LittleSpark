import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/progress_service.dart';
import '../controllers/adventure_controller.dart';
import '../data/adventure_content_data.dart';
import '../models/adventure_world_model.dart';
import '../models/adventure_stage_model.dart';

class AdventureHomeScreen extends StatelessWidget {
  const AdventureHomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<AdventureController>()) {
      Get.put<AdventureController>(AdventureController(), permanent: true);
    }
    final controller = Get.find<AdventureController>();
    final progress = ProgressService.to;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Stack(
        children: [
          // ── Animated background particles ───────────────────
          Positioned.fill(
            child: _BackgroundParticles(),
          ),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                _buildHeader(context, controller, progress),

                const SizedBox(height: 12),

                // Section title
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    '🌍 Choose Your World',
                    style: AppTextStyles.displaySmall.copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideX(begin: -0.2, end: 0),
                ),

                const SizedBox(height: 8),

                // World cards
                Expanded(
                  child: _buildWorldList(controller, progress),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AdventureController ctrl, ProgressService progress) {
    final canPop = Navigator.of(context).canPop();
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.bgMid,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          if (canPop)
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () {
                HapticUtil.light();
                Navigator.of(context).pop();
              },
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 20),
            ),
          if (canPop) const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.purplePrimary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Text('🏃', style: TextStyle(fontSize: 24)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Learning Adventure',
                  style: AppTextStyles.displaySmall.copyWith(
                    fontSize: 18,
                    color: AppColors.purplePrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Obx(() => Text(
                      'Stage ${progress.adventureUnlockedStage} • High Score: ${progress.adventureHighScore}',
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary, fontSize: 11),
                    )),
              ],
            ),
          ),
          // Stats column
          Obx(() => Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildStatChip('⭐', '${progress.adventureTotalStars}', AppColors.gold),
                  const SizedBox(height: 4),
                  _buildStatChip('🪙', '${progress.coins}', AppColors.warningOrange),
                ],
              )),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.1, end: 0);
  }

  Widget _buildStatChip(String icon, String val, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          Text(val, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold, fontFamily: 'Nunito')),
        ],
      ),
    );
  }

  Widget _buildWorldList(AdventureController ctrl, ProgressService progress) {
    final worlds = AdventureContentData.worlds;
    return Builder(builder: (ctx) {
      final bottomInset = MediaQuery.of(ctx).padding.bottom;
      return ListView.builder(
        padding: EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 16 + (bottomInset > 0 ? bottomInset : 0.0)),
        physics: const BouncingScrollPhysics(),
        itemCount: worlds.length,
      itemBuilder: (ctx, i) {
        final world = worlds[i];
        final worldStages = AdventureContentData.getWorldStages(world.id);
        final firstStageNum = worldStages.isNotEmpty ? worldStages.first.stageNumber : 1;
        final isUnlocked = progress.adventureUnlockedStage >= firstStageNum;

        return _WorldCard(
          world: world,
          controller: ctrl,
          progress: progress,
          stages: worldStages,
          isUnlocked: isUnlocked,
          delay: i * 80,
        ).animate(delay: (i * 80).ms).slideX(begin: 0.3, end: 0, duration: 400.ms).fadeIn(duration: 400.ms);
      },
    );
    });
  }
}

// ─────────────────────────────────────────────────────────────────
// World Card
// ─────────────────────────────────────────────────────────────────
class _WorldCard extends StatelessWidget {
  final AdventureWorld world;
  final AdventureController controller;
  final ProgressService progress;
  final List<AdventureStage> stages;
  final bool isUnlocked;
  final int delay;

  const _WorldCard({
    required this.world,
    required this.controller,
    required this.progress,
    required this.stages,
    required this.isUnlocked,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = world.gradientColors.isNotEmpty ? world.gradientColors.first : AppColors.purplePrimary;

    return GestureDetector(
      onTap: isUnlocked
          ? () {
              HapticUtil.medium();
              _launchWorld();
            }
          : () {
              HapticUtil.light();
              Get.rawSnackbar(
                title: '🔒 Locked',
                message: 'Complete earlier stages to unlock ${world.name}!',
                duration: const Duration(seconds: 2),
                backgroundColor: AppColors.bgMid,
                borderRadius: 12,
                margin: const EdgeInsets.all(12),
              );
            },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.bgMid,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isUnlocked ? AppColors.borderLight : const Color(0xFFE2E8F0),
            width: 1.2,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x06000000),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // World emoji with pulsing animation
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: isUnlocked ? primaryColor.withOpacity(0.12) : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isUnlocked ? primaryColor.withOpacity(0.25) : const Color(0xFFE2E8F0),
                    width: 1,
                  ),
                ),
                child: Center(
                  child: Text(world.emoji, style: TextStyle(fontSize: 32, color: isUnlocked ? null : Colors.grey)),
                ),
              )
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .scale(
                    begin: const Offset(0.95, 0.95),
                    end: const Offset(1.05, 1.05),
                    duration: const Duration(milliseconds: 1800),
                    curve: Curves.easeInOut,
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
                            world.name,
                            style: AppTextStyles.bodyLargeBold.copyWith(
                              color: isUnlocked ? AppColors.textPrimary : AppColors.textSecondary,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        if (!isUnlocked)
                          const Icon(Icons.lock_rounded, color: Color(0xFF94A3B8), size: 18),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      world.description,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Stage progress bar
                    _buildStageProgress(primaryColor),
                  ],
                ),
              ),

              if (isUnlocked) ...[
                const SizedBox(width: 10),
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.play_arrow_rounded, color: primaryColor, size: 24),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStageProgress(Color accentColor) {
    final completedStages = stages
        .where((s) => progress.adventureUnlockedStage > s.stageNumber)
        .length;
    final total = stages.length;
    final ratio = total > 0 ? completedStages / total : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            backgroundColor: const Color(0xFFF1F5F9),
            valueColor: AlwaysStoppedAnimation<Color>(accentColor),
            minHeight: 5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$completedStages / $total stages',
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary, fontSize: 11),
        ),
      ],
    );
  }

  void _launchWorld() {
    if (stages.isEmpty) return;

    // Find the next unlocked (or first) stage for this world
    AdventureStage nextStage = stages.first;
    for (final s in stages) {
      if (s.stageNumber >= progress.adventureUnlockedStage) {
        nextStage = s;
        break;
      }
    }
    controller.startStage(nextStage);
  }
}

// ─────────────────────────────────────────────────────────────────
// Background animated particles
// ─────────────────────────────────────────────────────────────────
class _BackgroundParticles extends StatelessWidget {
  const _BackgroundParticles();

  @override
  Widget build(BuildContext context) {
    const particles = ['⭐', '🌟', '✨', '💫', '🎯', '🎮'];
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    if (width <= 0 || height <= 0) return const SizedBox.shrink();

    return Stack(
      children: List.generate(12, (i) {
        final x = (i * 73.0) % width;
        final y = (i * 131.0) % height;
        return Positioned(
          left: x,
          top: y,
          child: Text(
            particles[i % particles.length],
            style: TextStyle(fontSize: 16 + (i % 3) * 6.0, color: Colors.white.withOpacity(0.07)),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .moveY(
                begin: 0,
                end: -20,
                duration: Duration(seconds: 3 + (i % 3)),
                curve: Curves.easeInOut,
              )
              .fadeIn(duration: const Duration(seconds: 1)),
        );
      }),
    );
  }
}
