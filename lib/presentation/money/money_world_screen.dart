import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/haptic_util.dart';
import '../../data/datasources/time_money_data.dart';
import '../../services/audio_service.dart';
import '../../services/tts_service.dart';
import '../../services/progress_service.dart';

class MoneyWorldScreen extends StatefulWidget {
  const MoneyWorldScreen({Key? key}) : super(key: key);

  @override
  State<MoneyWorldScreen> createState() => _MoneyWorldScreenState();
}

class _MoneyWorldScreenState extends State<MoneyWorldScreen> {
  int _wallet = 10;
  final List<ShopItem> _cart = [];

  void _buyItem(ShopItem item) {
    if (_wallet >= item.priceInr) {
      HapticUtil.heavy();
      AudioService.to.playButtonTap();
      setState(() {
        _wallet -= item.priceInr;
        _cart.add(item);
      });
      TtsService.to.speak("Bought ${item.name} for ${item.priceInr} rupees! You have $_wallet rupees left.");
      ProgressService.to.addCoins(5);
      ProgressService.to.addXP(10);
    } else {
      HapticUtil.medium();
      TtsService.to.speak("You need ${item.priceInr} rupees, but only have $_wallet rupees!");
    }
  }

  void _resetShop() {
    HapticUtil.selection();
    setState(() {
      _wallet = 10;
      _cart.clear();
    });
    TtsService.to.speak("Shopkeeper reset! You have 10 rupees to spend.");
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
          "Money World (INR) 🪙",
          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 20),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.textSecondary),
            onPressed: _resetShop,
            tooltip: 'Reset Wallet',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Wallet Status Card
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFD97706), Color(0xFFB45309)],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFD97706).withOpacity(0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("My Educational Wallet", style: TextStyle(color: Colors.white70, fontSize: 13)),
                      const SizedBox(height: 4),
                      Text("₹$_wallet Remaining", style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Text("🛒", style: TextStyle(fontSize: 20)),
                        const SizedBox(width: 6),
                        Text("${_cart.length} Items", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Shopkeeper Stall 🍎", style: AppTextStyles.titleMedium.copyWith(color: AppColors.textPrimary)),
                  Text("Tap an item to buy", style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Shopkeeper Items Grid
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                physics: const BouncingScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.15,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final canAfford = _wallet >= item.priceInr;

                  return GestureDetector(
                    onTap: () => _buyItem(item),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.bgMid,
                        borderRadius: BorderRadius.circular(22),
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
                          Text(item.emoji, style: const TextStyle(fontSize: 36)),
                          const SizedBox(height: 6),
                          Text(
                            item.name,
                            style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 14),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: canAfford ? AppColors.buttonGreen : AppColors.bgLight,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              "₹${item.priceInr}",
                              style: TextStyle(
                                color: canAfford ? Colors.white : AppColors.textMuted,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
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
    );
  }
}
