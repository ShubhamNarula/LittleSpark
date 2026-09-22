import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';

class ScreenTimeService extends GetxService {
  static ScreenTimeService get to => Get.find();

  late Box _settingsBox;
  Timer? _timer;

  final RxInt _limitMinutes = 0.obs; // 0 means unlimited
  final RxInt _elapsedSeconds = 0.obs;
  final RxBool _isTimeUp = false.obs;
  final RxBool _warningShown = false.obs;

  int get limitMinutes => _limitMinutes.value;
  int get elapsedSeconds => _elapsedSeconds.value;
  int get remainingSeconds => _limitMinutes.value <= 0
      ? 999999
      : ((_limitMinutes.value * 60) - _elapsedSeconds.value).clamp(0, 999999);
  bool get isTimeUp => _isTimeUp.value;

  Future<ScreenTimeService> init() async {
    _settingsBox = Hive.box('settings');
    _limitMinutes.value = _settingsBox.get('screen_time_limit_minutes', defaultValue: 0) as int;
    _startSessionTimer();
    return this;
  }

  void setLimit(int minutes) {
    _limitMinutes.value = minutes;
    _settingsBox.put('screen_time_limit_minutes', minutes);
    _warningShown.value = false;
    _isTimeUp.value = false;
    _checkLimit();
  }

  void _startSessionTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _elapsedSeconds.value++;
      _checkLimit();
    });
  }

  void _checkLimit() {
    if (_limitMinutes.value <= 0) return;

    final totalAllowedSeconds = _limitMinutes.value * 60;
    final remaining = totalAllowedSeconds - _elapsedSeconds.value;

    // Warning at 2 minutes remaining
    if (remaining <= 120 && remaining > 0 && !_warningShown.value) {
      _warningShown.value = true;
      _showFriendlyWarning();
    }

    // Limit reached
    if (remaining <= 0 && !_isTimeUp.value) {
      _isTimeUp.value = true;
      _showTimeUpDialog();
    }
  }

  void _showFriendlyWarning() {
    Get.rawSnackbar(
      titleText: const Text(
        "⏰ Almost Time for a Break!",
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
      ),
      messageText: const Text(
        "2 minutes left of screen time today! Finish your activity!",
        style: TextStyle(color: Colors.white70, fontSize: 14),
      ),
      backgroundColor: AppColors.warningOrange,
      borderRadius: 16,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 5),
      snackPosition: SnackPosition.TOP,
      icon: const Text("⏳", style: TextStyle(fontSize: 28)),
    );
  }

  void _showTimeUpDialog() {
    Get.dialog(
      WillPopScope(
        onWillPop: () async => false, // Prevent dismissing
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.bgDark,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: AppColors.lavender.withOpacity(0.4), width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.lavender.withOpacity(0.3),
                  blurRadius: 24,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("🌟", style: TextStyle(fontSize: 64)),
                const SizedBox(height: 16),
                Text(
                  "Great Learning Today!",
                  textAlign: TextAlign.center,
                  style: AppTextStyles.displayMedium.copyWith(color: AppColors.gold),
                ),
                const SizedBox(height: 12),
                Text(
                  "You did an amazing job exploring and learning! Come back tomorrow for more fun adventures! 🚀",
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70, height: 1.4),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    // Parent can extend by 15 mins or close
                    _extendTime(15);
                    Get.back();
                  },
                  icon: const Icon(Icons.add_circle_outline, color: Colors.white),
                  label: const Text("Parent: Add 15 Min", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.purplePrimary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  void _extendTime(int minutes) {
    _limitMinutes.value += minutes;
    _isTimeUp.value = false;
    _warningShown.value = false;
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
