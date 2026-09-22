import 'package:get/get.dart';
import 'package:hive/hive.dart';

enum DifficultyTier {
  easy,
  medium,
  hard,
}

class AdaptiveDifficultyService extends GetxService {
  static AdaptiveDifficultyService get to => Get.find();

  late Box _box;

  Future<AdaptiveDifficultyService> init() async {
    _box = Hive.box('settings');
    return this;
  }

  DifficultyTier getDifficulty(String domain) {
    final key = 'adaptive_diff_$domain';
    final val = _box.get(key, defaultValue: 'easy') as String;
    switch (val) {
      case 'hard':
        return DifficultyTier.hard;
      case 'medium':
        return DifficultyTier.medium;
      default:
        return DifficultyTier.easy;
    }
  }

  void recordAttempt({
    required String domain,
    required bool isCorrect,
    int hintsUsed = 0,
  }) {
    final historyKey = 'perf_history_$domain';
    final List list = _box.get(historyKey, defaultValue: <dynamic>[]) as List;
    final List<bool> history = list.cast<bool>().toList();

    history.add(isCorrect);
    // Keep last 10 attempts
    if (history.length > 10) {
      history.removeAt(0);
    }
    _box.put(historyKey, history);

    // Calculate recent accuracy
    final correctCount = history.where((c) => c).length;
    final accuracy = correctCount / history.length;

    DifficultyTier newTier = DifficultyTier.easy;
    if (accuracy >= 0.85 && history.length >= 5) {
      newTier = DifficultyTier.hard;
    } else if (accuracy >= 0.60 && history.length >= 3) {
      newTier = DifficultyTier.medium;
    }

    _box.put('adaptive_diff_$domain', newTier.name);
  }

  String getEncouragement() {
    const messages = [
      "You're a super star! ⭐",
      "Fantastic job! Keep going! 🚀",
      "Wow, you're learning so fast! 🎈",
      "Great try! You can do it! ✨",
      "High five, explorer! ✋",
      "Brilliant thinking! 💡",
    ];
    return messages[DateTime.now().second % messages.length];
  }
}
