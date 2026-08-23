import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

class NotificationService extends GetxService {
  static NotificationService get to => Get.find();

  FirebaseMessaging? _messaging;

  Future<NotificationService> init() async {
    try {
      _messaging = FirebaseMessaging.instance;
      
      // 1. Request runtime notification permissions (for Android 13+)
      bool permissionGranted = false;

      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final status = await Permission.notification.status;
        if (!status.isGranted) {
          final result = await Permission.notification.request();
          permissionGranted = result.isGranted;
        } else {
          permissionGranted = true;
        }
      }

      // Request via Firebase Messaging
      if (_messaging != null) {
        NotificationSettings settings = await _messaging!.requestPermission(
          alert: true,
          badge: true,
          sound: true,
          provisional: false,
        );

        if (settings.authorizationStatus == AuthorizationStatus.authorized) {
          permissionGranted = true;
        }

        if (kDebugMode) {
          print('NotificationService: Permission status: ${settings.authorizationStatus}, combined: $permissionGranted');
        }

        // Fetch FCM Token
        String? token = await _messaging!.getToken();
        if (kDebugMode) {
          print('NotificationService: FCM Registration Token: $token');
        }

        // Subscribe to announcements
        if (!kIsWeb) {
          await _messaging!.subscribeToTopic('announcements');
        }

        // Foreground messages
        FirebaseMessaging.onMessage.listen((RemoteMessage message) {
          if (message.notification != null) {
            _showForegroundNotification(message.notification!);
          }
        });

        // Background click
        FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
          if (kDebugMode) {
            print('NotificationService: Notification clicked: ${message.notification?.title}');
          }
        });

        // Initial message
        RemoteMessage? initialMessage = await _messaging!.getInitialMessage();
        if (initialMessage != null && kDebugMode) {
          print('NotificationService: Initial message: ${initialMessage.notification?.title}');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('NotificationService: Offline or not supported on this platform: $e');
      }
    }
    return this;
  }

  void _showForegroundNotification(RemoteNotification notification) {
    Get.snackbar(
      notification.title ?? "Announcement",
      notification.body ?? "",
      snackPosition: SnackPosition.TOP,
      backgroundColor: const Color(0xFF6C63FF),
      colorText: Colors.white,
      margin: const EdgeInsets.all(12),
      borderRadius: 16,
      icon: const Icon(
        Icons.campaign_rounded,
        color: Colors.white,
        size: 32,
      ),
      duration: const Duration(seconds: 6),
      boxShadows: [
        BoxShadow(
          color: Colors.black.withOpacity(0.15),
          blurRadius: 12,
          offset: const Offset(0, 6),
        ),
      ],
      shouldIconPulse: true,
      mainButton: TextButton(
        onPressed: () => Get.back(),
        child: const Text(
          "OK",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
