class ArtworkModel {
  final String id;
  final String profileId;
  final String title;
  final String strokesJson;
  final DateTime createdAt;

  const ArtworkModel({
    required this.id,
    required this.profileId,
    required this.title,
    required this.strokesJson,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'profileId': profileId,
      'title': title,
      'strokesJson': strokesJson,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ArtworkModel.fromJson(Map<dynamic, dynamic> json) {
    return ArtworkModel(
      id: json['id'] as String? ?? 'art_${DateTime.now().millisecondsSinceEpoch}',
      profileId: json['profileId'] as String? ?? 'default',
      title: json['title'] as String? ?? 'My Masterpiece',
      strokesJson: json['strokesJson'] as String? ?? '[]',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
