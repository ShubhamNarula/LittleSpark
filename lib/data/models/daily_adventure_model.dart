class DailyActivityItem {
  final String id;
  final String title;
  final String category;
  final String route;
  final String durationText;
  final String icon;
  final bool isCompleted;

  const DailyActivityItem({
    required this.id,
    required this.title,
    required this.category,
    required this.route,
    required this.durationText,
    required this.icon,
    this.isCompleted = false,
  });

  DailyActivityItem copyWith({bool? isCompleted}) {
    return DailyActivityItem(
      id: id,
      title: title,
      category: category,
      route: route,
      durationText: durationText,
      icon: icon,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'route': route,
    'durationText': durationText,
    'icon': icon,
    'isCompleted': isCompleted,
  };

  factory DailyActivityItem.fromJson(Map<dynamic, dynamic> json) => DailyActivityItem(
    id: json['id'] as String,
    title: json['title'] as String,
    category: json['category'] as String,
    route: json['route'] as String,
    durationText: json['durationText'] as String,
    icon: json['icon'] as String,
    isCompleted: json['isCompleted'] as bool? ?? false,
  );
}

class DailyLearningPlan {
  final String dateStr;
  final List<DailyActivityItem> activities;
  final bool rewardClaimed;

  const DailyLearningPlan({
    required this.dateStr,
    required this.activities,
    this.rewardClaimed = false,
  });

  bool get isAllCompleted => activities.every((a) => a.isCompleted);
  int get completedCount => activities.where((a) => a.isCompleted).length;
}
