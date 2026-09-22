import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/haptic_util.dart';
import '../shared/widgets/gradient_app_bar.dart';
import 'video_stories_controller.dart';
import 'video_story_player_screen.dart';
import '../../data/models/video_story_model.dart';

class VideoStoriesScreen extends StatelessWidget {
  const VideoStoriesScreen({Key? key}) : super(key: key);

  void _openPlayer(VideoStoryModel story) {
    HapticUtil.light();
    Get.to(
      () => VideoStoryPlayerScreen(story: story),
      transition: Transition.fadeIn,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(VideoStoriesController());

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Column(
        children: [
          // Gradient App Bar with Daily Refresh Action
          GradientAppBar(
            title: "Stories & Poems 🎬",
            gradient: const [Color(0xFFEF4444), Color(0xFFF59E0B)],
            showLeading: true,
            trailing: IconButton(
              onPressed: controller.refreshDynamicFeed,
              tooltip: "Get Fresh Daily Videos",
              icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 30.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 🌟 Daily Featured Hero Card
                  Obx(() {
                    final featured = controller.dailyFeaturedStory;
                    if (featured == null) return const SizedBox.shrink();

                    return Container(
                      margin: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 16.0),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(24.0),
                        border: Border.all(color: AppColors.gold.withOpacity(0.5), width: 2.0),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.gold.withOpacity(0.2),
                            blurRadius: 18.0,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Thumbnail Banner with Play Overlay
                          GestureDetector(
                            onTap: () => _openPlayer(featured),
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(22.0)),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  AspectRatio(
                                    aspectRatio: 16 / 9,
                                    child: Image.network(
                                      featured.thumbnailUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        color: const Color(0xFF334155),
                                        child: Center(
                                          child: Text(featured.emoji, style: const TextStyle(fontSize: 60.0)),
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Gradient shadow overlay
                                  Positioned.fill(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Tag
                                  Positioned(
                                    top: 12.0,
                                    left: 12.0,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                                      decoration: BoxDecoration(
                                        color: AppColors.coral,
                                        borderRadius: BorderRadius.circular(12.0),
                                      ),
                                      child: Row(
                                        children: const [
                                          Icon(Icons.whatshot_rounded, color: Colors.white, size: 14.0),
                                          SizedBox(width: 4.0),
                                          Text(
                                            "TODAY'S SPECIAL",
                                            style: TextStyle(
                                              fontFamily: 'FredokaOne',
                                              color: Colors.white,
                                              fontSize: 11.0,
                                              letterSpacing: 0.8,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  // Glowing Center Play Button
                                  Container(
                                    width: 60.0,
                                    height: 60.0,
                                    decoration: BoxDecoration(
                                      color: AppColors.gold,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.gold.withOpacity(0.6),
                                          blurRadius: 16.0,
                                          spreadRadius: 2.0,
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.play_arrow_rounded,
                                      color: Colors.white,
                                      size: 38.0,
                                    ),
                                  )
                                      .animate(onPlay: (c) => c.repeat(reverse: true))
                                      .scale(
                                        begin: const Offset(0.95, 0.95),
                                        end: const Offset(1.08, 1.08),
                                        duration: 900.ms,
                                      ),
                                ],
                              ),
                            ),
                          ),

                          // Text details
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  featured.title,
                                  style: AppTextStyles.bodyExtraLarge.copyWith(
                                    color: Colors.white,
                                    fontFamily: 'FredokaOne',
                                    fontSize: 18.0,
                                  ),
                                ),
                                const SizedBox(height: 4.0),
                                Text(
                                  featured.description,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: Colors.white70,
                                    fontSize: 12.0,
                                    height: 1.35,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  // Category Selector Chips
                  SizedBox(
                    height: 44.0,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      itemCount: controller.categories.length,
                      itemBuilder: (ctx, i) {
                        final cat = controller.categories[i];
                        final label = controller.getCategoryLabel(cat);

                        return Obx(() {
                          final isSelected = controller.selectedCategory.value == cat;
                          return GestureDetector(
                            onTap: () => controller.selectCategory(cat),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(right: 8.0),
                              padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
                              decoration: BoxDecoration(
                                gradient: isSelected
                                    ? const LinearGradient(colors: [Color(0xFFEF4444), Color(0xFFF59E0B)])
                                    : null,
                                color: isSelected ? null : AppColors.bgMid,
                                borderRadius: BorderRadius.circular(18.0),
                                border: Border.all(
                                  color: isSelected ? const Color(0xFFEF4444) : AppColors.borderLight,
                                ),
                                boxShadow: const [
                                  BoxShadow(color: Color(0x06000000), blurRadius: 4, offset: Offset(0, 2)),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  label,
                                  style: AppTextStyles.bodySmallBold.copyWith(
                                    color: isSelected ? Colors.white : AppColors.textSecondary,
                                    fontSize: 12.0,
                                  ),
                                ),
                              ),
                            ),
                          );
                        });
                      },
                    ),
                  ),

                  const SizedBox(height: 16.0),

                  // Videos Grid / List
                  Obx(() {
                    final list = controller.filteredStories;

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      itemCount: list.length,
                      itemBuilder: (ctx, i) {
                        final story = list[i];
                        final isWatched = controller.isStoryWatched(story.id);

                        return GestureDetector(
                          onTap: () => _openPlayer(story),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 14.0),
                            padding: const EdgeInsets.all(12.0),
                            decoration: BoxDecoration(
                              color: AppColors.bgMid,
                              borderRadius: BorderRadius.circular(20.0),
                              border: Border.all(color: AppColors.borderLight),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x08000000),
                                  blurRadius: 8.0,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                // Thumbnail with Play Icon
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(14.0),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Image.network(
                                        story.thumbnailUrl,
                                        width: 110.0,
                                        height: 72.0,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          width: 110.0,
                                          height: 72.0,
                                          color: AppColors.bgLight,
                                          child: Center(
                                            child: Text(story.emoji, style: const TextStyle(fontSize: 28.0)),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.all(6.0),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.55),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.play_arrow_rounded,
                                          color: Colors.white,
                                          size: 22.0,
                                        ),
                                      ),
                                      if (isWatched)
                                        Positioned(
                                          top: 4.0,
                                          right: 4.0,
                                          child: Container(
                                            padding: const EdgeInsets.all(2.0),
                                            decoration: const BoxDecoration(
                                              color: AppColors.mint,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(Icons.check, color: Colors.white, size: 10.0),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 14.0),

                                // Text details
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        story.title,
                                        style: AppTextStyles.bodyMediumBold.copyWith(
                                          color: AppColors.textPrimary,
                                          fontSize: 14.0,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4.0),
                                      Text(
                                        "${story.channel} • ⏱️ ${story.duration}",
                                        style: AppTextStyles.bodySmall.copyWith(
                                          color: AppColors.textSecondary,
                                          fontSize: 11.0,
                                        ),
                                      ),
                                      const SizedBox(height: 6.0),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
                                        decoration: BoxDecoration(
                                          color: AppColors.gold.withOpacity(0.12),
                                          borderRadius: BorderRadius.circular(8.0),
                                        ),
                                        child: Text(
                                          "▶️ Watch Animation",
                                          style: AppTextStyles.bodySmallBold.copyWith(
                                            color: AppColors.warningOrange,
                                            fontSize: 10.0,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                            .animate(delay: (i * 30).ms)
                            .fadeIn(duration: 200.ms)
                            .slideY(begin: 0.1, duration: 200.ms);
                      },
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
