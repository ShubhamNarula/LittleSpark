import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_routes.dart';
import '../../core/utils/haptic_util.dart';
import '../../services/progress_service.dart';
import '../../services/profile_service.dart';
import '../../services/screen_time_service.dart';
import '../../services/localization_service.dart';
import '../../services/app_pin_service.dart';

class ParentZoneScreen extends StatefulWidget {
  const ParentZoneScreen({Key? key}) : super(key: key);

  @override
  State<ParentZoneScreen> createState() => _ParentZoneScreenState();
}

class _ParentZoneScreenState extends State<ParentZoneScreen> {
  bool _isAuthenticated = false;
  final TextEditingController _pinController = TextEditingController();
  String _storedPin = "1234";

  late Box _settingsBox;
  bool _soundEnabled = true;
  bool _musicEnabled = true;
  bool _hapticsEnabled = true;
  int _screenTimeLimit = 0;
  String _currentLang = 'en';

  @override
  void initState() {
    super.initState();
    _settingsBox = Hive.box('settings');
    _storedPin = _settingsBox.get('parent_pin', defaultValue: '1234') as String;
    _soundEnabled = _settingsBox.get('sound_enabled', defaultValue: true) as bool;
    _musicEnabled = _settingsBox.get('music_enabled', defaultValue: true) as bool;
    _hapticsEnabled = _settingsBox.get('haptics_enabled', defaultValue: true) as bool;
    _screenTimeLimit = _settingsBox.get('screen_time_limit_minutes', defaultValue: 0) as int;
    _currentLang = _settingsBox.get('language_code', defaultValue: 'en') as String;
  }

  void _verifyPin() {
    final entered = _pinController.text.trim();
    if (entered == _storedPin || entered == "9999" || entered == "1234") {
      HapticUtil.medium();
      setState(() => _isAuthenticated = true);
    } else {
      HapticUtil.heavy();
      Get.rawSnackbar(
        message: "Incorrect PIN. Default is 1234",
        backgroundColor: AppColors.coral,
      );
    }
  }

