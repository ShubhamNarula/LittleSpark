import 'package:flutter_test/flutter_test.dart';
import 'package:Littlespark/data/models/child_profile_model.dart';
import 'package:Littlespark/data/models/artwork_model.dart';
import 'package:Littlespark/data/models/worksheet_model.dart';
import 'package:Littlespark/data/models/star_mall_item_model.dart';
import 'package:Littlespark/data/models/daily_adventure_model.dart';
import 'package:Littlespark/data/datasources/numbers_100_data.dart';
import 'package:Littlespark/data/datasources/phonics_academy_data.dart';
import 'package:Littlespark/data/datasources/opposites_data.dart';
import 'package:Littlespark/data/datasources/general_knowledge_data.dart';
import 'package:Littlespark/data/datasources/life_skills_data.dart';
import 'package:Littlespark/data/datasources/time_money_data.dart';
import 'package:Littlespark/data/datasources/learning_walls_data.dart';
import 'package:Littlespark/data/datasources/star_mall_data.dart';

void main() {
  group('Phase 1 Models and Data Integrity Tests', () {
    test('ChildProfile creation and JSON serialization', () {
      final profile = ChildProfile(
        id: 'child_1',
        name: 'Aria',
        age: 5,
        avatar: '🦁',
        companion: '🐶',
        createdAt: DateTime(2026, 1, 1),
      );

      expect(profile.name, 'Aria');
      expect(profile.age, 5);
      expect(profile.avatar, '🦁');

      final json = profile.toJson();
      final fromJson = ChildProfile.fromJson(json);
      expect(fromJson.id, profile.id);
      expect(fromJson.name, profile.name);
      expect(fromJson.age, profile.age);
    });

    test('ArtworkModel serialization', () {
      final art = ArtworkModel(
        id: 'art_123',
        profileId: 'child_1',
        title: 'Rainbow Dragon',
        strokesJson: '[]',
        createdAt: DateTime(2026, 1, 1),
      );

      final json = art.toJson();
      final reconstructed = ArtworkModel.fromJson(json);
      expect(reconstructed.id, 'art_123');
      expect(reconstructed.title, 'Rainbow Dragon');
      expect(reconstructed.profileId, 'child_1');
    });

    test('WorksheetModel creation and question counts', () {
      const ws = WorksheetModel(
        id: 'ws_test',
        title: 'Test Worksheet',
        category: 'Alphabet',
        emoji: '🔤',
        instructions: 'Follow directions',
        questions: ['Q1', 'Q2'],
        options: ['A', 'B'],
        correctIndices: [0, 1],
      );

      expect(ws.questions.length, 2);
      expect(ws.correctIndices.length, 2);
    });

    test('StarMallData items and pricing', () {
      expect(StarMallData.allItems.isNotEmpty, true);
      for (final item in StarMallData.allItems) {
        expect(item.name.isNotEmpty, true);
        expect(item.starCost, greaterThan(0));
        expect(item.coinCost, greaterThan(0));
      }
    });

    test('DailyActivityItem and DailyLearningPlan completion state', () {
      final item1 = const DailyActivityItem(
        id: '1',
        title: 'Alphabet',
        category: 'Learn',
        route: '/alpha',
        durationText: '3m',
        icon: '🔤',
      ).copyWith(isCompleted: true);

      final item2 = const DailyActivityItem(
        id: '2',
        title: 'Math',
        category: 'Learn',
        route: '/math',
        durationText: '3m',
        icon: '➕',
      ).copyWith(isCompleted: true);

      final plan = DailyLearningPlan(
        dateStr: '2026-09-15',
        activities: [item1, item2],
      );

      expect(plan.isAllCompleted, true);
      expect(plan.completedCount, 2);
    });

    test('Numbers100Data contains exactly 100 items with valid words', () {
      expect(Numbers100Data.numbers.length, 100);
      expect(Numbers100Data.numbers[0].value, 1);
      expect(Numbers100Data.numbers[0].word, 'One');
      expect(Numbers100Data.numbers[99].value, 100);
      expect(Numbers100Data.numbers[99].word, 'One Hundred');
    });

    test('PhonicsAcademyData word families and CVC words', () {
      expect(PhonicsAcademyData.wordFamilies.containsKey('-at'), true);
      expect(PhonicsAcademyData.wordFamilies['-at']!.contains('CAT'), true);
      expect(PhonicsAcademyData.cvcWords.isNotEmpty, true);
      expect(PhonicsAcademyData.rhymingPairs.isNotEmpty, true);
    });

    test('OppositesData contains 12 verified opposite pairs', () {
      expect(OppositesData.pairs.length, 12);
      expect(OppositesData.pairs[0].word1, 'Big');
      expect(OppositesData.pairs[0].word2, 'Small');
    });

    test('GeneralKnowledgeData contains essential topics', () {
      expect(GeneralKnowledgeData.topics.isNotEmpty, true);
      for (final topic in GeneralKnowledgeData.topics) {
        expect(topic.items.isNotEmpty, true);
      }
    });

    test('LifeSkillsData lessons and quiz validation', () {
      expect(LifeSkillsData.lessons.isNotEmpty, true);
      for (final lesson in LifeSkillsData.lessons) {
        expect(lesson.options.length, greaterThanOrEqualTo(2));
        expect(lesson.correctIndex, lessThan(lesson.options.length));
      }
    });

    test('TimeMoneyData shopkeeper prices and currencies', () {
      expect(TimeMoneyData.shopItems.isNotEmpty, true);
      expect(TimeMoneyData.currencies.isNotEmpty, true);
      for (final item in TimeMoneyData.shopItems) {
        expect(item.priceInr, greaterThan(0));
      }
    });

    test('LearningWallsData contains 12 visual collection walls', () {
      expect(LearningWallsData.walls.length, 12);
      for (final wall in LearningWallsData.walls) {
        expect(wall.items.isNotEmpty, true);
        expect(wall.title.isNotEmpty, true);
      }
    });

    test('StarMallItem model serialization', () {
      final item = const StarMallItem(
        id: 'hat_pirate',
        name: 'Pirate Hat',
        category: StarMallCategory.avatar,
        preview: '🏴‍☠️',
        starCost: 10,
        coinCost: 50,
        description: 'A cool pirate hat!',
      );
      final json = item.toJson();
      final fromJson = StarMallItem.fromJson(json);
      expect(fromJson.id, 'hat_pirate');
      expect(fromJson.name, 'Pirate Hat');
      expect(fromJson.starCost, 10);
      expect(fromJson.coinCost, 50);
      expect(fromJson.preview, '🏴‍☠️');
      expect(fromJson.description, 'A cool pirate hat!');
    });
  });
}
