import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService extends GetxService {
  static AnalyticsService get to => Get.find();

  FirebaseAnalytics? _analytics;
  NavigatorObserver? _observer;

  NavigatorObserver? get observer => _observer;

  Future<AnalyticsService> init() async {
    try {
      _analytics = FirebaseAnalytics.instance;
      await _analytics?.setAnalyticsCollectionEnabled(true);
      _observer = FirebaseAnalyticsObserver(analytics: _analytics!);
      if (kDebugMode) {
        print("AnalyticsService: Initialized successfully");
      }
    } catch (e) {
      if (kDebugMode) {
        print("AnalyticsService: Firebase not available, running in local mode: $e");
      }
    }
    return this;
  }

  /// Logs a custom event
  Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
  }) async {
    try {
      if (_analytics != null) {
        await _analytics!.logEvent(
          name: name,
          parameters: parameters,
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print("AnalyticsService: Error logging event '$name': $e");
      }
    }
  }

  /// Logs activity related to learning games/adventures
  Future<void> logGameActivity({
    required String gameName,
    required String action,
    String? detail,
  }) async {
    await logEvent(
      name: 'game_activity',
      parameters: {
        'game_name': gameName,
        'action': action,
        if (detail != null) 'detail': detail,
      },
    );
  }
}