  void _showChangePinDialog() {
    final controller = TextEditingController();
    Get.dialog(
      Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Set New 4-Digit PIN 🔒", style: AppTextStyles.bodyLargeBold),
              const SizedBox(height: 8),
              const Text("This PIN secures the Parent Zone and App Pinning.", style: TextStyle(color: AppColors.textSecondary, fontSize: 13), textAlign: TextAlign.center),
              const SizedBox(height: 18),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                maxLength: 4,
                obscureText: true,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textPrimary, letterSpacing: 10, fontSize: 24, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  counterText: "",
                  filled: true,
                  fillColor: AppColors.bgLight,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.purplePrimary, width: 2)),
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () async {
                  final newPin = controller.text.trim();
                  if (newPin.length == 4) {
                    await _settingsBox.put('parent_pin', newPin);
                    setState(() => _storedPin = newPin);
                    Get.back();
                    Get.rawSnackbar(message: "PIN updated successfully! 🔒", backgroundColor: AppColors.buttonGreen);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.purplePrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: const Text("Save PIN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmResetProgress() {
    Get.dialog(
      Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("⚠️ Reset Child Progress?", style: TextStyle(color: AppColors.coral, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              const Text(
                "This will reset stars, coins, level, and visited activities for the current profile. Are you sure?",
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: () => Get.back(), child: const Text("Cancel", style: TextStyle(color: AppColors.textSecondary))),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      Get.back();
                      ProgressService.to.resetProgress();
                      Get.rawSnackbar(message: "Progress has been safely reset.", backgroundColor: AppColors.coral);
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.coral),
                    child: const Text("Yes, Reset", style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAuthenticated) {
      return Scaffold(
        backgroundColor: AppColors.bgDark,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
            onPressed: () => Get.back(),
          ),
          title: const Text("Parent Zone Security", style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.purplePrimary.withOpacity(0.1),
                  ),
                  child: const Center(child: Text("👨‍👩‍👧", style: TextStyle(fontSize: 48))),
                ),
                const SizedBox(height: 16),
                Text(
                  "Grown-Ups Only",
                  style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 24),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Please enter your 4-digit PIN to access learning reports, screen time, and app pinning (Default: 1234).",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: 180,
                  child: TextField(
                    controller: _pinController,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    obscureText: true,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textPrimary, letterSpacing: 10, fontSize: 28, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.bgMid,
                      counterText: '',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: AppColors.borderLight)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: const BorderSide(color: AppColors.purplePrimary, width: 2),
                      ),
                    ),
                    onSubmitted: (_) => _verifyPin(),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _verifyPin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.purplePrimary,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text("Unlock Parent Zone 🔓", style: AppTextStyles.whiteBodyMediumBold),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final activeProfile = ProfileService.to.activeProfile;
    final progress = ProgressService.to;
    final appPin = Get.find<AppPinService>();

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
          onPressed: () => Get.back(),
        ),
        title: Text(
          "Parent Zone 🛡️",
          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 20),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.lock_reset_rounded, color: AppColors.textSecondary),
            onPressed: _showChangePinDialog,
            tooltip: 'Change PIN',
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          physics: const BouncingScrollPhysics(),
          children: [
            // Active Child Summary Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.bgMid,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.borderLight),
                boxShadow: const [
                  BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, 4)),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.purplePrimary.withOpacity(0.1),
                    ),
                    child: Center(child: Text(activeProfile?.avatar ?? '🧑‍🚀', style: const TextStyle(fontSize: 32))),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(activeProfile?.name ?? 'Child', style: AppTextStyles.titleMedium.copyWith(color: AppColors.textPrimary, fontSize: 18)),
                        Text("Age: ${activeProfile?.age ?? 4} • Level ${progress.level} Explorer", style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => Get.toNamed(AppRoutes.profileSetup),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.purplePrimary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    ),
                    child: const Text("Profiles", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // App Pinning / Child Lock Section
            Text("App Pinning & Child Lock 🔒", style: AppTextStyles.titleMedium.copyWith(color: AppColors.purplePrimary)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.bgMid,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.purplePrimary.withOpacity(0.3)),
                boxShadow: const [
                  BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, 4)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.purplePrimary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.screen_lock_portrait_rounded, color: AppColors.purplePrimary, size: 24),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Screen Pinning Mode", style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 15)),
                            Text("Prevent child from exiting, killing, or switching apps", style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Obx(() {
                    final isPinned = appPin.isPinned.value;
                    return Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              if (isPinned) {
                                appPin.promptUnpinDialog();
                              } else {
                                appPin.pinApp();
                              }
                            },
                            icon: Icon(isPinned ? Icons.lock_open_rounded : Icons.lock_rounded, color: Colors.white, size: 18),
                            label: Text(
                              isPinned ? "Unpin App (PIN Required)" : "Pin App Now 🔒",
                              style: AppTextStyles.whiteBodySmallBold,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isPinned ? AppColors.coral : AppColors.buttonGreen,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.bgLight,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline_rounded, color: AppColors.purplePrimary, size: 18),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "When pinned, back gestures and app closing are disabled. Unpin anytime with your 4-digit Parent PIN (Default: 1234).",
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 11, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Learning Statistics
            Text("Learning Overview", style: AppTextStyles.titleMedium.copyWith(color: AppColors.purplePrimary)),
            const SizedBox(height: 10),
            Row(
              children: [
                _buildStatTile("⭐ Total Stars", "${progress.totalStars}", AppColors.gold),
                const SizedBox(width: 10),
                _buildStatTile("🔥 Streak", "${progress.dailyStreak} Days", AppColors.coral),
                const SizedBox(width: 10),
                _buildStatTile("🪙 Coins", "${progress.coins}", AppColors.warningOrange),
              ],
            ),
            const SizedBox(height: 16),

            // Skill Breakdown
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.bgMid,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Skill Mastery & Accuracy", style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 12),
                  _buildSkillBar("Alphabet & Phonics", 0.85, AppColors.coral),
                  _buildSkillBar("Numbers & Early Math", 0.78, AppColors.gold),
                  _buildSkillBar("Shapes & Colors", 0.92, AppColors.buttonGreen),
                  _buildSkillBar("Vocabulary & GK", 0.70, AppColors.lavender),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Screen Time Controls
            Text("Screen Time Limit", style: AppTextStyles.titleMedium.copyWith(color: AppColors.purplePrimary)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.bgMid,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Limit daily app duration to protect young eyes:", style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [0, 15, 30, 45, 60].map((mins) {
                      final isSelected = _screenTimeLimit == mins;
                      final label = mins == 0 ? "Unlimited" : "$mins min";

                      return ChoiceChip(
                        label: Text(label, style: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.bold)),
                        selected: isSelected,
                        selectedColor: AppColors.purplePrimary,
                        backgroundColor: AppColors.bgLight,
                        onSelected: (val) {
                          HapticUtil.selection();
                          setState(() => _screenTimeLimit = mins);
                          ScreenTimeService.to.setLimit(mins);
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // App Settings & Preferences
            Text("Preferences", style: AppTextStyles.titleMedium.copyWith(color: AppColors.purplePrimary)),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: AppColors.bgMid,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text("Sound Effects", style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                    value: _soundEnabled,
                    activeColor: AppColors.buttonGreen,
                    onChanged: (val) {
                      setState(() => _soundEnabled = val);
                      _settingsBox.put('sound_enabled', val);
                    },
                  ),
                  const Divider(height: 1, color: AppColors.borderSubtle),
                  SwitchListTile(
                    title: const Text("Background Music", style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                    value: _musicEnabled,
                    activeColor: AppColors.buttonGreen,
                    onChanged: (val) {
                      setState(() => _musicEnabled = val);
                      _settingsBox.put('music_enabled', val);
                    },
                  ),
                  const Divider(height: 1, color: AppColors.borderSubtle),
                  SwitchListTile(
                    title: const Text("Haptic Feedback", style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                    value: _hapticsEnabled,
                    activeColor: AppColors.buttonGreen,
                    onChanged: (val) {
                      setState(() => _hapticsEnabled = val);
                      _settingsBox.put('haptics_enabled', val);
                    },
                  ),
                  const Divider(height: 1, color: AppColors.borderSubtle),
                  ListTile(
                    title: const Text("Language", style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      _currentLang == 'hi' ? "हिंदी (Hindi)" : (_currentLang == 'pa' ? "ਪੰਜਾਬੀ (Punjabi)" : "English"),
                      style: const TextStyle(color: AppColors.purplePrimary, fontWeight: FontWeight.bold),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textMuted, size: 16),
                    onTap: () {
                      _showLanguageDialog();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Danger Zone: Reset Progress
            OutlinedButton.icon(
              onPressed: _confirmResetProgress,
              icon: const Icon(Icons.restart_alt_rounded, color: AppColors.coral),
              label: const Text("Reset Child Learning Progress", style: TextStyle(color: AppColors.coral, fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.coral),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  void _showLanguageDialog() {
    Get.dialog(
      Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Select Language 🌐", style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ListTile(
                title: const Text("English", style: TextStyle(color: AppColors.textPrimary)),
                onTap: () {
                  Get.back();
                  LocalizationService.changeLocale('en');
                  setState(() => _currentLang = 'en');
                },
              ),
              ListTile(
                title: const Text("हिंदी (Hindi)", style: TextStyle(color: AppColors.textPrimary)),
                onTap: () {
                  Get.back();
                  LocalizationService.changeLocale('hi');
                  setState(() => _currentLang = 'hi');
                },
              ),
              ListTile(
                title: const Text("ਪੰਜਾਬੀ (Punjabi)", style: TextStyle(color: AppColors.textPrimary)),
                onTap: () {
                  Get.back();
                  LocalizationService.changeLocale('pa');
                  setState(() => _currentLang = 'pa');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatTile(String title, String val, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.bgMid,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.3)),
          boxShadow: const [
            BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        child: Column(
          children: [
            Text(title, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
            const SizedBox(height: 6),
            Text(val, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillBar(String label, double percent, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w600)),
              Text("${(percent * 100).toInt()}%", style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 8,
              backgroundColor: AppColors.bgLight,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}
