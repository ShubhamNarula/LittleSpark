enum StarMallCategory {
  avatar,
  companion,
  theme,
  brush,
  sticker,
}

class StarMallItem {
  final String id;
  final String name;
  final StarMallCategory category;
  final String preview; // Emoji or asset
  final int starCost;
  final int coinCost;
  final String description;

  const StarMallItem({
    required this.id,
    required this.name,
    required this.category,
    required this.preview,
    required this.starCost,
    required this.coinCost,
    required this.description,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category.name,
    'preview': preview,
    'starCost': starCost,
    'coinCost': coinCost,
    'description': description,
  };

  factory StarMallItem.fromJson(Map<dynamic, dynamic> json) => StarMallItem(
    id: json['id'] as String,
    name: json['name'] as String,
    category: StarMallCategory.values.firstWhere(
      (c) => c.name == (json['category'] as String),
      orElse: () => StarMallCategory.avatar,
    ),
    preview: json['preview'] as String,
    starCost: (json['starCost'] as num).toInt(),
    coinCost: (json['coinCost'] as num).toInt(),
    description: json['description'] as String? ?? '',
  );
}
