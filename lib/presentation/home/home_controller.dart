import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../core/constants/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/skill_mastery_model.dart';
import '../../services/progress_service.dart';
import '../../services/skill_mastery_service.dart';

class ModuleInfo {
  final String name;
  final String route;
  final String emoji;
  final List<Color> colors;
  final String category;
  final double Function() getProgress;

  ModuleInfo({
    required this.name,
    required this.route,
    required this.emoji,
    required this.colors,
    this.category = 'all',
    required this.getProgress,
  });

  double get progress => getProgress().clamp(0.0, 1.0);
}

class HomeController extends GetxController {
  final ProgressService _progress = ProgressService.to;
  final SkillMasteryService _mastery = SkillMasteryService.to;

  final RxString selectedCategory = 'all'.obs;

  RxInt get totalStars => _progress.totalStarsRx;
  RxSet<String> get unlockedBadges => _progress.unlockedBadges;
  RxInt get xp => _progress.xpRx;
  RxInt get coins => _progress.coinsRx;
  RxInt get level => _progress.levelRx;
  RxInt get dailyStreak => _progress.dailyStreakRx;
  RxString get selectedAvatar => _progress.selectedAvatarRx;

  // Daily challenge
  RxString get dailyChallengeType => _progress.dailyChallengeTypeRx;
  RxInt get dailyChallengeTarget => _progress.dailyChallengeTargetRx;
  RxInt get dailyChallengeProgress => _progress.dailyChallengeProgressRx;
  RxBool get dailyChallengeCompleted => _progress.dailyChallengeCompletedRx;

  Map<String, dynamic>? get currentChallengeInfo => _progress.currentChallengeInfo;

  /// Adaptive skill needing practice
  SkillMastery? get practiceRecommendation {
    final list = _mastery.getNeedsPracticeList(limit: 1);
    return list.isNotEmpty ? list.first : null;
  }

  late final List<ModuleInfo> modules;

  List<ModuleInfo> get filteredModules {
    if (selectedCategory.value == 'all') {
      return modules;
    }
    return modules.where((m) => m.category == selectedCategory.value || m.category == 'all').toList();
  }

  void setCategory(String category) {
    selectedCategory.value = category;
    update();
  }

  /// Time-of-day greeting emoji and text
  String get greetingEmoji {
    final hour = DateTime.now().hour;
    if (hour < 12) return '🌅';
    if (hour < 17) return '☀️';
    return '🌙';
  }

