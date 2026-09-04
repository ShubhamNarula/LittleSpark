import 'dart:math';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../data/datasources/stickers_data.dart';
import '../data/models/sticker_model.dart';
import '../presentation/rewards/sticker_book/widgets/sticker_unlock_dialog.dart';

class StickerService extends GetxService {
  static StickerService get to => Get.find();

  late Box _box;
  final RxSet<String> unlockedStickerIds = <String>{}.obs;

  Future<StickerService> init() async {
    _box = Hive.isBoxOpen('stickers') ? Hive.box('stickers') : await Hive.openBox('stickers');

    final List saved = _box.get('unlockedStickerIds', defaultValue: <String>[]);
    unlockedStickerIds.addAll(saved.cast<String>());

    // Give 1 starter sticker if brand new
    if (unlockedStickerIds.isEmpty && StickersData.stickers.isNotEmpty) {
      unlockSticker(StickersData.stickers.first.id, showOverlay: false);
    }

    return this;
  }

  bool isUnlocked(String stickerId) {
    return unlockedStickerIds.contains(stickerId);
  }

  int get unlockedCount => unlockedStickerIds.length;
  int get totalCount => StickersData.stickers.length;
  double get completionPercentage => totalCount > 0 ? (unlockedCount / totalCount) : 0.0;

  StickerModel? getStickerById(String id) {
    try {
      return StickersData.stickers.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Unlock a specific sticker
  bool unlockSticker(String stickerId, {bool showOverlay = true}) {
    if (unlockedStickerIds.contains(stickerId)) return false;

    final sticker = getStickerById(stickerId);
    if (sticker == null) return false;

    unlockedStickerIds.add(stickerId);
    _box.put('unlockedStickerIds', unlockedStickerIds.toList());
    _box.put('unlocked_time_$stickerId', DateTime.now().toIso8601String());

    if (showOverlay) {
      Get.dialog(
        StickerUnlockDialog(sticker: sticker),
        barrierDismissible: true,
      );
    }
    return true;
  }

  /// Unlock a random locked sticker (e.g. on Daily Challenge completion or module mastery)
  StickerModel? unlockRandomSticker({String? category, bool showOverlay = true}) {
    List<StickerModel> pool = StickersData.stickers
        .where((s) => !unlockedStickerIds.contains(s.id))
        .toList();

    if (category != null) {
      final categoryPool = pool.where((s) => s.category == category).toList();
      if (categoryPool.isNotEmpty) {
        pool = categoryPool;
      }
    }

    if (pool.isEmpty) return null; // All collected!

    final random = Random();
    final chosen = pool[random.nextInt(pool.length)];
    unlockSticker(chosen.id, showOverlay: showOverlay);
    return chosen;
  }

  void resetStickers() {
    unlockedStickerIds.clear();
    _box.clear();
    if (StickersData.stickers.isNotEmpty) {
      unlockSticker(StickersData.stickers.first.id, showOverlay: false);
    }
  }
}
