class VideoStoryModel {
  final String id;
  final String title;
  final String category; // 'hindi_rhymes', 'moral_stories', 'english_rhymes', 'bedtime'
  final List<String> videoIds;
  final String emoji;
  final String description;
  final String duration;
  final String channel;
  final bool isDailyFeatured;

  const VideoStoryModel({
    required this.id,
    required this.title,
    required this.category,
    required this.videoIds,
    required this.emoji,
    required this.description,
    this.duration = '3:45',
    this.channel = 'Kids Delight',
    this.isDailyFeatured = false,
  });

  String get videoId => videoIds.isNotEmpty ? videoIds.first : '';
  String get thumbnailUrl => 'https://img.youtube.com/vi/$videoId/hqdefault.jpg';
  String get youtubeUrl => 'https://www.youtube.com/watch?v=$videoId';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'videoIds': videoIds,
      'emoji': emoji,
      'description': description,
      'duration': duration,
      'channel': channel,
      'isDailyFeatured': isDailyFeatured,
    };
  }

  factory VideoStoryModel.fromMap(Map<dynamic, dynamic> map) {
    List<String> vIds = [];
    if (map['videoIds'] != null && map['videoIds'] is List) {
      vIds = (map['videoIds'] as List).cast<String>();
    } else if (map['videoId'] != null && map['videoId'].toString().isNotEmpty) {
      vIds = [map['videoId'].toString()];
    }

    return VideoStoryModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      category: map['category'] ?? 'hindi_rhymes',
      videoIds: vIds.isNotEmpty ? vIds : ['tSFcimqJ7Xo'],
      emoji: map['emoji'] ?? '🎬',
      description: map['description'] ?? '',
      duration: map['duration'] ?? '3:30',
      channel: map['channel'] ?? 'Kids TV',
      isDailyFeatured: map['isDailyFeatured'] ?? false,
    );
  }
}
