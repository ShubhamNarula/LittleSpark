import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_routes.dart';
import '../../services/force_update_service.dart';
import '../../services/profile_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    // Start fetching the remote config in parallel with splash animation
    final checkUpdateFuture = ForceUpdateService.getUpdateConfig();
    final delayFuture = Future.delayed(const Duration(milliseconds: 2500));

    final results = await Future.wait([checkUpdateFuture, delayFuture]);
    final config = results[0] as UpdateConfig;

    final isRequired = await ForceUpdateService.isUpdateRequired(config);

    if (isRequired) {
      Get.offAllNamed(AppRoutes.forceUpdate, arguments: config);
    } else {
      if (Get.isRegistered<ProfileService>() && !ProfileService.to.hasProfiles) {
        Get.offAllNamed(AppRoutes.profileSetup);
      } else {
        Get.offAllNamed(AppRoutes.interactiveWorksheets);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    const orbitEmojis = ['🎈', '🦋', '🌈', '⭐', '🎵', '🚀', '🎨', '📚'];

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFFFFF), Color(0xFFF0F4F8)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Orbiting emoji parade
              ...List.generate(orbitEmojis.length, (i) {
                final angle = (i / orbitEmojis.length) * 2 * pi;
                final radius = 135.0;
                final offsetX = cos(angle) * radius;
                final offsetY = sin(angle) * radius;

                return Positioned(
                  left: size.width / 2 + offsetX - 16,
                  top: size.height * 0.35 + offsetY - 16,
                  child: Text(
                    orbitEmojis[i],
                    style: const TextStyle(fontSize: 26),
                  )
                      .animate(delay: Duration(milliseconds: i * 150))
                      .fadeIn(duration: const Duration(milliseconds: 400))
                      .then()
                      .animate(onPlay: (c) => c.repeat())
                      .rotate(
                        duration: Duration(seconds: 10 + i),
                        begin: 0,
                        end: 1,
                      ),
                );
              }),

              // Main content column
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  
                  // Mascot Channel Logo
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.purplePrimary.withOpacity(0.2),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/icon/app_icon.png',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Text("⭐", style: TextStyle(fontSize: 80)),
                      ),
                    ),
                  )
                      .animate()
                      .scale(
                        begin: const Offset(0.3, 0.3),
                        end: const Offset(1.0, 1.0),
                        duration: 700.ms,
                        curve: Curves.elasticOut,
                      )
                      .then()
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .moveY(
                        begin: 0,
                        end: -6,
                        duration: 1400.ms,
                        curve: Curves.easeInOut,
                      ),
                  
                  const SizedBox(height: 20.0),
                  
                  // Main Title "LittleSpark"
                  Text(
                    "LittleSpark",
                    style: AppTextStyles.displayLarge.copyWith(
                      color: AppColors.purplePrimary,
                      fontSize: 44.0,
                      shadows: [
                        Shadow(
                          color: AppColors.purplePrimary.withOpacity(0.25),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 300.ms, duration: 500.ms)
                      .slideY(begin: 0.2, end: 0.0, duration: 500.ms),
                  
                  const SizedBox(height: 6.0),
                  
                  // Tagline "Learn • Play • Grow!"
                  Text(
                    "Learn • Play • Grow! 🌈",
                    style: AppTextStyles.bodyMediumBold.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 16.0,
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 600.ms, duration: 400.ms),
                  
                  const Spacer(),
                  
                  // Progress Indicator
                  const SizedBox(
                    width: 28.0,
                    height: 28.0,
                    child: CircularProgressIndicator(
                      strokeWidth: 3.0,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.purplePrimary),
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 800.ms, duration: 300.ms),
                  const SizedBox(height: 40.0),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
