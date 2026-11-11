import 'package:flutter/material.dart';

class StoryPage {
  final int pageNumber;
  final String titleEn;
  final String titleHi;
  final String storyEn;
  final String storyHi;
  final String dialogueEn;
  final String dialogueHi;
  final String characterEmoji;
  final String sceneryEmoji;
  final Color pageBg;

  const StoryPage({
    required this.pageNumber,
    required this.titleEn,
    required this.titleHi,
    required this.storyEn,
    required this.storyHi,
    required this.dialogueEn,
    required this.dialogueHi,
    required this.characterEmoji,
    required this.sceneryEmoji,
    required this.pageBg,
  });

  String title(bool isHindi) => isHindi ? titleHi : titleEn;
  String story(bool isHindi) => isHindi ? storyHi : storyEn;
  String dialogue(bool isHindi) => isHindi ? dialogueHi : dialogueEn;
}

class BilingualBookModel {
  final String id;
  final String titleEn;
  final String titleHi;
  final String subtitleEn;
  final String subtitleHi;
  final String category;
  final String coverEmoji;
  final Color coverColor;
  final Color accentColor;
  final List<StoryPage> pages;

  const BilingualBookModel({
    required this.id,
    required this.titleEn,
    required this.titleHi,
    required this.subtitleEn,
    required this.subtitleHi,
    required this.category,
    required this.coverEmoji,
    required this.coverColor,
    required this.accentColor,
    required this.pages,
  });

  String title(bool isHindi) => isHindi ? titleHi : titleEn;
  String subtitle(bool isHindi) => isHindi ? subtitleHi : subtitleEn;
}

// Backward-compatible alias
typedef ComicBookModel = BilingualBookModel;
