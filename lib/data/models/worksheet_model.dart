class WorksheetModel {
  final String id;
  final String title;
  final String category;
  final String emoji;
  final String instructions;
  final List<String> questions;
  final List<String> options;
  final List<int> correctIndices;

  const WorksheetModel({
    required this.id,
    required this.title,
    required this.category,
    required this.emoji,
    required this.instructions,
    required this.questions,
    required this.options,
    required this.correctIndices,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'emoji': emoji,
      'instructions': instructions,
      'questions': questions,
      'options': options,
      'correctIndices': correctIndices,
    };
  }

  factory WorksheetModel.fromJson(Map<dynamic, dynamic> json) {
    return WorksheetModel(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      emoji: json['emoji'] as String? ?? '📝',
      instructions: json['instructions'] as String? ?? '',
      questions: (json['questions'] as List<dynamic>).cast<String>(),
      options: (json['options'] as List<dynamic>).cast<String>(),
      correctIndices: (json['correctIndices'] as List<dynamic>).cast<int>(),
    );
  }
}
