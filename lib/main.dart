import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'services/audio_service.dart';
import 'services/kid_voice_service.dart';
import 'services/tts_service.dart';
import 'services/progress_service.dart';
import 'services/skill_mastery_service.dart';
import 'services/analytics_service.dart';
import 'services/notification_service.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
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
  
  // Initialize global services so they are available on direct routing / web refresh
  final audio = Get.put(AudioService(), permanent: true);
  await audio.init();

  final kidVoice = Get.put(KidVoiceService(), permanent: true);
  await kidVoice.init();

  final tts = Get.put(TtsService(), permanent: true);
  await tts.init();

  final mastery = Get.put(SkillMasteryService(), permanent: true);
  await mastery.init();

  final progress = Get.put(ProgressService(), permanent: true);
  await progress.init();
  
  // Enforce portrait orientation (on mobile/tablets)
  try {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  } catch (_) {}

  // Status Bar Styling
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  runApp(const LittleSparkApp());
}
