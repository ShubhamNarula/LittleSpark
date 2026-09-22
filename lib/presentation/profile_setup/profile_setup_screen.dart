import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_routes.dart';
import '../../core/utils/haptic_util.dart';
import '../../services/profile_service.dart';
import '../../services/audio_service.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({Key? key}) : super(key: key);

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final TextEditingController _nameController = TextEditingController(text: 'Explorer');
  int _selectedAge = 4;
  String _selectedAvatar = '🧑‍🚀';

  final List<String> _avatars = [
    '🧑‍🚀', '🦁', '🦄', '🐼', '🦊',
    '🦖', '🤖', '🧚‍♀️', '🦸', '🐨',
    '🐶', '🐱', '🐬', '🦉', '🐯',
  ];

  final List<int> _ages = [2, 3, 4, 5, 6, 7, 8];

  Future<void> _handleStart() async {
    HapticUtil.medium();
    AudioService.to.playButtonTap();

    final name = _nameController.text.trim().isEmpty ? 'Explorer' : _nameController.text.trim();
    await ProfileService.to.createProfile(
      name: name,
      age: _selectedAge,
      avatar: _selectedAvatar,
    );

    AudioService.to.playStar();
    Get.offAllNamed(AppRoutes.mainNav);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (Navigator.canPop(context))
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
                    onPressed: () => Get.back(),
                  ),
                ),
              const SizedBox(height: 8),
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.lavender.withOpacity(0.15),
                    border: Border.all(color: AppColors.lavender, width: 2),
                  ),
                  child: Center(
                    child: Text(_selectedAvatar, style: const TextStyle(fontSize: 48)),
                  ),
                ),
              ).animate().scale(duration: 400.ms, curve: Curves.elasticOut),
              const SizedBox(height: 16),
              Text(
                "Welcome to LittleSpark! ✨",
                textAlign: TextAlign.center,
                style: AppTextStyles.displayMedium.copyWith(color: AppColors.gold, fontSize: 26),
              ),
              const SizedBox(height: 6),
              Text(
                "Create your learning profile to start the adventure!",
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
              ),
              const SizedBox(height: 28),

              // Choose Avatar
              Text(
                "1. Choose Your Character",
                style: AppTextStyles.titleMedium.copyWith(color: AppColors.lavender),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 72,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _avatars.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final avatar = _avatars[index];
                    final isSelected = avatar == _selectedAvatar;
                    return GestureDetector(
                      onTap: () {
                        HapticUtil.selection();
                        setState(() => _selectedAvatar = avatar);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected ? AppColors.lavender.withOpacity(0.3) : AppColors.bgMid,
                          border: Border.all(
                            color: isSelected ? AppColors.gold : Colors.white24,
                            width: isSelected ? 3 : 1.5,
                          ),
                        ),
                        child: Center(
                          child: Text(avatar, style: const TextStyle(fontSize: 32)),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 28),

              // Name Input
              Text(
                "2. What's Your Name?",
                style: AppTextStyles.titleMedium.copyWith(color: AppColors.lavender),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _nameController,
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.bgMid,
                  hintText: 'Enter your name',
                  hintStyle: const TextStyle(color: Colors.white38),
                  prefixIcon: const Icon(Icons.star_rounded, color: AppColors.gold),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: Colors.white24),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: AppColors.lavender, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Age Selection
              Text(
                "3. How Old Are You?",
                style: AppTextStyles.titleMedium.copyWith(color: AppColors.lavender),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: _ages.map((age) {
                  final isSelected = age == _selectedAge;
                  return GestureDetector(
                    onTap: () {
                      HapticUtil.selection();
                      setState(() => _selectedAge = age);
                    },
                    child: Container(
                      width: 58,
                      height: 52,
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.purplePrimary : AppColors.bgMid,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? AppColors.gold : Colors.white24,
                          width: isSelected ? 2.5 : 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppColors.purplePrimary.withOpacity(0.4),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                )
                              ]
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          "$age",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : Colors.white70,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 36),

              // Start Button
              ElevatedButton(
                onPressed: _handleStart,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonGreen,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  elevation: 6,
                  shadowColor: AppColors.buttonGreen.withOpacity(0.5),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Start Learning!", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(width: 8),
                    const Text("🚀", style: TextStyle(fontSize: 22)),
                  ],
                ),
              ).animate().shimmer(duration: 2000.ms, delay: 1000.ms),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
