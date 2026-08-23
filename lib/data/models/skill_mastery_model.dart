enum MasteryTier {
  beginner,
  explorer,
  learner,
  star,
  superStar,
  master,
}

class SkillMastery {
  final String id;
  final String title;
  final String category; // 'alphabet', 'numbers', 'vocabulary', 'math', 'logic'
  final int attempts;
  final int correctCount;
  final int incorrectCount;
  final int retries;
  final int timeSpentSeconds;
  final DateTime lastPracticed;

  const SkillMastery({
    required this.id,
    required this.title,
    required this.category,
    this.attempts = 0,
    this.correctCount = 0,
    this.incorrectCount = 0,
    this.retries = 0,
    this.timeSpentSeconds = 0,
    required this.lastPracticed,
  });

  double get masteryPercent {
    if (attempts == 0) return 0.0;
    // Weighted accuracy with completion bonus
    final accuracy = (correctCount / attempts) * 80.0;
    final practiceBonus = (attempts >= 3 ? 20.0 : attempts * 6.6).clamp(0.0, 20.0);
    return (accuracy + practiceBonus).clamp(0.0, 100.0);
  }

  MasteryTier get tier {
    final p = masteryPercent;
    if (p >= 100.0) return MasteryTier.master;
    if (p >= 80.0) return MasteryTier.superStar;
    if (p >= 60.0) return MasteryTier.star;
    if (p >= 40.0) return MasteryTier.learner;
    if (p >= 20.0) return MasteryTier.explorer;
    return MasteryTier.beginner;
  }

  String get tierLabel {
    switch (tier) {
      case MasteryTier.master:
        return 'Master 👑';
      case MasteryTier.superStar:
        return 'Super Star 🏆';
      case MasteryTier.star:
        return 'Star ⭐';
      case MasteryTier.learner:
        return 'Learner 📚';
      case MasteryTier.explorer:
        return 'Explorer 🧭';
      case MasteryTier.beginner:
        return 'Beginner 🌱';
    }
  }

  bool get needsPractice => attempts > 0 && masteryPercent < 70.0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'attempts': attempts,
      'correctCount': correctCount,
      'incorrectCount': incorrectCount,
      'retries': retries,
      'timeSpentSeconds': timeSpentSeconds,
      'lastPracticed': lastPracticed.toIso8601String(),
    };
  }

  factory SkillMastery.fromMap(Map<dynamic, dynamic> map) {
    return SkillMastery(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      category: map['category']?.toString() ?? '',
      attempts: (map['attempts'] as num?)?.toInt() ?? 0,
      correctCount: (map['correctCount'] as num?)?.toInt() ?? 0,
      incorrectCount: (map['incorrectCount'] as num?)?.toInt() ?? 0,
      retries: (map['retries'] as num?)?.toInt() ?? 0,
      timeSpentSeconds: (map['timeSpentSeconds'] as num?)?.toInt() ?? 0,
      lastPracticed: map['lastPracticed'] != null
          ? DateTime.tryParse(map['lastPracticed'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  SkillMastery copyWith({
    int? attempts,
    int? correctCount,
    int? incorrectCount,
    int? retries,
    int? timeSpentSeconds,
    DateTime? lastPracticed,
  }) {
    return SkillMastery(
      id: id,
      title: title,
      category: category,
      attempts: attempts ?? this.attempts,
      correctCount: correctCount ?? this.correctCount,
      incorrectCount: incorrectCount ?? this.incorrectCount,
      retries: retries ?? this.retries,
      timeSpentSeconds: timeSpentSeconds ?? this.timeSpentSeconds,
      lastPracticed: lastPracticed ?? this.lastPracticed,
    );
  }
}
