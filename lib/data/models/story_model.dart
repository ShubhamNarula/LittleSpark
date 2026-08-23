class StoryScene {
  final String title;
  final String narration;
  final String illustrationEmoji;
  final List<String> interactiveEmojis;
  final String? questionPrompt;
  final List<String>? questionOptions;
  final int? correctOptionIndex;

  StoryScene({
    required this.title,
    required this.narration,
    required this.illustrationEmoji,
    required this.interactiveEmojis,
    this.questionPrompt,
    this.questionOptions,
    this.correctOptionIndex,
  });

  bool get hasQuestion => questionPrompt != null && questionOptions != null;
}

class StoryModel {
  final String id;
  final String title;
  final String coverEmoji;
  final String themeDescription;
  final int colorHex;
  final List<StoryScene> scenes;

  StoryModel({
    required this.id,
    required this.title,
    required this.coverEmoji,
    required this.themeDescription,
    required this.colorHex,
    required this.scenes,
  });
}
