import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/audio_service.dart';
import '../../../services/progress_service.dart';

class TodaysAdventureCard extends StatefulWidget {
  const TodaysAdventureCard({Key? key}) : super(key: key);

  @override
  State<TodaysAdventureCard> createState() => _TodaysAdventureCardState();
}

class _TodaysAdventureCardState extends State<TodaysAdventureCard> {
  late Box _box;
  final List<Map<String, dynamic>> _activities = [
    {
      'id': 'plan_alphabet',
      'title': 'Alphabet Tracing',
      'time': '3m',
      'emoji': '🔤',
      'route': AppRoutes.letterTracing,
      'completed': false,
    },
    {
      'id': 'plan_math',
      'title': 'Early Math Challenge',
      'time': '3m',
      'emoji': '➕',
      'route': AppRoutes.earlyMath,
      'completed': false,
    },
    {
      'id': 'plan_phonics',
      'title': 'Phonics & Sounds',
      'time': '2m',
      'emoji': '🗣️',
      'route': AppRoutes.phonicsAcademy,
      'completed': false,
    },
    {
      'id': 'plan_game',
      'title': 'Arcade Mini-Game',
      'time': '2m',
      'emoji': '🎮',
      'route': AppRoutes.miniGames,
      'completed': false,
    },
  ];

  bool _rewardClaimed = false;

  @override
  void initState() {
    super.initState();
    _box = Hive.box('daily_plan');
    _loadDailyPlan();
  }

  void _loadDailyPlan() {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final savedDate = _box.get('plan_date', defaultValue: '') as String;

    if (savedDate != today) {
      // New day: reset plan
      _box.put('plan_date', today);
      _box.put('plan_completed_ids', <String>[]);
      _box.put('plan_reward_claimed', false);
      _rewardClaimed = false;
    } else {
      final List savedCompleted = _box.get('plan_completed_ids', defaultValue: <dynamic>[]) as List;
      _rewardClaimed = _box.get('plan_reward_claimed', defaultValue: false) as bool;
      for (final a in _activities) {
        if (savedCompleted.contains(a['id'])) {
          a['completed'] = true;
        }
      }
    }
  }

  void _markCompleted(String id) {
    setState(() {
      for (final a in _activities) {
        if (a['id'] == id) {
          a['completed'] = true;
        }
      }
    });
    final completedIds = _activities.where((a) => a['completed'] == true).map((a) => a['id']).toList();
    _box.put('plan_completed_ids', completedIds);
  }

  void _claimReward() {
    if (_rewardClaimed) return;
    HapticUtil.heavy();
    AudioService.to.playBadgeUnlock();
    ProgressService.to.addStars(5);
    ProgressService.to.addCoins(25);
    ProgressService.to.addXP(50);

    setState(() => _rewardClaimed = true);
    _box.put('plan_reward_claimed', true);

    Get.rawSnackbar(
      titleText: const Text("🌟 Today's Adventure Complete! 🌟", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      messageText: const Text("+5 Stars, +25 Coins, +50 XP Earned!", style: TextStyle(color: Colors.white70)),
      backgroundColor: AppColors.buttonGreen,
      borderRadius: 16,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 4),
    );
  }

  @override
  Widget build(BuildContext context) {
    final completedCount = _activities.where((a) => a['completed'] == true).length;
    final allDone = completedCount == _activities.length;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: AppColors.bgMid,
        borderRadius: BorderRadius.circular(22.0),
        border: Border.all(
          color: allDone ? AppColors.buttonGreen.withOpacity(0.6) : AppColors.borderLight,
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x06000000), blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text("🚀", style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 8),
                  Text(
                    "Today's Adventure",
                    style: AppTextStyles.titleMedium.copyWith(color: AppColors.purplePrimary, fontSize: 16),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: allDone ? AppColors.buttonGreen.withOpacity(0.15) : AppColors.bgDark,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: allDone ? AppColors.buttonGreen.withOpacity(0.3) : AppColors.borderLight),
                ),
                child: Text(
                  "$completedCount/4 Done",
                  style: TextStyle(
                    color: allDone ? AppColors.buttonGreen : AppColors.textSecondary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // 4 activity chips
          Row(
            children: _activities.map((act) {
              final isDone = act['completed'] == true;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticUtil.selection();
                    AudioService.to.playButtonTap();
                    _markCompleted(act['id'] as String);
                    Get.toNamed(act['route'] as String);
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                    decoration: BoxDecoration(
                      color: isDone ? AppColors.buttonGreen.withOpacity(0.15) : AppColors.bgDark,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDone ? AppColors.buttonGreen : AppColors.borderLight,
                        width: 1.2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          isDone ? "✅" : act['emoji'] as String,
                          style: const TextStyle(fontSize: 18),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          act['time'] as String,
                          style: TextStyle(
                            color: isDone ? AppColors.buttonGreen : AppColors.textSecondary,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          if (allDone && !_rewardClaimed) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _claimReward,
                icon: const Icon(Icons.card_giftcard, color: Colors.white, size: 18),
                label: const Text("Claim Daily Adventure Reward! 🎁", style: TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonGreen,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
