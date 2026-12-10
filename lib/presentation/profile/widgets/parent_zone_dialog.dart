import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/ad_service.dart';
import '../../../services/audio_service.dart';
import '../../../services/progress_service.dart';
import '../../../services/skill_mastery_service.dart';
import '../../../services/sticker_service.dart';

/// Clean Montessori Parent Zone Dialog protected by a quick grown-up math gate.
/// Removed dev-only Voice Engine Test tools; added Age Mode & Audio controls + real mastery stats.
class ParentZoneDialog extends StatefulWidget {
  const ParentZoneDialog({super.key});

  @override
  State<ParentZoneDialog> createState() => _ParentZoneDialogState();
}

class _ParentZoneDialogState extends State<ParentZoneDialog> {
  final _rand = Random();
  late int _a;
  late int _b;
  bool _unlocked = false;
  final TextEditingController _answerCtrl = TextEditingController();
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _a = 4 + _rand.nextInt(5);
    _b = 5 + _rand.nextInt(5);
  }

  @override
  void dispose() {
    _answerCtrl.dispose();
    super.dispose();
  }

  void _checkGate() {
    final val = int.tryParse(_answerCtrl.text.trim());
    if (val == _a * _b) {
      HapticUtil.medium();
      AudioService.to.playStar();
      setState(() {
        _unlocked = true;
        _errorMsg = null;
      });
    } else {
      HapticUtil.heavy();
      AudioService.to.playSoftOops();
      setState(() => _errorMsg = "Try again! Hint: $_a × $_b");
    }
  }

  void _confirmResetProgress() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          "Reset All Progress?",
          style: TextStyle(fontFamily: 'FredokaOne', color: AppColors.textPrimary),
        ),
        content: const Text(
          "This clears your child's learning progress and stickers from this device.",
          style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.coral),
            onPressed: () {
              ProgressService.to.resetProgress();
              StickerService.to.resetStickers();
              Get.back();
              Get.back();
              Get.snackbar(
                "Reset Complete",
                "Fresh learning profile created!",
                snackPosition: SnackPosition.TOP,
                backgroundColor: Colors.white,
                colorText: AppColors.textPrimary,
              );
            },
            child: const Text("Reset", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: _unlocked ? _buildDashboard() : _buildMathGate(),
    );
  }

  Widget _buildMathGate() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.pastelLavender,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Text("🔒", style: TextStyle(fontSize: 32)),
          ),
          const SizedBox(height: 12),
          const Text(
            "Parents Only",
            style: TextStyle(
              fontFamily: 'FredokaOne',
              fontSize: 22,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            "Solve this quick grown-up question to open Parent Insights:",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "$_a × $_b = ?",
            style: const TextStyle(
              fontFamily: 'FredokaOne',
              fontSize: 28,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _answerCtrl,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'FredokaOne',
              fontSize: 22,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: "Enter answer",
              filled: true,
              fillColor: AppColors.pastelSky,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
            onSubmitted: (_) => _checkGate(),
          ),
          if (_errorMsg != null) ...[
            const SizedBox(height: 8),
            Text(
              _errorMsg!,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w800,
                fontSize: 12,
                color: AppColors.coral,
              ),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Get.back(),
                  child: const Text(
                    "Cancel",
                    style: TextStyle(fontFamily: 'FredokaOne', color: AppColors.textSecondary),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: _checkGate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  child: const Text(
                    "Unlock",
                    style: TextStyle(fontFamily: 'FredokaOne', fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 560),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    "Parent Insights 📊",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'FredokaOne',
                      fontSize: 22,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Mastery & Usage Summary
            Obx(() {
              final masteryPct = (SkillMasteryService.to.overallMasteryPercent * 100).round();
              final mins = SkillMasteryService.to.totalPracticeTimeMinutes;
              final skillsCount = SkillMasteryService.to.skillsMap.length;
              return Row(
                children: [
                  _metricBox("🎯 $masteryPct%", "Mastery", AppColors.pastelMint),
                  const SizedBox(width: 10),
                  _metricBox("⏱️ ${mins}m", "Learning", AppColors.pastelSky),
                  const SizedBox(width: 10),
                  _metricBox("🧠 $skillsCount", "Skills", AppColors.pastelYellow),
                ],
              );
            }),

            const SizedBox(height: 14),
            Obx(() => Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.pastelLavender,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            "🥚 ${ProgressService.to.hatchedEggsCountRx.value} Eggs",
                            style: const TextStyle(
                              fontFamily: 'FredokaOne',
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            "🪷 ${ProgressService.to.visitedHindi.length} Hindi",
                            style: const TextStyle(
                              fontFamily: 'FredokaOne',
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            "🧼 ${ProgressService.to.completedHabits.length} Habits",
                            style: const TextStyle(
                              fontFamily: 'FredokaOne',
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )),

            const SizedBox(height: 16),
            const Text(
              "Age Focus Profile",
              style: TextStyle(
                fontFamily: 'FredokaOne',
                fontSize: 15,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Obx(() {
              final cur = ProgressService.to.selectedAgeGroupRx.value;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _ageOption('all', 'All Ages', cur),
                  _ageOption('toddler', '2–3 Yrs', cur),
                  _ageOption('preschool', '3–5 Yrs', cur),
                  _ageOption('explorer', '5–8 Yrs', cur),
                ],
              );
            }),

            const SizedBox(height: 16),
            Obx(() => SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    "Background Music",
                    style: TextStyle(
                      fontFamily: 'FredokaOne',
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  value: !AudioService.to.isBgmMuted.value,
                  activeColor: AppColors.mint,
                  onChanged: (v) => AudioService.to.setBgmMuted(!v),
                )),

            const SizedBox(height: 10),
            Obx(() => Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.pastelSky,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "AdMob Delivery Status",
                        style: TextStyle(
                          fontFamily: 'FredokaOne',
                          fontSize: 12,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Banner: ${AdService.to.lastBannerDiag.value}",
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        "Interstitial: ${AdService.to.lastInterstitialDiag.value}",
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )),

            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _confirmResetProgress,
                icon: const Icon(Icons.refresh_rounded, color: AppColors.coral),
                label: const Text(
                  "Reset Local Learning Progress",
                  style: TextStyle(
                    fontFamily: 'FredokaOne',
                    color: AppColors.coral,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.coral, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metricBox(String value, String label, Color bg) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontFamily: 'FredokaOne',
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w800,
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ageOption(String id, String label, String current) {
    final active = id == current;
    return GestureDetector(
      onTap: () {
        HapticUtil.light();
        ProgressService.to.setAgeGroup(id);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.pastelSky,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'FredokaOne',
            fontSize: 12,
            color: active ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
