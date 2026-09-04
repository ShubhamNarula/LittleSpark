import 'package:get/get.dart';
import '../../core/utils/haptic_util.dart';
import '../../data/models/video_story_model.dart';
import '../../services/video_stories_service.dart';

class VideoStoriesController extends GetxController {
  final VideoStoriesService _service = VideoStoriesService.to;

  final RxString selectedCategory = 'all'.obs;

  List<String> get categories => [
        'all',
        'hindi_rhymes',
        'moral_stories',
        'english_rhymes',
      ];

  String getCategoryLabel(String cat) {
    switch (cat) {
      case 'hindi_rhymes':
        return '🇮🇳 बालगीत व कविताएँ';
      case 'moral_stories':
        return '📖 कहानियाँ (Moral Stories)';
      case 'english_rhymes':
        return '🔤 English Rhymes';
      default:
        return '🌟 All Stories & Rhymes';
    }
  }

  void selectCategory(String cat) {
    HapticUtil.light();
    selectedCategory.value = cat;
  }

  List<VideoStoryModel> get filteredStories {
    if (selectedCategory.value == 'all') {
      return _service.stories;
    }
    return _service.stories
        .where((s) => s.category == selectedCategory.value)
        .toList();
  }

  VideoStoryModel? get dailyFeaturedStory => _service.dailyFeaturedStory;
  bool get isLoading => _service.isLoadingDynamic.value;

  Future<void> refreshDynamicFeed() async {
    HapticUtil.medium();
    await _service.fetchDynamicKidsVideos();
  }

  bool isStoryWatched(String id) => _service.isStoryWatched(id);
}
