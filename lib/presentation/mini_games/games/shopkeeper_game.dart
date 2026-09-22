import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../data/datasources/time_money_data.dart';
import '../../../services/audio_service.dart';
import '../../../services/tts_service.dart';
import '../../../services/progress_service.dart';

class ShopkeeperGame extends StatefulWidget {
  const ShopkeeperGame({Key? key}) : super(key: key);

  @override
  State<ShopkeeperGame> createState() => _ShopkeeperGameState();
}

class _ShopkeeperGameState extends State<ShopkeeperGame> {
  late ConfettiController _confetti;

  int _budget = 10;
  int _spent = 0;
  final List<ShopItem> _basket = [];

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    TtsService.to.speak("Welcome to the fruit stall! You have 10 rupees to spend.");
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _buy(ShopItem item) {
    if (_spent + item.priceInr <= _budget) {
      HapticUtil.selection();
      AudioService.to.playButtonTap();

      setState(() {
        _spent += item.priceInr;
        _basket.add(item);
      });

      TtsService.to.speak("${item.name} added! Spent $_spent of $_budget rupees.");

      if (_spent == _budget) {
        // Perfect budget match!
        HapticUtil.heavy();
        AudioService.to.playBadgeUnlock();
        _confetti.play();
        ProgressService.to.addStar();
        ProgressService.to.addXP(25);
        ProgressService.to.recordGameScore('shopkeeper', 50);

        Get.dialog(
          Dialog(
            backgroundColor: AppColors.bgMid,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("🛒✨", style: TextStyle(fontSize: 56)),
                  const SizedBox(height: 12),
                  Text(
                    "Smart Shopper! 🌟",
                    style: AppTextStyles.displaySmall.copyWith(color: AppColors.gold, fontSize: 22),
                  ),
                  const SizedBox(height: 8),
                  const Text("You spent exactly ₹10!", style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      Get.back();
                      setState(() {
                        _spent = 0;
                        _basket.clear();
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.buttonGreen,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                    ),
                    child: const Text("Shop Again 🔄", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ],
              ),
            ),
          ),
          barrierDismissible: false,
        );
      }
    } else {
      HapticUtil.medium();
      TtsService.to.speak("Not enough budget for that item!");
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = TimeMoneyData.shopItems;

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
          "Shopkeeper 🛒",
          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 20),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.textSecondary),
            onPressed: () {
              setState(() {
                _spent = 0;
                _basket.clear();
              });
            },
          ),
        ],
      ),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Budget bar
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.bgMid,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.gold.withOpacity(0.5)),
                      boxShadow: const [
                        BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Budget: ₹10", style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text("Spent: ₹$_spent / ₹$_budget", style: const TextStyle(color: AppColors.warningOrange, fontSize: 18, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Text("Basket: ${_basket.length} Items", style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 15)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  Expanded(
                    child: GridView.builder(
                      physics: const BouncingScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.1,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final canAfford = _spent + item.priceInr <= _budget;

                        return GestureDetector(
                          onTap: () => _buy(item),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.bgMid,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: canAfford ? AppColors.gold.withOpacity(0.5) : AppColors.borderLight,
                                width: 1.5,
                              ),
                              boxShadow: const [
                                BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(item.emoji, style: const TextStyle(fontSize: 40)),
                                const SizedBox(height: 6),
                                Text(item.name, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: canAfford ? AppColors.buttonGreen : AppColors.bgLight,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text("₹${item.priceInr}", style: TextStyle(color: canAfford ? Colors.white : AppColors.textMuted, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          ConfettiWidget(
            confettiController: _confetti,
            blastDirectionality: BlastDirectionality.explosive,
            colors: const [AppColors.gold, AppColors.coral, AppColors.buttonGreen],
          ),
        ],
      ),
    );
  }
}
