import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../data/datasources/video_stories_data.dart';
import '../data/models/video_story_model.dart';
import 'progress_service.dart';

class VideoStoriesService extends GetxService {
  static VideoStoriesService get to => Get.find();

  late Box _box;
  final RxList<VideoStoryModel> stories = <VideoStoryModel>[].obs;
  final RxBool isLoadingDynamic = false.obs;
  final RxSet<String> watchedStoryIds = <String>{}.obs;

  Future<VideoStoriesService> init() async {
    _box = Hive.isBoxOpen('video_stories')
        ? Hive.box('video_stories')
        : await Hive.openBox('video_stories');

    final List savedWatched = _box.get('watchedStoryIds', defaultValue: <String>[]);
    watchedStoryIds.addAll(savedWatched.cast<String>());

    // Load initial curated verified stories
    _loadLocalStories();

    // Rotate daily featured based on day of year
    _updateDailyFeatured();

    return this;
  }

  void _loadLocalStories() {
    stories.assignAll(VideoStoriesData.initialStories);
  }

  void _updateDailyFeatured() {
    if (stories.isEmpty) return;

    final dayIndex = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
    final featuredIndex = dayIndex % stories.length;

    final updated = <VideoStoryModel>[];
    for (int i = 0; i < stories.length; i++) {
      final s = stories[i];
      updated.add(
        VideoStoryModel(
          id: s.id,
          title: s.title,
          category: s.category,
          videoIds: s.videoIds,
          emoji: s.emoji,
          description: s.description,
          duration: s.duration,
          channel: s.channel,
          isDailyFeatured: (i == featuredIndex),
        ),
      );
    }
    stories.assignAll(updated);
  }

  VideoStoryModel? get dailyFeaturedStory {
    try {
      return stories.firstWhere((s) => s.isDailyFeatured);
    } catch (_) {
      return stories.isNotEmpty ? stories.first : null;
    }
  }

  /// Refreshes curated kids video poems and reshuffles featured stories
  Future<void> fetchDynamicKidsVideos() async {
    if (isLoadingDynamic.value) return;
    isLoadingDynamic.value = true;

    try {
      _loadLocalStories();
      _updateDailyFeatured();
    } catch (e) {
      debugPrint("Video refresh error: $e");
    } finally {
      isLoadingDynamic.value = false;
    }
  }

  void markStoryWatched(String storyId) {
    if (!watchedStoryIds.contains(storyId)) {
      watchedStoryIds.add(storyId);
      _box.put('watchedStoryIds', watchedStoryIds.toList());

      // Award XP + Coins + Advance daily challenge
      try {
        if (Get.isRegistered<ProgressService>()) {
          ProgressService.to.addCoins(25);
          ProgressService.to.addXP(40);
          ProgressService.to.advanceDailyChallengeManual('read_stories');
        }
      } catch (_) {}
    }
  }

  bool isStoryWatched(String storyId) {
    return watchedStoryIds.contains(storyId);
  }
}
