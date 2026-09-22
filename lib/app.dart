import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'services/analytics_service.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_routes.dart';

// Screens
import 'presentation/splash/splash_screen.dart';
import 'presentation/force_update/force_update_screen.dart';
import 'services/force_update_service.dart';
import 'presentation/home/home_screen.dart';
import 'presentation/home/home_controller.dart';
import 'presentation/home/learning_map_screen.dart';
import 'presentation/alphabet/alphabet_screen.dart';
import 'presentation/alphabet/alphabet_controller.dart';
import 'presentation/alphabet/letter_tracing_screen.dart';
import 'presentation/numbers/numbers_screen.dart';
import 'presentation/numbers/numbers_controller.dart';
import 'presentation/numbers/number_tracing_screen.dart';
import 'presentation/numbers/early_math_screen.dart';
import 'presentation/colors_shapes/colors_shapes_screen.dart';
import 'presentation/colors_shapes/colors_shapes_controller.dart';
import 'presentation/animals/animals_screen.dart';
import 'presentation/animals/animals_controller.dart';
import 'presentation/fruits/fruits_screen.dart';
import 'presentation/fruits/fruits_controller.dart';
import 'presentation/voice/voice_screen.dart';
import 'presentation/voice/voice_controller.dart';
import 'presentation/rewards/rewards_screen.dart';
import 'presentation/rewards/rewards_controller.dart';
import 'presentation/alphabet_find/alphabet_find_screen.dart';
import 'presentation/alphabet_find/alphabet_find_game_screen.dart';
import 'presentation/alphabet_find/alphabet_find_controller.dart';
import 'presentation/numbers_find/numbers_find_screen.dart';
import 'presentation/numbers_find/numbers_find_game_screen.dart';
import 'presentation/numbers_find/numbers_find_controller.dart';
import 'presentation/profile/profile_screen.dart';
import 'presentation/profile/profile_controller.dart';
import 'presentation/mini_games/mini_games_screen.dart';
import 'presentation/mini_games/mini_games_controller.dart';
import 'presentation/mini_games/games/listen_choose_game.dart';
import 'presentation/mini_games/games/pattern_logic_game.dart';
import 'presentation/rhymes/rhymes_screen.dart';
import 'presentation/rhymes/rhymes_controller.dart';
import 'presentation/vocabulary/first_words_screen.dart';
import 'presentation/vocabulary/body_parts_screen.dart';
import 'presentation/vocabulary/space_explorer_screen.dart';
import 'presentation/learning_adventure/controllers/adventure_controller.dart';
import 'presentation/learning_adventure/screens/adventure_home_screen.dart';
import 'presentation/learning_adventure/screens/adventure_game_screen.dart';
import 'presentation/learning_adventure/screens/adventure_result_screen.dart';
import 'presentation/rewards/sticker_book/sticker_book_screen.dart';
import 'presentation/video_stories/video_stories_screen.dart';
import 'services/localization_service.dart';
import 'presentation/navigation/main_navigation_screen.dart';
import 'presentation/profile_setup/profile_setup_screen.dart';
import 'presentation/parent_zone/parent_zone_screen.dart';
import 'presentation/alphabet/alphabet_academy_screen.dart';
import 'presentation/phonics/phonics_academy_screen.dart';
import 'presentation/word_builder/word_builder_screen.dart';
import 'presentation/numbers/numbers_100_screen.dart';
import 'presentation/math/math_arena_screen.dart';
import 'presentation/time/time_world_screen.dart';
import 'presentation/money/money_world_screen.dart';
import 'presentation/general_knowledge/general_knowledge_screen.dart';
import 'presentation/life_skills/life_skills_screen.dart';
import 'presentation/opposites/opposites_screen.dart';
import 'presentation/learning_walls/learning_walls_screen.dart';
import 'presentation/art_studio/art_studio_screen.dart';
import 'presentation/art_gallery/art_gallery_screen.dart';
import 'presentation/worksheets/worksheet_center_screen.dart';
import 'presentation/worksheets/interactive_worksheet_screen.dart';
import 'presentation/rewards/star_mall_screen.dart';

