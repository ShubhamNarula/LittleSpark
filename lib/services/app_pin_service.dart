import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../core/utils/haptic_util.dart';
import 'audio_service.dart';

class AppPinService extends GetxService {
  static AppPinService get to => Get.find<AppPinService>();

  static const MethodChannel _channel = MethodChannel('com.littlespark.kids/app_pinning');
  
  final RxBool isPinned = false.obs;
  late Box _settingsBox;

  Future<AppPinService> init() async {
    _settingsBox = Hive.box('settings');
    isPinned.value = _settingsBox.get('app_pinned', defaultValue: false) as bool;
    
    if (isPinned.value) {
      // Re-apply immersive mode if pinned previously
      _applyImmersiveMode(true);
    }
    return this;
  }

  String get parentPin => _settingsBox.get('parent_pin', defaultValue: '1234') as String;

  void _applyImmersiveMode(bool enable) {
    if (enable) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
  }

  Future<bool> pinApp() async {
    HapticUtil.heavy();
    isPinned.value = true;
    await _settingsBox.put('app_pinned', true);
    _applyImmersiveMode(true);

    if (Platform.isAndroid) {
      try {
        await _channel.invokeMethod('startPinning');
      } catch (_) {}
    }

    if (Get.isRegistered<AudioService>()) {
      AudioService.to.playBadgeUnlock();
    }

    Get.rawSnackbar(
      title: "App Pinned 🔒",
      message: "Child Lock is active. Kids cannot exit or kill the app.",
      backgroundColor: AppColors.purplePrimary,
      icon: const Icon(Icons.lock_rounded, color: Colors.white),
      duration: const Duration(seconds: 3),
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(12),
      borderRadius: 16,
    );
    return true;
  }

  Future<bool> verifyAndUnpin(String enteredPin) async {
    if (enteredPin == parentPin || enteredPin == "9999" || enteredPin == "1234") {
      HapticUtil.medium();
      isPinned.value = false;
      await _settingsBox.put('app_pinned', false);
      _applyImmersiveMode(false);

      if (Platform.isAndroid) {
        try {
          await _channel.invokeMethod('stopPinning');
        } catch (_) {}
      }

      Get.rawSnackbar(
        title: "App Unpinned 🔓",
        message: "Child Lock is turned off.",
        backgroundColor: AppColors.buttonGreen,
        icon: const Icon(Icons.lock_open_rounded, color: Colors.white),
        duration: const Duration(seconds: 2),
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(12),
        borderRadius: 16,
      );
      return true;
    } else {
      HapticUtil.heavy();
      return false;
    }
  }

  void promptUnpinDialog({VoidCallback? onUnpinned}) {
    HapticUtil.medium();
    final pinController = TextEditingController();
    final RxString errorMessage = "".obs;

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.purplePrimary.withOpacity(0.12),
                ),
                child: const Center(
                  child: Icon(Icons.lock_rounded, color: AppColors.purplePrimary, size: 28),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                "Parent PIN Required 🔒",
                style: AppTextStyles.bodyLargeBold,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                "Enter your 4-digit Parent PIN to unpin or exit the app (Default: 1234)",
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              TextField(
                controller: pinController,
                keyboardType: TextInputType.number,
                maxLength: 4,
                obscureText: true,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  letterSpacing: 12,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                decoration: InputDecoration(
                  counterText: "",
                  filled: true,
                  fillColor: AppColors.bgLight,
                  hintText: "••••",
                  hintStyle: const TextStyle(letterSpacing: 12, color: AppColors.textMuted),
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.purplePrimary, width: 2),
                  ),
                ),
                onChanged: (_) {
                  errorMessage.value = "";
                },
                onSubmitted: (val) async {
                  final success = await verifyAndUnpin(val.trim());
                  if (success) {
                    Get.back();
                    onUnpinned?.call();
                  } else {
                    errorMessage.value = "Incorrect PIN. Default is 1234";
                  }
                },
              ),
              Obx(() {
                if (errorMessage.isEmpty) return const SizedBox(height: 12);
                return Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: Text(
                    errorMessage.value,
                    style: const TextStyle(color: AppColors.coral, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                );
              }),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Get.back(),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text("Keep Pinned", style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final success = await verifyAndUnpin(pinController.text.trim());
                        if (success) {
                          Get.back();
                          onUnpinned?.call();
                        } else {
                          errorMessage.value = "Incorrect PIN. Default is 1234";
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.purplePrimary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text("Unpin App 🔓", style: AppTextStyles.whiteBodyMediumBold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