  String get greetingText {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  /// Rotating motivational quotes
  static const List<String> _quotes = [
    "Every expert was once a beginner! 🌟",
    "Learning is your superpower! 💪",
    "You're doing amazing! Keep going! 🚀",
    "Small steps lead to big adventures! 🏔️",
    "Today is a great day to learn! 📚",
    "You're a star learner! ⭐",
    "Practice makes perfect! 🎯",
    "Believe in yourself! You can do it! 🌈",
  ];

  String get dailyQuote {
    final dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
    return _quotes[dayOfYear % _quotes.length];
  }

  double get alphabetFindProgress {
    int totalFound = 0;
    try {
      final box = Hive.box('progress');
      for (int i = 1; i <= 5; i++) {
        final list = box.get('alphabetFind_stage_${i}_found');
        if (list != null && list is List) {
          totalFound += list.length;
        }
      }
    } catch (_) {}
    return totalFound / 26.0;
  }

  double get numbersFindProgress {
    int totalFound = 0;
    try {
      final box = Hive.box('progress');
      for (int i = 1; i <= 10; i++) {
        final list = box.get('numbersFind_stage_${i}_found');
        if (list != null && list is List) {
          totalFound += list.length;
        }
      }
    } catch (_) {}
    return totalFound / 100.0;
  }

  @override
  void onInit() {
    super.onInit();
    
    // Setup rich next-gen module catalog with categories
    modules = [
      ModuleInfo(
        name: 'Phonics A to Z 🔤',
        route: AppRoutes.alphabet,
        emoji: '🔤',
        category: 'abc',
        colors: AppColors.alphabetGradient,
        getProgress: () => _progress.visitedLetters.length / 26.0,
      ),
      ModuleInfo(
        name: 'Trace Letters ✍️',
        route: AppRoutes.letterTracing,
        emoji: '✍️',
        category: 'abc',
        colors: const [Color(0xFF8B5CF6), Color(0xFF6366F1)],
        getProgress: () => (_progress.visitedLetters.length / 26.0) * 0.8,
      ),
      ModuleInfo(
        name: 'Count 1-100 🔢',
        route: AppRoutes.numbers,
        emoji: '🔢',
        category: 'math',
        colors: AppColors.numbersGradient,
        getProgress: () => _progress.visitedNumbers.length / 100.0,
      ),
      ModuleInfo(
        name: 'Early Math ➕',
        route: AppRoutes.earlyMath,
        emoji: '➕',
        category: 'math',
        colors: const [Color(0xFF10B981), Color(0xFF3B82F6)],
        getProgress: () => (_progress.visitedNumbers.length / 50.0).clamp(0.0, 1.0),
      ),
      ModuleInfo(
        name: 'First Words 🗣️',
        route: AppRoutes.firstWords,
        emoji: '🗣️',
        category: 'abc',
        colors: const [Color(0xFFEC4899), Color(0xFFF97316)],
        getProgress: () => (_progress.voicePracticeCount / 15.0).clamp(0.0, 1.0),
      ),
      ModuleInfo(
        name: 'Body Parts 👦',
        route: AppRoutes.bodyParts,
        emoji: '👦',
        category: 'discovery',
        colors: const [Color(0xFFF43F5E), Color(0xFFFB923C)],
        getProgress: () => 0.6,
      ),
      ModuleInfo(
        name: 'Video Stories 🎬',
        route: AppRoutes.storyHaven,
        emoji: '🎬',
        category: 'art',
        colors: const [Color(0xFFEF4444), Color(0xFFF59E0B)],
        getProgress: () => (_progress.visitedRhymes.length / 10.0).clamp(0.0, 1.0),
      ),
      ModuleInfo(
        name: 'Space Explorer 🚀',
        route: AppRoutes.spaceExplorer,
        emoji: '🚀',
        category: 'discovery',
        colors: const [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
        getProgress: () => 0.75,
      ),
      ModuleInfo(
        name: 'Listen & Choose 🎧',
        route: AppRoutes.listenChoose,
        emoji: '🎧',
        category: 'games',
        colors: const [Color(0xFF8B5CF6), Color(0xFFEC4899)],
        getProgress: () => (_progress.miniGamesPlayed / 10.0).clamp(0.0, 1.0),
      ),
      ModuleInfo(
        name: 'Colors & Shapes 🎨',
        route: AppRoutes.colorsShapes,
        emoji: '🎨',
        category: 'art',
        colors: AppColors.colorsShapesGradient,
        getProgress: () => (_progress.visitedColors.length + _progress.visitedShapes.length) / 22.0,
      ),
      ModuleInfo(
        name: 'Animal Kingdom 🐾',
        route: AppRoutes.animals,
        emoji: '🐾',
        category: 'discovery',
        colors: AppColors.animalsGradient,
        getProgress: () => _progress.visitedAnimals.length / 24.0,
      ),
      ModuleInfo(
        name: 'Fruits & Veggies 🍎',
        route: AppRoutes.fruits,
        emoji: '🍎',
        category: 'discovery',
        colors: AppColors.fruitsVeggiesGradient,
        getProgress: () => _progress.visitedFruits.length / 35.0,
      ),
      ModuleInfo(
        name: 'Mini Games 🎮',
        route: AppRoutes.miniGames,
        emoji: '🎮',
        category: 'games',
        colors: AppColors.miniGamesGradient,
        getProgress: () => _progress.miniGamesPlayed / 20.0,
      ),
      ModuleInfo(
        name: 'My Rewards 🏅',
        route: AppRoutes.rewards,
        emoji: '🏅',
        category: 'all',
        colors: AppColors.rewardsGradient,
        getProgress: () => _progress.unlockedBadges.length / 8.0,
      ),
    ];
  }

  void refreshProgress() {
    update();
  }
}