class LittleSparkApp extends StatelessWidget {
  const LittleSparkApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'LittleSpark',
      translations: LocalizationService(),
      locale: LocalizationService.currentLocale,
      fallbackLocale: LocalizationService.localeEn,
      theme: AppTheme.lightTheme,
      home: const InteractiveWorksheetScreen(initialCategory: 'Shapes'),
      debugShowCheckedModeBanner: false,
      defaultTransition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
      navigatorObservers: [
        if (Get.isRegistered<AnalyticsService>() && AnalyticsService.to.observer != null)
          AnalyticsService.to.observer!,
      ],
      getPages: [
        GetPage(
          name: AppRoutes.splash,
          page: () => const SplashScreen(),
        ),
        GetPage(
          name: AppRoutes.forceUpdate,
          page: () => ForceUpdateScreen(config: Get.arguments as UpdateConfig),
        ),
        GetPage(
          name: AppRoutes.home,
          page: () => const MainNavigationScreen(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<HomeController>()) {
              Get.put<HomeController>(HomeController(), permanent: true);
            }
            if (!Get.isRegistered<MiniGamesController>()) {
              Get.lazyPut<MiniGamesController>(() => MiniGamesController(), fenix: true);
            }
            if (!Get.isRegistered<AdventureController>()) {
              Get.lazyPut<AdventureController>(() => AdventureController(), fenix: true);
            }
          }),
        ),
        GetPage(
          name: AppRoutes.learningMap,
          page: () => const LearningMapScreen(),
        ),
        GetPage(
          name: AppRoutes.alphabet,
          page: () => const AlphabetScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut<AlphabetController>(() => AlphabetController());
          }),
        ),
        GetPage(
          name: AppRoutes.letterTracing,
          page: () => const LetterTracingScreen(),
        ),
        GetPage(
          name: AppRoutes.numbers,
          page: () => const NumbersScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut<NumbersController>(() => NumbersController());
          }),
        ),
        GetPage(
          name: AppRoutes.numberTracing,
          page: () => const NumberTracingScreen(),
        ),
        GetPage(
          name: AppRoutes.earlyMath,
          page: () => const EarlyMathScreen(),
        ),
        GetPage(
          name: AppRoutes.firstWords,
          page: () => const FirstWordsScreen(),
        ),
        GetPage(
          name: AppRoutes.bodyParts,
          page: () => const BodyPartsScreen(),
        ),
        GetPage(
          name: AppRoutes.spaceExplorer,
          page: () => const SpaceExplorerScreen(),
        ),
        GetPage(
          name: AppRoutes.storyHaven,
          page: () => const VideoStoriesScreen(),
        ),
        GetPage(
          name: AppRoutes.listenChoose,
          page: () => const ListenChooseGame(),
        ),
        GetPage(
          name: AppRoutes.patternLogic,
          page: () => const PatternLogicGame(),
        ),
        GetPage(
          name: AppRoutes.colorsShapes,
          page: () => const ColorsShapesScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut<ColorsShapesController>(() => ColorsShapesController());
          }),
        ),
        GetPage(
          name: AppRoutes.animals,
          page: () => const AnimalsScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut<AnimalsController>(() => AnimalsController());
          }),
        ),
        GetPage(
          name: AppRoutes.fruits,
          page: () => const FruitsScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut<FruitsController>(() => FruitsController());
          }),
        ),
        GetPage(
          name: AppRoutes.voice,
          page: () => const VoiceScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut<VoiceController>(() => VoiceController());
          }),
        ),
        GetPage(
          name: AppRoutes.rewards,
          page: () => const RewardsScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut<RewardsController>(() => RewardsController());
          }),
        ),
        GetPage(
          name: AppRoutes.alphabetFind,
          page: () => const AlphabetFindScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut<AlphabetFindController>(() => AlphabetFindController());
          }),
        ),
        GetPage(
          name: AppRoutes.alphabetFindGame,
          page: () => AlphabetFindGameScreen(),
        ),
        GetPage(
          name: AppRoutes.numbersFind,
          page: () => const NumbersFindScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut<NumbersFindController>(() => NumbersFindController());
          }),
        ),
        GetPage(
          name: AppRoutes.numbersFindGame,
          page: () => NumbersFindGameScreen(),
        ),
        GetPage(
          name: AppRoutes.profile,
          page: () => const ProfileScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut<ProfileController>(() => ProfileController());
          }),
        ),
        GetPage(
          name: AppRoutes.miniGames,
          page: () => const MiniGamesScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut<MiniGamesController>(() => MiniGamesController());
          }),
        ),
        GetPage(
          name: AppRoutes.rhymes,
          page: () => const RhymesScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut<RhymesController>(() => RhymesController());
          }),
        ),
        GetPage(
          name: AppRoutes.learningAdventure,
          page: () => const AdventureHomeScreen(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<AdventureController>()) {
              Get.put<AdventureController>(AdventureController(), permanent: true);
            }
          }),
        ),
        GetPage(
          name: AppRoutes.learningAdventureGame,
          page: () => const AdventureGameScreen(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<AdventureController>()) {
              Get.put<AdventureController>(AdventureController(), permanent: true);
            }
          }),
        ),
        GetPage(
          name: AppRoutes.learningAdventureResult,
          page: () => const AdventureResultScreen(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<AdventureController>()) {
              Get.put<AdventureController>(AdventureController(), permanent: true);
            }
          }),
        ),
        GetPage(
          name: AppRoutes.stickerBook,
          page: () => const StickerBookScreen(),
        ),
        GetPage(
          name: AppRoutes.mainNav,
          page: () => const MainNavigationScreen(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<HomeController>()) {
              Get.put<HomeController>(HomeController(), permanent: true);
            }
            if (!Get.isRegistered<MiniGamesController>()) {
              Get.lazyPut<MiniGamesController>(() => MiniGamesController(), fenix: true);
            }
            if (!Get.isRegistered<AdventureController>()) {
              Get.lazyPut<AdventureController>(() => AdventureController(), fenix: true);
            }
          }),
        ),
        GetPage(
          name: AppRoutes.profileSetup,
          page: () => const ProfileSetupScreen(),
        ),
        GetPage(
          name: AppRoutes.parentZone,
          page: () => const ParentZoneScreen(),
        ),
        GetPage(
          name: AppRoutes.alphabetAcademy,
          page: () => const AlphabetAcademyScreen(),
        ),
        GetPage(
          name: AppRoutes.phonicsAcademy,
          page: () => const PhonicsAcademyScreen(),
        ),
        GetPage(
          name: AppRoutes.wordBuilder,
          page: () => const WordBuilderScreen(),
        ),
        GetPage(
          name: AppRoutes.numbers100,
          page: () => const Numbers100Screen(),
        ),
        GetPage(
          name: AppRoutes.mathArena,
          page: () => const MathArenaScreen(),
        ),
        GetPage(
          name: AppRoutes.timeWorld,
          page: () => const TimeWorldScreen(),
        ),
        GetPage(
          name: AppRoutes.moneyWorld,
          page: () => const MoneyWorldScreen(),
        ),
        GetPage(
          name: AppRoutes.generalKnowledge,
          page: () => const GeneralKnowledgeScreen(),
        ),
        GetPage(
          name: AppRoutes.lifeSkills,
          page: () => const LifeSkillsScreen(),
        ),
        GetPage(
          name: AppRoutes.opposites,
          page: () => const OppositesScreen(),
        ),
        GetPage(
          name: AppRoutes.learningWalls,
          page: () => const LearningWallsScreen(),
        ),
        GetPage(
          name: AppRoutes.artStudio,
          page: () => const ArtStudioScreen(),
        ),
        GetPage(
          name: AppRoutes.artGallery,
          page: () => const ArtGalleryScreen(),
        ),
        GetPage(
          name: AppRoutes.worksheetCenter,
          page: () => const WorksheetCenterScreen(),
        ),
        GetPage(
          name: AppRoutes.interactiveWorksheets,
          page: () => const InteractiveWorksheetScreen(),
        ),
        GetPage(
          name: AppRoutes.starMall,
          page: () => const StarMallScreen(),
        ),
      ],
    );
  }
}
