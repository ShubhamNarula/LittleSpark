import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/haptic_util.dart';
import '../../services/audio_service.dart';
import '../../services/force_update_service.dart';

/// Rebuilt Splash & Welcome Screen matching Image 2:
/// "Learn With Fun!" with magical purple gradient, floating 3D boy & panda,
/// golden smiling star, fluffy clouds, and "Start Learning" button.
class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _floatAnimController;
  bool _hasNavigated = false;
  UpdateConfig? _updateConfig;

  @override
  void initState() {
    super.initState();

    _floatAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _initApp();
  }

  Future<void> _initApp() async {
    try {
      final config = await ForceUpdateService.getUpdateConfig();
      _updateConfig = config;
      if (mounted && !_hasNavigated) {
        final isRequired = await ForceUpdateService.isUpdateRequired(config);
        if (isRequired && mounted && !_hasNavigated) {
          _hasNavigated = true;
          Get.offAllNamed(AppRoutes.forceUpdate, arguments: config);
        }
      }
    } catch (_) {}
  }

  void _goToNextScreen() async {
    if (_hasNavigated) return;
    _hasNavigated = true;

    HapticUtil.medium();
    if (Get.isRegistered<AudioService>()) {
      AudioService.to.playTap();
    }

    if (_updateConfig != null) {
      final isRequired = await ForceUpdateService.isUpdateRequired(_updateConfig!);
      if (isRequired) {
        Get.offAllNamed(AppRoutes.forceUpdate, arguments: _updateConfig);
        return;
      }
    }

    Get.offAllNamed(AppRoutes.home);
  }

  @override
  void dispose() {
    _floatAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.magicalPurpleGradient,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.35, 0.70, 1.0],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // ── Floating Whimsical Doodles & Stars ─────────────────
              _buildBackgroundDoodles(size),

              // ── Top Smiling Star (Image 2 style) ───────────────────
              Positioned(
                top: 20.0,
                right: 24.0,
                child: AnimatedBuilder(
                  animation: _floatAnimController,
                  builder: (context, child) {
                    final offset = math.sin(_floatAnimController.value * math.pi) * 8.0;
                    return Transform.translate(
                      offset: Offset(0, offset),
                      child: Container(
                        padding: const EdgeInsets.all(10.0),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.gold.withValues(alpha: 0.4),
                              blurRadius: 20,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                        child: const Text("⭐", style: TextStyle(fontSize: 48.0)),
                      ),
                    );
                  },
                ),
              ),

              // ── Main Content Column ────────────────────────────────
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 36.0),

                  // ── Main Title: "Learn" + "With Fun!" ──────────────
                  Center(
                    child: Column(
                      children: [
                        const Text(
                          "Learn",
                          style: TextStyle(
                            fontFamily: 'FredokaOne',
                            fontSize: 46.0,
                            color: Colors.white,
                            letterSpacing: 1.0,
                            shadows: [
                              Shadow(
                                color: Color(0x33000000),
                                blurRadius: 12,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                        )
                            .animate()
                            .fadeIn(duration: 500.ms)
                            .slideY(begin: -0.2, end: 0.0),
                        const SizedBox(height: 2.0),
                        const Text(
                          "With Fun!",
                          style: TextStyle(
                            fontFamily: 'FredokaOne',
                            fontSize: 48.0,
                            color: AppColors.gold,
                            letterSpacing: 1.2,
                            shadows: [
                              Shadow(
                                color: Color(0x4D000000),
                                blurRadius: 14,
                                offset: Offset(0, 5),
                              ),
                            ],
                          ),
                        )
                            .animate()
                            .fadeIn(delay: 200.ms, duration: 500.ms)
                            .slideY(begin: 0.2, end: 0.0),
                      ],
                    ),
                  ),

                  // ── Central 3D Mascot Character & Clouds ───────────
                  Expanded(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Soft Background Clouds
                        Positioned(
                          bottom: 20.0,
                          left: 0,
                          right: 0,
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Text("☁️", style: TextStyle(fontSize: 68.0)),
                              Text("☁️", style: TextStyle(fontSize: 90.0)),
                              Text("☁️", style: TextStyle(fontSize: 72.0)),
                            ],
                          )
                              .animate()
                              .fadeIn(delay: 400.ms, duration: 600.ms),
                        ),

                        // Center Characters: Reading Boy & Friendly Panda
                        AnimatedBuilder(
                          animation: _floatAnimController,
                          builder: (context, child) {
                            final floatOffset =
                                math.sin(_floatAnimController.value * math.pi) * 10.0;
                            return Transform.translate(
                              offset: Offset(0, floatOffset),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20.0,
                                  vertical: 12.0,
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    // Cute Boy Reading Book
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text("👦", style: TextStyle(fontSize: 88.0)),
                                        SizedBox(height: 2),
                                        Text("📖", style: TextStyle(fontSize: 36.0)),
                                      ],
                                    ),
                                    SizedBox(width: 18.0),
                                    // Adorable Waving Panda
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text("🐼", style: TextStyle(fontSize: 82.0)),
                                        SizedBox(height: 4),
                                        Text("🎒", style: TextStyle(fontSize: 30.0)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),

                        // Floating Learning Blocks (A & 1)
                        Positioned(
                          top: 40.0,
                          right: 48.0,
                          child: Container(
                            padding: const EdgeInsets.all(8.0),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF472B6),
                              borderRadius: BorderRadius.circular(12.0),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 8,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Text(
                              "A",
                              style: TextStyle(
                                fontFamily: 'FredokaOne',
                                fontSize: 24.0,
                                color: Colors.white,
                              ),
                            ),
                          )
                              .animate(onPlay: (c) => c.repeat(reverse: true))
                              .moveY(begin: 0, end: -8, duration: 1800.ms),
                        ),

                        Positioned(
                          bottom: 90.0,
                          left: 48.0,
                          child: Container(
                            padding: const EdgeInsets.all(8.0),
                            decoration: BoxDecoration(
                              color: const Color(0xFF38BDF8),
                              borderRadius: BorderRadius.circular(12.0),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 8,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Text(
                              "1",
                              style: TextStyle(
                                fontFamily: 'FredokaOne',
                                fontSize: 24.0,
                                color: Colors.white,
                              ),
                            ),
                          )
                              .animate(onPlay: (c) => c.repeat(reverse: true))
                              .moveY(begin: 0, end: 8, duration: 2000.ms),
                        ),
                      ],
                    ),
                  ),

                  // ── Bottom "Start Learning" Pill Button ────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 36.0, vertical: 24.0),
                    child: ElevatedButton(
                      onPressed: _goToNextScreen,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6B47EB),
                        foregroundColor: Colors.white,
                        elevation: 8,
                        shadowColor: Colors.black38,
                        padding: const EdgeInsets.symmetric(vertical: 18.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28.0),
                          side: const BorderSide(
                            color: Color(0x4DFFFFFF),
                            width: 1.5,
                          ),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Start Learning",
                            style: TextStyle(
                              fontFamily: 'FredokaOne',
                              fontSize: 20.0,
                              letterSpacing: 0.5,
                            ),
                          ),
                          SizedBox(width: 8.0),
                          Icon(Icons.arrow_forward_rounded, size: 22.0),
                        ],
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 500.ms, duration: 400.ms)
                        .scale(begin: const Offset(0.92, 0.92), end: const Offset(1.0, 1.0)),
                  ),
                  const SizedBox(height: 12.0),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackgroundDoodles(Size size) {
    return const IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: 40.0,
            left: 30.0,
            child: Text("✨", style: TextStyle(fontSize: 22.0)),
          ),
          Positioned(
            top: 140.0,
            left: 20.0,
            child: Text("📖", style: TextStyle(fontSize: 28.0)),
          ),
          Positioned(
            top: 160.0,
            right: 32.0,
            child: Text("✏️", style: TextStyle(fontSize: 24.0)),
          ),
          Positioned(
            bottom: 180.0,
            right: 28.0,
            child: Text("🌟", style: TextStyle(fontSize: 26.0)),
          ),
          Positioned(
            bottom: 150.0,
            left: 28.0,
            child: Text("🎨", style: TextStyle(fontSize: 26.0)),
          ),
        ],
      ),
    );
  }
}
