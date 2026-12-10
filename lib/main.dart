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
import 'services/ad_service.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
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
  // ── Version-aware data reset on fresh install or app update ──
  // Ensures no stale Hive data carries over between versions.
  const String currentAppVersion = '1.0.10+11';
  final settingsBox = Hive.box('settings');
  final String? lastVersion = settingsBox.get('lastAppVersion') as String?;
  if (lastVersion == null || lastVersion != currentAppVersion) {
    debugPrint('[main] Version changed ($lastVersion → $currentAppVersion). Resetting all progress data.');
    await Hive.box('progress').clear();
    await Hive.box('missions').clear();
    await Hive.box('mastery').clear();
    await Hive.box('stickers').clear();
    await Hive.box('customization').clear();
    await settingsBox.put('lastAppVersion', currentAppVersion);
  }
  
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


  final mastery = Get.put(SkillMasteryService(), permanent: true);
  await mastery.init();

  final progress = Get.put(ProgressService(), permanent: true);
  await progress.init();

  final adService = Get.put(AdService(), permanent: true);
  await adService.init();
  
  // Enforce portrait orientation (on mobile/tablets)
  try {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  } catch (_) {}

  // Enable edge-to-edge & adaptive status bar styling (Android + iOS)
  try {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  } catch (_) {}
  SystemChrome.setSystemUIOverlayStyle(
    AppTheme.statusBarStyleForColor(AppColors.gradientTop),
  );

  runApp(const LittleSparkApp());
}
