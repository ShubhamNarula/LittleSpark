import 'package:get/get.dart';
import '../../../data/datasources/stickers_data.dart';
import '../../../data/models/sticker_model.dart';
import '../../../services/sticker_service.dart';
import '../../../core/utils/haptic_util.dart';

class StickerBookController extends GetxController {
  final StickerService _stickerService = StickerService.to;

  final RxString selectedCategory = 'all'.obs;

  List<String> get categories => [
        'all',
        'animals',
        'fruits',
        'galaxy',
        'alphabet',
        'dino',
      ];

  String getCategoryLabel(String cat) {
    switch (cat) {
      case 'animals':
        return '🐾 Animals';
      case 'fruits':
        return '🍓 Nature';
      case 'galaxy':
        return '🚀 Space';
      case 'alphabet':
        return '🔤 Magic ABC';
      case 'dino':
        return '🦕 Dino World';
      default:
        return '⭐ All Stickers';
    }
  }

  void setCategory(String category) {
    HapticUtil.light();
    selectedCategory.value = category;
  }

  List<StickerModel> get filteredStickers {
    if (selectedCategory.value == 'all') {
      return StickersData.stickers;
    }
    return StickersData.stickers
        .where((s) => s.category == selectedCategory.value)
        .toList();
  }

  bool isStickerUnlocked(String id) {
    return _stickerService.isUnlocked(id);
  }

  int get unlockedCount => _stickerService.unlockedCount;
  int get totalCount => _stickerService.totalCount;
  double get progressPercentage => _stickerService.completionPercentage;
}
