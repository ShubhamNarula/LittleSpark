import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../data/datasources/badges_data.dart';
import '../../../services/audio_service.dart';
import '../../../services/progress_service.dart';
import '../../../services/sticker_service.dart';
import '../../shared/widgets/ad_banner_widget.dart';
import '../home_controller.dart';

class _ShopAvatar {
  final String emoji;
  final String name;
  final int cost;

  const _ShopAvatar(this.emoji, this.name, this.cost);
}

class RewardsTabView extends StatelessWidget {
  final HomeController controller;
  const RewardsTabView({super.key, required this.controller});

  static const List<_ShopAvatar> _avatarShop = [
    _ShopAvatar('🧑‍🚀', 'Astronaut', 0),
    _ShopAvatar('🦁', 'Leo Lion', 0),
    _ShopAvatar('🐯', 'Toby Tiger', 0),
    _ShopAvatar('🐼', 'Poko Panda', 0),
    _ShopAvatar('🦊', 'Foxy Explorer', 0),
    _ShopAvatar('🦄', 'Magic Unicorn', 25),
    _ShopAvatar('🦖', 'Dino Buddy', 40),
    _ShopAvatar('🤖', 'Robo Spark', 60),
    _ShopAvatar('👑', 'Royal Crown', 100),
    _ShopAvatar('🐉', 'Baby Dragon', 120),
  ];

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // 1. Header
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 56, 20, 12),
            child: Text(
              "Stickers & Trophies 🎨",
              maxLines: 1,
              style: TextStyle(
                fontFamily: 'FredokaOne',
                fontSize: 26,
                color: Colors.white,
              ),
            ),
          ),
        ),

        // 2. Hero Collection Card
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: AppColors.clayShadow,
              ),
              child: Obx(() {
                final stickers = StickerService.to.unlockedCount;
                final gamesPlayed = ProgressService.to.miniGamesPlayedRx.value;

                return Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: const BoxDecoration(
                            color: AppColors.pastelYellow,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const Text("🏆", style: TextStyle(fontSize: 34)),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "My Sticker & Trophy Box",
                                style: TextStyle(
                                  fontFamily: 'FredokaOne',
                                  fontSize: 19,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                "Collect stickers, avatars & badges as you learn and play!",
                                style: TextStyle(
                                  fontFamily: 'Nunito',
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _statPill("🎨", "$stickers", "Stickers", AppColors.pastelYellow),
                        _statPill("🎮", "$gamesPlayed", "Played", AppColors.pastelSky),
                        _statPill(
                          "🏅",
                          "${ProgressService.to.unlockedBadges.length}/${BadgesData.badges.length}",
                          "Badges",
                          AppColors.pastelMint,
                        ),
                      ],
                    ),
                  ],
                );
              }),
            ),
          ),
        ),

        // 4. Magical Sticker Book Banner
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
            child: GestureDetector(
              onTap: () {
                HapticUtil.light();
                AudioService.to.playTap();
                Get.toNamed(AppRoutes.stickerBook);
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: AppColors.roseGradient),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: AppColors.clayShadow,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: const Text("🎨", style: TextStyle(fontSize: 30)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Magical Sticker Book",
                            style: TextStyle(
                              fontFamily: 'FredokaOne',
                              fontSize: 17,
                              color: Colors.white,
                            ),
                          ),
                          Obx(() => Text(
                                "${StickerService.to.unlockedCount}/${StickerService.to.totalCount} stickers collected",
                                style: TextStyle(
                                  fontFamily: 'Nunito',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                  color: Colors.white.withValues(alpha: 0.92),
                                ),
                              )),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 28),
                  ],
                ),
              ),
            ),
          ),
        ),

        // 5. Free Kid Avatar Selector
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: Text(
              "Choose Your Avatar ✨",
              style: TextStyle(
                fontFamily: 'FredokaOne',
                fontSize: 20,
                color: Colors.white,
              ),
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: SizedBox(
            height: 128,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: _avatarShop.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, idx) {
                final item = _avatarShop[idx];
                return Obx(() {
                  final selected = ProgressService.to.selectedAvatarRx.value == item.emoji;
                  return GestureDetector(
                    onTap: () {
                      HapticUtil.light();
                      ProgressService.to.updateAvatar(item.emoji);
                      AudioService.to.playTap();
                    },
                    child: Container(
                      width: 102,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: selected
                            ? Border.all(color: AppColors.gold, width: 3)
                            : null,
                        boxShadow: AppColors.clayShadow,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(item.emoji, style: const TextStyle(fontSize: 34)),
                          const SizedBox(height: 6),
                          Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'FredokaOne',
                              fontSize: 11,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: selected ? AppColors.pastelMint : AppColors.pastelSky,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              selected ? "Selected" : "Choose",
                              style: TextStyle(
                                fontFamily: 'FredokaOne',
                                fontSize: 10,
                                color: selected ? AppColors.mint : AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                });
              },
            ),
          ),
        ),

        // 6. All Achievement Badges Grid
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 8),
            child: Text(
              "Trophy Badges 🏅",
              style: TextStyle(
                fontFamily: 'FredokaOne',
                fontSize: 20,
                color: Colors.white,
              ),
            ),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.05,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, idx) {
                final badge = BadgesData.badges[idx];
                return Obx(() {
                  final unlocked = ProgressService.to.unlockedBadges.contains(badge.id);
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: unlocked ? Colors.white : Colors.white.withValues(alpha: 0.82),
                      borderRadius: BorderRadius.circular(22),
                      border: unlocked
                          ? Border.all(color: Color(badge.colorHex), width: 2.5)
                          : null,
                      boxShadow: AppColors.clayShadow,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Opacity(
                          opacity: unlocked ? 1.0 : 0.35,
                          child: Text(badge.emoji, style: const TextStyle(fontSize: 38)),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          badge.name,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'FredokaOne',
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          badge.description,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                });
              },
              childCount: BadgesData.badges.length,
            ),
          ),
        ),

        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: AdBannerWidget(),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 110)),
      ],
    );
  }

  Widget _statPill(String emoji, String value, String label, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text("$emoji $value",
              style: const TextStyle(
                fontFamily: 'FredokaOne',
                fontSize: 15,
                color: AppColors.textPrimary,
              )),
          Text(label,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w800,
                fontSize: 11,
                color: AppColors.textSecondary,
              )),
        ],
      ),
    );
  }
}
