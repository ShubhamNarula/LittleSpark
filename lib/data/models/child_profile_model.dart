class ChildProfile {
  final String id;
  final String name;
  final int age;
  final String avatar;
  final String companion;
  final String themeId;
  final DateTime createdAt;

  const ChildProfile({
    required this.id,
    required this.name,
    required this.age,
    this.avatar = '🧑‍🚀',
    this.companion = '🦁',
    this.themeId = 'default',
    required this.createdAt,
  });

  ChildProfile copyWith({
    String? id,
    String? name,
    int? age,
    String? avatar,
    String? companion,
    String? themeId,
    DateTime? createdAt,
  }) {
    return ChildProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      avatar: avatar ?? this.avatar,
      companion: companion ?? this.companion,
      themeId: themeId ?? this.themeId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'avatar': avatar,
      'companion': companion,
      'themeId': themeId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ChildProfile.fromJson(Map<dynamic, dynamic> json) {
    return ChildProfile(
      id: json['id'] as String? ?? 'default',
      name: json['name'] as String? ?? 'Explorer',
      age: (json['age'] as num?)?.toInt() ?? 4,
      avatar: json['avatar'] as String? ?? '🧑‍🚀',
      companion: json['companion'] as String? ?? '🦁',
      themeId: json['themeId'] as String? ?? 'default',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
