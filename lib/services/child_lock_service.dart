import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/haptic_util.dart';
import 'audio_service.dart';

class ChildLockService extends GetxService {
  static ChildLockService get to => Get.find<ChildLockService>();

  final RxBool isLocked = false.obs;

  Future<ChildLockService> init() async {
    return this;
  }

  void activateLock() {
    isLocked.value = true;
    HapticUtil.medium();
    try {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } catch (_) {}

    Get.snackbar(
      "🔒 Toddler Lock Active",
      "Screen & navigation are locked. Tap the lock icon to exit.",
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.primary,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(16.0),
      borderRadius: 16.0,
      icon: const Icon(Icons.lock_rounded, color: Colors.white),
    );
  }

  void deactivateLock() {
    isLocked.value = false;
    HapticUtil.medium();
    try {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    } catch (_) {}

    Get.snackbar(
      "🔓 Unlocked",
      "Toddler Lock disabled. Welcome back!",
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.mintAccent,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(16.0),
      borderRadius: 16.0,
      icon: const Icon(Icons.lock_open_rounded, color: Colors.white),
    );
  }

  /// Displays Parent Gate dialog with arithmetic puzzle to unlock
  void showParentUnlockGate(BuildContext context) {
    HapticUtil.light();
    final random = Random();
    final a = random.nextInt(8) + 6; // 6 to 13
    final b = random.nextInt(8) + 5; // 5 to 12
    final correctAnswer = a + b;

    // 3 options for the parent
    final options = <int>{correctAnswer};
    while (options.length < 3) {
      final offset = random.nextInt(5) + 1;
      options.add(random.nextBool() ? correctAnswer + offset : correctAnswer - offset);
    }
    final shuffledOptions = options.toList()..shuffle();

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.0)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: const Icon(Icons.admin_panel_settings_rounded, color: AppColors.primary, size: 24.0),
            ),
            const SizedBox(width: 10.0),
            const Text(
              "Parent Gate 🔒",
              style: TextStyle(
                fontFamily: 'FredokaOne',
                fontSize: 20.0,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Parents only! Solve the math problem to unlock navigation:",
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 14.0,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 18.0),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
                decoration: BoxDecoration(
                  color: AppColors.pastelLavender,
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: Text(
                  "$a + $b = ?",
                  style: const TextStyle(
                    fontFamily: 'FredokaOne',
                    fontSize: 28.0,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: shuffledOptions.map((opt) {
                return ElevatedButton(
                  onPressed: () {
                    if (opt == correctAnswer) {
                      Navigator.of(ctx).pop();
                      if (Get.isRegistered<AudioService>()) {
                        AudioService.to.playStar();
                      }
                      deactivateLock();
                    } else {
                      HapticUtil.heavy();
                      if (Get.isRegistered<AudioService>()) {
                        AudioService.to.playTap();
                      }
                      Get.snackbar(
                        "Oops! Try Again",
                        "Incorrect answer for parent gate.",
                        backgroundColor: Colors.redAccent,
                        colorText: Colors.white,
                        duration: const Duration(seconds: 2),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.0)),
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                  ),
                  child: Text(
                    "$opt",
                    style: const TextStyle(
                      fontFamily: 'FredokaOne',
                      fontSize: 18.0,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
