import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'services/analytics_service.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_routes.dart';
import 'services/force_update_service.dart';

import 'presentation/splash/splash_screen.dart';
import 'presentation/force_update/force_update_screen.dart';
import 'presentation/home/home_screen.dart';
import 'presentation/home/home_controller.dart';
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
import 'presentation/mini_games/games/listen_choose_game.dart';
import 'presentation/mini_games/games/pattern_logic_game.dart';
import 'presentation/mini_games/games/shadow_match_game.dart';
import 'presentation/mini_games/games/sorting_mania_game.dart';
import 'presentation/mini_games/games/surprise_eggs_game.dart';
import 'presentation/music_studio/music_studio_screen.dart';
import 'presentation/hindi/hindi_varnamala_screen.dart';
import 'presentation/knowledge/good_habits_screen.dart';
import 'presentation/knowledge/opposites_screen.dart';
import 'presentation/knowledge/world_knowledge_screen.dart';
import 'presentation/rhymes/rhymes_screen.dart';
import 'presentation/rhymes/rhymes_controller.dart';
import 'presentation/vocabulary/first_words_screen.dart';
import 'presentation/vocabulary/body_parts_screen.dart';
import 'presentation/vocabulary/space_explorer_screen.dart';
import 'presentation/rewards/sticker_book/sticker_book_screen.dart';
import 'presentation/comic_books/comic_books_screen.dart';

class LittleSparkApp extends StatelessWidget {
  const LittleSparkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'LittleSpark',
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.splash,
      debugShowCheckedModeBanner: false,
      defaultTransition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 280),
      builder: (context, child) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: AppTheme.statusBarStyleForColor(AppColors.gradientTop),
          child: child ?? const SizedBox.shrink(),
        );
      },
      navigatorObservers: [
        if (Get.isRegistered<AnalyticsService>() &&
            AnalyticsService.to.observer != null)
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
          page: () => const HomeScreen(),
          binding: BindingsBuilder(() {
            if (!Get.isRegistered<HomeController>()) {
              Get.put<HomeController>(HomeController(), permanent: true);
            }
          }),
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
          page: () => const ComicBooksScreen(),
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
          name: AppRoutes.shadowMatch,
          page: () => const ShadowMatchGame(),
        ),
        GetPage(
          name: AppRoutes.sortingMania,
          page: () => const SortingManiaGame(),
        ),
        GetPage(
          name: AppRoutes.surpriseEggs,
          page: () => const SurpriseEggsGame(),
        ),
        GetPage(
          name: AppRoutes.musicStudio,
          page: () => const MusicStudioScreen(),
        ),
        GetPage(
          name: AppRoutes.hindiVarnamala,
          page: () => const HindiVarnamalaScreen(),
        ),
        GetPage(
          name: AppRoutes.goodHabits,
          page: () => const GoodHabitsScreen(),
        ),
        GetPage(
          name: AppRoutes.opposites,
          page: () => const OppositesScreen(),
        ),
        GetPage(
          name: AppRoutes.worldKnowledge,
          page: () => const WorldKnowledgeScreen(),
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
          name: AppRoutes.rhymes,
          page: () => const RhymesScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut<RhymesController>(() => RhymesController());
          }),
        ),
        GetPage(
          name: AppRoutes.stickerBook,
          page: () => const StickerBookScreen(),
        ),
        GetPage(
          name: AppRoutes.comicBooks,
          page: () => const ComicBooksScreen(),
        ),
      ],
    );
  }
}
