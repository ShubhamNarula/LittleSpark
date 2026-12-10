import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../shared/widgets/magical_living_background.dart';
import 'home_controller.dart';
import 'widgets/custom_bottom_nav_bar.dart';
import 'widgets/home_tab_view.dart';
import 'widgets/learn_tab_view.dart';
import 'widgets/games_tab_view.dart';
import 'widgets/rewards_tab_view.dart';
import 'widgets/profile_tab_view.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<HomeController>()) {
      Get.put(HomeController(), permanent: true);
    }

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: MagicalLivingBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // ── Main Tab Content ──────────────────────────────────
              Expanded(
                child: Obx(() {
                  final tab = controller.selectedTabIndex.value;
                  switch (tab) {
                    case 0:
                      return HomeTabView(controller: controller);
                    case 1:
                      return LearnTabView(controller: controller);
                    case 2:
                      return GamesTabView(controller: controller);
                    case 3:
                      return RewardsTabView(controller: controller);
                    case 4:
                      return ProfileTabView(controller: controller);
                    default:
                      return HomeTabView(controller: controller);
                  }
                }),
              ),

              // ── Modern 3D Soft-Clay Bottom Navigation Bar ─────────
              Obx(() => CustomBottomNavBar(
                    currentIndex: controller.selectedTabIndex.value,
                    onTap: (index) => controller.changeTab(index),
                  )),
              SizedBox(
                height: MediaQuery.of(context).padding.bottom > 0
                    ? MediaQuery.of(context).padding.bottom - 4.0
                    : 4.0,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
