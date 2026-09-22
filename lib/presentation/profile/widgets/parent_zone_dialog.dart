import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/progress_service.dart';
import '../../../services/skill_mastery_service.dart';
import '../../../services/premium_tts_service.dart';

class ParentZoneDialog extends StatefulWidget {
  const ParentZoneDialog({Key? key}) : super(key: key);

  @override
  State<ParentZoneDialog> createState() => _ParentZoneDialogState();
}

class _ParentZoneDialogState extends State<ParentZoneDialog> {
  final TextEditingController _mathController = TextEditingController();
  int _num1 = 12;
  int _num2 = 15;
  bool _isUnlocked = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _generateEquation();
  }

  void _generateEquation() {
    _num1 = 10 + (DateTime.now().millisecond % 15);
    _num2 = 10 + (DateTime.now().microsecond % 15);
  }

  void _verifyMath() {
    final text = _mathController.text.trim();
    final ans = int.tryParse(text);
    if (ans == (_num1 + _num2)) {
      HapticUtil.heavy();
      setState(() {
        _isUnlocked = true;
        _error = '';
      });
    } else {
      HapticUtil.light();
      setState(() {
        _error = 'Incorrect answer. Please solve the equation to continue.';
      });
    }
  }

  @override
  void dispose() {
    _mathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mastery = SkillMasteryService.to;
    final progress = ProgressService.to;

    return Dialog(
      backgroundColor: AppColors.bgMid,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.0)),
      child: Container(
        padding: const EdgeInsets.all(24.0),
        constraints: const BoxConstraints(maxWidth: 420.0),
        child: _isUnlocked
            ? _buildParentDashboard(mastery, progress)
            : _buildMathGate(),
      ),
    );
  }

  Widget _buildMathGate() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          "Parent Zone Gate 🔒",
          style: TextStyle(
            fontFamily: 'FredokaOne',
            fontSize: 22.0,
            color: AppColors.purplePrimary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10.0),
        Text(
          "To view learning analytics, please solve this adult math check:",
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20.0),
        Text(
          "$_num1 + $_num2 = ?",
          style: AppTextStyles.displayMedium.copyWith(fontSize: 32.0, color: AppColors.purplePrimary, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16.0),
        TextField(
          controller: _mathController,
          keyboardType: TextInputType.number,
          autofocus: true,
          style: AppTextStyles.bodyExtraLarge.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            hintText: "Enter sum",
            hintStyle: const TextStyle(color: AppColors.textMuted),
            filled: true,
            fillColor: AppColors.bgDark,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16.0),
              borderSide: const BorderSide(color: AppColors.borderLight),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16.0),
              borderSide: const BorderSide(color: AppColors.purplePrimary, width: 2),
            ),
          ),
        ),
        if (_error.isNotEmpty) ...[
          const SizedBox(height: 8.0),
          Text(
            _error,
            style: const TextStyle(color: Colors.redAccent, fontSize: 12.0),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: 20.0),
        Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: () => Get.back(),
                child: const Text("Cancel", style: TextStyle(color: AppColors.textSecondary)),
              ),
            ),
            const SizedBox(width: 12.0),
            Expanded(
              child: ElevatedButton(
                onPressed: _verifyMath,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.purplePrimary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text("Unlock 🔓", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildParentDashboard(SkillMasteryService mastery, ProgressService progress) {
    final strongSkills = mastery.getStrongSkillsList(limit: 4);
    final needsPractice = mastery.getNeedsPracticeList(limit: 4);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            "📊 Parent Learning Insights",
            style: TextStyle(
              fontFamily: 'FredokaOne',
              fontSize: 22.0,
              color: AppColors.purplePrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16.0),

          // Overview Metrics Row
          Row(
            children: [
              Expanded(
                child: _buildMetricCard("Learning Time", "${mastery.totalPracticeTimeMinutes} min", "⏱️"),
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: _buildMetricCard("Mastery", "${mastery.overallMasteryPercent.toInt()}%", "🌟"),
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: _buildMetricCard("Streak", "${progress.dailyStreak} days", "🔥"),
              ),
            ],
          ),
          const SizedBox(height: 18.0),

          // Strong Skills
          Text("💪 Strong Skills", style: AppTextStyles.bodyMediumBold.copyWith(color: Color(0xFF047857))),
          const SizedBox(height: 6.0),
          if (strongSkills.isEmpty)
            Text("Keep exploring modules to build mastery!", style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary))
          else
            Column(
              children: strongSkills.map((s) => _buildSkillRow(s.title, "${s.masteryPercent.toInt()}%", Color(0xFF047857))).toList(),
            ),
          const SizedBox(height: 14.0),

          // Needs Practice Skills
          Text("🎯 Suggested Practice", style: AppTextStyles.bodyMediumBold.copyWith(color: AppColors.warningOrange)),
          const SizedBox(height: 6.0),
          if (needsPractice.isEmpty)
            Text("No struggling areas detected! Outstanding!", style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary))
          else
            Column(
              children: needsPractice.map((s) => _buildSkillRow(s.title, "${s.masteryPercent.toInt()}%", AppColors.warningOrange)).toList(),
            ),
          // Voice Engine & Quality Test
          const SizedBox(height: 18.0),
          Container(
            padding: const EdgeInsets.all(14.0),
            decoration: BoxDecoration(
              color: AppColors.bgDark,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.record_voice_over_rounded, color: AppColors.purplePrimary, size: 18.0),
                    const SizedBox(width: 8.0),
                    Text(
                      "Voice Engine Test 🎙️",
                      style: AppTextStyles.bodySmallBold.copyWith(color: AppColors.purplePrimary),
                    ),
                  ],
                ),
                const SizedBox(height: 6.0),
                Text(
                  "Test human-like Neural/Studio voices live:",
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary, fontSize: 11.0),
                ),
                const SizedBox(height: 10.0),
                Wrap(
                  spacing: 8.0,
                  runSpacing: 8.0,
                  children: [
                    _buildVoiceTestButton("Great job! 🌟", () {
                      PremiumTtsService.to.speak("Great job!");
                    }),
                    _buildVoiceTestButton("A is for Apple 🍎", () {
                      PremiumTtsService.to.speak("A is for Apple");
                    }),
                    _buildVoiceTestButton("बहुत बढ़िया! 🇮🇳", () {
                      PremiumTtsService.to.speak("बहुत बढ़िया!");
                    }),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18.0),

          // Reset progress action
          OutlinedButton.icon(
            onPressed: () {
              Get.defaultDialog(
                title: "Reset All Progress?",
                titleStyle: const TextStyle(fontFamily: 'FredokaOne', color: Colors.redAccent),
                middleText: "This will clear all stars, coins, and learning progress. Are you sure?",
                middleTextStyle: const TextStyle(color: AppColors.textSecondary),
                backgroundColor: AppColors.bgMid,
                textConfirm: "Yes, Reset",
                textCancel: "Cancel",
                confirmTextColor: Colors.white,
                buttonColor: Colors.redAccent,
                onConfirm: () {
                  progress.resetProgress();
                  Get.back(); // close dialog
                  Get.back(); // close parent zone
                },
              );
            },
            icon: const Icon(Icons.delete_forever, color: Colors.redAccent, size: 18.0),
            label: const Text("Reset All Progress", style: TextStyle(color: Colors.redAccent)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.redAccent),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
            ),
          ),
          const SizedBox(height: 12.0),

          ElevatedButton(
            onPressed: () => Get.back(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.bgDark,
              foregroundColor: AppColors.textPrimary,
              side: const BorderSide(color: AppColors.borderLight),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
            ),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, String icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
      decoration: BoxDecoration(
        color: AppColors.bgDark,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 20.0)),
          const SizedBox(height: 4.0),
          Text(value, style: AppTextStyles.bodyMediumBold.copyWith(color: AppColors.textPrimary)),
          Text(title, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary, fontSize: 10.0)),
        ],
      ),
    );
  }

  Widget _buildSkillRow(String title, String percent, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Text(percent, style: AppTextStyles.bodySmallBold.copyWith(color: color, fontSize: 11.0)),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceTestButton(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        HapticUtil.light();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
        decoration: BoxDecoration(
          color: AppColors.purplePrimary.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10.0),
          border: Border.all(color: AppColors.purplePrimary.withOpacity(0.35)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: AppColors.purplePrimary,
            fontWeight: FontWeight.bold,
            fontSize: 12.0,
          ),
        ),
      ),
    );
  }
}
