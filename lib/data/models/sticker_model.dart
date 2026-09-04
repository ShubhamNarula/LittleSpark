class StickerModel {
  final String id;
  final String title;
  final String category; // 'animals', 'fruits', 'galaxy', 'alphabet', 'dino'
  final String emoji;
  final String rarity; // 'Common', 'Rare', 'Epic', 'Legendary'
  final String description;
  final int colorHex;

  const StickerModel({
    required this.id,
    required this.title,
    required this.category,
    required this.emoji,
    required this.rarity,
    required this.description,
    required this.colorHex,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'emoji': emoji,
      'rarity': rarity,
      'description': description,
      'colorHex': colorHex,
    };
  }

  factory StickerModel.fromMap(Map<dynamic, dynamic> map) {
    return StickerModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      category: map['category'] ?? 'animals',
      emoji: map['emoji'] ?? '⭐',
      rarity: map['rarity'] ?? 'Common',
      description: map['description'] ?? '',
      colorHex: map['colorHex'] ?? 0xFFF59E0B,
    );
  }
}
