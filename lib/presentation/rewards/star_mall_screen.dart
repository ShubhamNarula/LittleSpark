import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/haptic_util.dart';
import '../../data/models/star_mall_item_model.dart';
import '../../data/datasources/star_mall_data.dart';
import '../../services/audio_service.dart';
import '../../services/progress_service.dart';
import '../../services/profile_service.dart';

class StarMallScreen extends StatefulWidget {
  const StarMallScreen({Key? key}) : super(key: key);

  @override
  State<StarMallScreen> createState() => _StarMallScreenState();
}

class _StarMallScreenState extends State<StarMallScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Box _box;
  final Set<String> _unlockedItemIds = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _box = Hive.box('customization');
    _loadUnlocked();
  }

  void _loadUnlocked() {
    final List list = _box.get('unlocked_items', defaultValue: <dynamic>[]) as List;
    setState(() {
      _unlockedItemIds.addAll(list.cast<String>());
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _buyOrEquipItem(StarMallItem item) {
    final progress = ProgressService.to;
    final isUnlocked = _unlockedItemIds.contains(item.id);

    if (isUnlocked) {
      // Equip item
      HapticUtil.selection();
      AudioService.to.playButtonTap();
      if (item.category == StarMallCategory.avatar) {
        progress.updateAvatar(item.preview);
        final profile = ProfileService.to.activeProfile;
        if (profile != null) {
          ProfileService.to.updateProfile(profile.copyWith(avatar: item.preview));
        }
        Get.rawSnackbar(message: "Equipped ${item.name} as your avatar! ✨", backgroundColor: AppColors.buttonGreen);
      } else {
        Get.rawSnackbar(message: "${item.name} is ready for use! 🌟", backgroundColor: AppColors.purplePrimary);
      }
      return;
    }

    // Check if child has enough stars or coins
    final hasEnough = progress.totalStars >= item.starCost && progress.coins >= item.coinCost;
    if (!hasEnough) {
      HapticUtil.medium();
      Get.rawSnackbar(
        titleText: const Text("Need More Stars or Coins!", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        messageText: Text("Complete learning activities to earn ${item.starCost} ⭐ and ${item.coinCost} 🪙! (No real money)", style: const TextStyle(color: Colors.white70)),
        backgroundColor: AppColors.warningOrange,
      );
      return;
    }

    // Unlock!
    HapticUtil.heavy();
    AudioService.to.playBadgeUnlock();
    progress.spendCoins(item.coinCost);

    setState(() {
      _unlockedItemIds.add(item.id);
    });
    _box.put('unlocked_items', _unlockedItemIds.toList());

    if (item.category == StarMallCategory.avatar) {
      progress.updateAvatar(item.preview);
      final profile = ProfileService.to.activeProfile;
      if (profile != null) {
        ProfileService.to.updateProfile(profile.copyWith(avatar: item.preview));
      }
    }

    Get.rawSnackbar(
      titleText: const Text("Item Unlocked! 🎉", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      messageText: Text("You unlocked ${item.name}!", style: const TextStyle(color: Colors.white70)),
      backgroundColor: AppColors.buttonGreen,
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = ProgressService.to;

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
          "Star Mall 🌟",
          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 20),
        ),
        actions: [
          Obx(() {
            return Row(
              children: [
                _buildStatBadge("⭐", "${progress.totalStars}", AppColors.gold),
                const SizedBox(width: 6),
                _buildStatBadge("🪙", "${progress.coins}", AppColors.warningOrange),
                const SizedBox(width: 12),
              ],
            );
          }),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.purplePrimary,
          indicatorWeight: 3,
          labelColor: AppColors.purplePrimary,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: const [
            Tab(text: "Avatars"),
            Tab(text: "Companions"),
            Tab(text: "Brushes"),
            Tab(text: "Themes"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCategoryGrid(StarMallCategory.avatar),
          _buildCategoryGrid(StarMallCategory.companion),
          _buildCategoryGrid(StarMallCategory.brush),
          _buildCategoryGrid(StarMallCategory.theme),
        ],
      ),
    );
  }

  Widget _buildCategoryGrid(StarMallCategory category) {
    final items = StarMallData.allItems.where((i) => i.category == category).toList();

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.95,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final isUnlocked = _unlockedItemIds.contains(item.id);

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.bgMid,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isUnlocked ? AppColors.buttonGreen.withOpacity(0.6) : AppColors.borderLight,
              width: 1.5,
            ),
            boxShadow: const [
              BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(item.preview, style: const TextStyle(fontSize: 40)),
              const SizedBox(height: 6),
              Text(
                item.name,
                style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                item.description,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _buyOrEquipItem(item),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isUnlocked ? AppColors.buttonGreen : AppColors.purplePrimary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  child: Text(
                    isUnlocked ? "Equip ✅" : "${item.starCost}⭐ ${item.coinCost}🪙",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatBadge(String emoji, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }
}
