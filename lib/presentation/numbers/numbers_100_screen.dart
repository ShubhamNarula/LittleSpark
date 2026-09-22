import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_routes.dart';
import '../../core/utils/haptic_util.dart';
import '../../data/datasources/numbers_100_data.dart';
import '../../services/audio_service.dart';
import '../../services/tts_service.dart';
import '../../services/progress_service.dart';

class Numbers100Screen extends StatefulWidget {
  const Numbers100Screen({Key? key}) : super(key: key);

  @override
  State<Numbers100Screen> createState() => _Numbers100ScreenState();
}

class _Numbers100ScreenState extends State<Numbers100Screen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _activeNumber = 1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
          "Numbers 1–100 🔢",
          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 20),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.purplePrimary,
          indicatorWeight: 3,
          labelColor: AppColors.purplePrimary,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: const [
            Tab(text: "1–100 Grid"),
            Tab(text: "Tens & Ones"),
            Tab(text: "Skip Count"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildNumbersGridTab(),
          _buildTensOnesTab(),
          _buildSkipCountTab(),
        ],
      ),
    );
  }

  Widget _buildNumbersGridTab() {
    final numbers = Numbers100Data.numbers;

    return Column(
      children: [
        // Active Number Preview Banner
        Container(
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.bgMid,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.warningOrange.withOpacity(0.4), width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.warningOrange.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    "$_activeNumber",
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.warningOrange),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      numbers[_activeNumber - 1].word,
                      style: AppTextStyles.displaySmall.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      numbers[_activeNumber - 1].funFact,
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary, fontSize: 12),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.volume_up_rounded, color: AppColors.gold, size: 28),
                onPressed: () {
                  HapticUtil.selection();
                  TtsService.to.speak("$_activeNumber. ${numbers[_activeNumber - 1].word}");
                  ProgressService.to.addXP(2);
                },
              ),
            ],
          ),
        ),

        // 100 Grid
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            physics: const BouncingScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1.1,
            ),
            itemCount: 100,
            itemBuilder: (context, index) {
              final val = index + 1;
              final isSelected = val == _activeNumber;

              return GestureDetector(
                onTap: () {
                  HapticUtil.selection();
                  setState(() => _activeNumber = val);
                  TtsService.to.speak("$val");
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.warningOrange : AppColors.bgMid,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? AppColors.warningOrange : AppColors.borderLight,
                      width: isSelected ? 2 : 1,
                    ),
                    boxShadow: const [
                      BoxShadow(color: Color(0x06000000), blurRadius: 4, offset: Offset(0, 2)),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      "$val",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTensOnesTab() {
    final tens = _activeNumber ~/ 10;
    final ones = _activeNumber % 10;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            "Number: $_activeNumber",
            style: AppTextStyles.displayMedium.copyWith(color: AppColors.purplePrimary, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.bgMid,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.purplePrimary.withOpacity(0.4), width: 1.5),
                    boxShadow: const [
                      BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 3)),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text("TENS (10s)", style: TextStyle(color: AppColors.purplePrimary, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Text("$tens", style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                      const SizedBox(height: 8),
                      Text("= ${tens * 10}", style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.bgMid,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.buttonGreen.withOpacity(0.4), width: 1.5),
                    boxShadow: const [
                      BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 3)),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text("ONES (1s)", style: TextStyle(color: Color(0xFF047857), fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Text("$ones", style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                      const SizedBox(height: 8),
                      Text("= $ones", style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: () {
              HapticUtil.selection();
              AudioService.to.playButtonTap();
              TtsService.to.speak("$_activeNumber is $tens tens and $ones ones!");
            },
            icon: const Icon(Icons.volume_up_rounded, color: Colors.white),
            label: const Text("Explain Tens and Ones 🗣️", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.purplePrimary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            ),
          ),
          const Spacer(),
          // Action button to early math
          OutlinedButton.icon(
            onPressed: () => Get.toNamed(AppRoutes.mathArena),
            icon: const Icon(Icons.calculate_rounded, color: AppColors.purplePrimary),
            label: const Text("Go to Math Arena ➕", style: TextStyle(color: AppColors.purplePrimary, fontWeight: FontWeight.bold)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.purplePrimary),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkipCountTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      children: [
        _buildSkipCountRow("Count by 2s 🐰", Numbers100Data.skipCountBy2, AppColors.coral),
        const SizedBox(height: 16),
        _buildSkipCountRow("Count by 5s 🖐️", Numbers100Data.skipCountBy5, AppColors.lavender),
        const SizedBox(height: 16),
        _buildSkipCountRow("Count by 10s 🚀", Numbers100Data.skipCountBy10, AppColors.buttonGreen),
      ],
    );
  }

  Widget _buildSkipCountRow(String title, List<int> sequence, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgMid,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: const [
          BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
              IconButton(
                icon: const Icon(Icons.volume_up_rounded, color: AppColors.gold),
                onPressed: () {
                  HapticUtil.selection();
                  TtsService.to.speak(sequence.join(', '));
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: sequence.map((num) {
              return Container(
                width: 48,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withOpacity(0.35)),
                ),
                child: Center(
                  child: Text(
                    "$num",
                    style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
