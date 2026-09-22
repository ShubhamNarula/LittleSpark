import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_routes.dart';
import '../../core/utils/haptic_util.dart';
import '../../data/datasources/phonics_academy_data.dart';
import '../../services/audio_service.dart';
import '../../services/tts_service.dart';
import '../../services/progress_service.dart';

class PhonicsAcademyScreen extends StatefulWidget {
  const PhonicsAcademyScreen({Key? key}) : super(key: key);

  @override
  State<PhonicsAcademyScreen> createState() => _PhonicsAcademyScreenState();
}

class _PhonicsAcademyScreenState extends State<PhonicsAcademyScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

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
          "Phonics Academy 🗣️",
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
            Tab(text: "Word Families"),
            Tab(text: "CVC Words"),
            Tab(text: "Rhyming Pairs"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildWordFamiliesTab(),
          _buildCvcWordsTab(),
          _buildRhymingTab(),
        ],
      ),
    );
  }

  Widget _buildWordFamiliesTab() {
    final families = PhonicsAcademyData.wordFamilies.entries.toList();

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      itemCount: families.length,
      itemBuilder: (context, index) {
        final entry = families[index];
        final familyName = entry.key;
        final words = entry.value;

        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.bgMid,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.lavender.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.lavender.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "$familyName Family",
                      style: const TextStyle(color: AppColors.lavender, fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.volume_up_rounded, color: AppColors.gold),
                    onPressed: () {
                      HapticUtil.selection();
                      TtsService.to.speak("Words in $familyName: ${words.join(', ')}");
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: words.map((w) {
                  return GestureDetector(
                    onTap: () {
                      HapticUtil.selection();
                      TtsService.to.speak(w);
                      ProgressService.to.addXP(5);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.purplePrimary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.purplePrimary.withOpacity(0.35)),
                      ),
                      child: Text(
                        w,
                        style: const TextStyle(color: AppColors.purplePrimary, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ).animate(delay: Duration(milliseconds: 40 * index)).fadeIn();
      },
    );
  }

  Widget _buildCvcWordsTab() {
    final cvcList = PhonicsAcademyData.cvcWords;

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.05,
      ),
      itemCount: cvcList.length,
      itemBuilder: (context, index) {
        final item = cvcList[index];

        return GestureDetector(
          onTap: () {
            HapticUtil.selection();
            AudioService.to.playButtonTap();
            TtsService.to.speak(item.word);
            ProgressService.to.addXP(5);
          },
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.bgMid,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.borderLight),
              boxShadow: const [
                BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 3)),
              ],
            ),
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(item.emoji, style: const TextStyle(fontSize: 40)),
                const SizedBox(height: 8),
                Text(
                  item.word,
                  style: AppTextStyles.displaySmall.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.warningOrange.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    "Vowel: ${item.vowel}",
                    style: const TextStyle(color: AppColors.warningOrange, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ).animate(delay: Duration(milliseconds: 30 * index)).scale();
      },
    );
  }

  Widget _buildRhymingTab() {
    final pairs = PhonicsAcademyData.rhymingPairs;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      itemCount: pairs.length,
      itemBuilder: (context, index) {
        final pair = pairs[index];

        return GestureDetector(
          onTap: () {
            HapticUtil.selection();
            TtsService.to.speak("${pair['word1']} rhymes with ${pair['word2']}");
            ProgressService.to.addXP(5);
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.bgMid,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderLight),
              boxShadow: const [
                BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text(pair['emoji1'] as String, style: const TextStyle(fontSize: 36)),
                    const SizedBox(height: 4),
                    Text(pair['word1'] as String, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.buttonGreen.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text("rhymes with 🎵", style: TextStyle(color: Color(0xFF047857), fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                Column(
                  children: [
                    Text(pair['emoji2'] as String, style: const TextStyle(fontSize: 36)),
                    const SizedBox(height: 4),
                    Text(pair['word2'] as String, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
                  ],
                ),
              ],
            ),
          ),
        ).animate(delay: Duration(milliseconds: 30 * index)).fadeIn();
      },
    );
  }
}
