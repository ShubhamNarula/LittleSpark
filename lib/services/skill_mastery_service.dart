import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../data/models/skill_mastery_model.dart';

class SkillMasteryService extends GetxService {
  static SkillMasteryService get to => Get.find();

  late Box _masteryBox;
  final RxMap<String, SkillMastery> _skillsMap = <String, SkillMastery>{}.obs;

  RxMap<String, SkillMastery> get skillsMap => _skillsMap;

  Future<SkillMasteryService> init() async {
    _masteryBox = await Hive.openBox('mastery');
    
    // Load skills
    for (final key in _masteryBox.keys) {
      try {
        final raw = _masteryBox.get(key);
        if (raw is Map) {
          final model = SkillMastery.fromMap(raw);
          _skillsMap[model.id] = model;
        }
      } catch (_) {}
    }
    return this;
  }

  /// Record an interaction result for a specific skill item
  void recordAttempt({
    required String skillId,
    required String category,
    required String title,
    required bool isCorrect,
    int timeSpentSeconds = 5,
  }) {
    final existing = _skillsMap[skillId] ??
        SkillMastery(
          id: skillId,
          title: title,
          category: category,
          lastPracticed: DateTime.now(),
        );

    final updated = existing.copyWith(
      attempts: existing.attempts + 1,
      correctCount: existing.correctCount + (isCorrect ? 1 : 0),
      incorrectCount: existing.incorrectCount + (isCorrect ? 0 : 1),
      timeSpentSeconds: existing.timeSpentSeconds + timeSpentSeconds,
      lastPracticed: DateTime.now(),
    );

    _skillsMap[skillId] = updated;
    _masteryBox.put(skillId, updated.toMap());
  }

  SkillMastery? getMastery(String skillId) {
    return _skillsMap[skillId];
  }

  /// Get list of skills that child struggled with for adaptive practice
  List<SkillMastery> getNeedsPracticeList({int limit = 3}) {
    final list = _skillsMap.values.where((s) => s.needsPractice).toList();
    list.sort((a, b) => a.masteryPercent.compareTo(b.masteryPercent));
    return list.take(limit).toList();
  }

  /// Get strongest skills for parent analytics
  List<SkillMastery> getStrongSkillsList({int limit = 5}) {
    final list = _skillsMap.values.where((s) => s.masteryPercent >= 75.0).toList();
    list.sort((a, b) => b.masteryPercent.compareTo(a.masteryPercent));
    return list.take(limit).toList();
  }

  /// Get total time spent across all skills in minutes
  int get totalPracticeTimeMinutes {
    int totalSec = 0;
    for (final s in _skillsMap.values) {
      totalSec += s.timeSpentSeconds;
    }
    return (totalSec / 60).ceil();
  }

  /// Get average mastery across all explored skills
  double get overallMasteryPercent {
    if (_skillsMap.isEmpty) return 0.0;
    double sum = 0.0;
    for (final s in _skillsMap.values) {
      sum += s.masteryPercent;
    }
    return sum / _skillsMap.length;
  }
}
