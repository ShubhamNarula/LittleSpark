import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../data/datasources/stories_data.dart';
import '../../../data/models/story_model.dart';
import '../../shared/widgets/gradient_app_bar.dart';
import 'story_reader_screen.dart';

class StoryHavenScreen extends StatelessWidget {
  const StoryHavenScreen({Key? key}) : super(key: key);

  void _openStory(StoryModel story) {
    HapticUtil.light();
    Get.to(() => StoryReaderScreen(story: story));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Column(
        children: [
          GradientAppBar(
            title: "Story Haven 📚",
            gradient: const [Color(0xFF059669), Color(0xFF10B981)],
            showLeading: true,
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20.0),
              physics: const BouncingScrollPhysics(),
              itemCount: StoriesData.stories.length,
              itemBuilder: (ctx, index) {
                final story = StoriesData.stories[index];
                final color = Color(story.colorHex);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 18.0),
                  child: GestureDetector(
                    onTap: () => _openStory(story),
                    child: Container(
                      padding: const EdgeInsets.all(20.0),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [color.withOpacity(0.35), color.withOpacity(0.15)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(26.0),
                        border: Border.all(color: color.withOpacity(0.4), width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: color.withOpacity(0.2),
                            blurRadius: 12.0,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 72.0,
                            height: 72.0,
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.3),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(story.coverEmoji, style: const TextStyle(fontSize: 36.0)),
                            ),
                          ),
                          const SizedBox(width: 16.0),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  story.title,
                                  style: AppTextStyles.bodyLargeBold.copyWith(
                                    fontSize: 18.0,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 6.0),
                                Text(
                                  story.themeDescription,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: Colors.white70,
                                  ),
                                ),
                                const SizedBox(height: 8.0),
                                Row(
                                  children: [
                                    const Icon(Icons.auto_stories, color: AppColors.gold, size: 14.0),
                                    const SizedBox(width: 4.0),
                                    Text(
                                      "${story.scenes.length} Interactive Scenes",
                                      style: AppTextStyles.bodySmallBold.copyWith(color: AppColors.gold, fontSize: 11.0),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 18.0),
                        ],
                      ),
                    ),
                  ),
                ).animate(delay: (index * 60).ms).slideY(begin: 0.2, duration: 250.ms);
              },
            ),
          ),
        ],
      ),
    );
  }
}
