import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'services/audio_service.dart';
import 'services/premium_tts_service.dart';
import 'services/kid_voice_service.dart';
import 'services/tts_service.dart';
import 'services/sticker_service.dart';
import 'services/progress_service.dart';
import 'services/skill_mastery_service.dart';
import 'services/analytics_service.dart';
import 'services/notification_service.dart';
import 'services/video_stories_service.dart';
import 'services/profile_service.dart';
import 'services/screen_time_service.dart';
import 'services/adaptive_difficulty_service.dart';
import 'services/app_pin_service.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables safely
  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    debugPrint('.env load skipped: $e');
  }
  
  // Initialize Firebase (safely catch if web/local platform options are omitted)
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint("Firebase initialization skipped/failed: $e");
  }

  // Register Analytics and Notifications (safe whether Firebase connected or offline)
  try {
    final analytics = Get.put(AnalyticsService(), permanent: true);
    await analytics.init();

    final notifications = Get.put(NotificationService(), permanent: true);
    await notifications.init();
  } catch (e) {
    debugPrint("Analytics/Notifications init skipped: $e");
  }

  // Initialize Hive
  await Hive.initFlutter();
  await Hive.openBox('progress');
  await Hive.openBox('settings');
  await Hive.openBox('customization');
  await Hive.openBox('missions');
  await Hive.openBox('mastery');
  await Hive.openBox('stickers');
  await Hive.openBox('video_stories');
  await Hive.openBox('profiles');
  await Hive.openBox('art_gallery');
  await Hive.openBox('worksheets');
  await Hive.openBox('daily_plan');
  
  // Initialize global services so they are available on direct routing / web refresh
  final audio = Get.put(AudioService(), permanent: true);
  await audio.init();

  final premiumTts = Get.put(PremiumTtsService(), permanent: true);
  await premiumTts.init();

  final kidVoice = Get.put(KidVoiceService(), permanent: true);
  await kidVoice.init();

  final tts = Get.put(TtsService(), permanent: true);
  await tts.init();

  final stickerService = Get.put(StickerService(), permanent: true);
  await stickerService.init();

  final videoStories = Get.put(VideoStoriesService(), permanent: true);
  await videoStories.init();

  final mastery = Get.put(SkillMasteryService(), permanent: true);
  await mastery.init();

  final progress = Get.put(ProgressService(), permanent: true);
  await progress.init();

  final profileService = Get.put(ProfileService(), permanent: true);
  await profileService.init();

  final screenTime = Get.put(ScreenTimeService(), permanent: true);
  await screenTime.init();

  final adaptiveDiff = Get.put(AdaptiveDifficultyService(), permanent: true);
  await adaptiveDiff.init();

  final appPin = Get.put(AppPinService(), permanent: true);
  await appPin.init();
  
  // Enforce portrait orientation (on mobile/tablets)
  try {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  } catch (_) {}

  // Status Bar Styling for Light Theme
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  runApp(const LittleSparkApp());
}
