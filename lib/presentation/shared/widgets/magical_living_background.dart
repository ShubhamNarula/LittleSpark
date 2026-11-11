import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';

/// A lively, dreamy animated background designed to mesmerize children:
/// - Floating clouds drifting gently across the sky
/// - Twinkling, rotating gold & diamond stars
/// - Magic bubbles and sparkles drifting upwards
class MagicalLivingBackground extends StatelessWidget {
  final Widget? child;

  const MagicalLivingBackground({super.key, this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // ── 1. Magical purple sky gradient background ────────────────
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: AppColors.magicalPurpleGradient,
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.35, 0.70, 1.0],
              ),
            ),
          ),
        ),

        // ── 2. Atmospheric Animated Elements (Clouds, Stars, Bubbles) ─
        Positioned.fill(
          child: IgnorePointer(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final height = constraints.maxHeight;

                return Stack(
                  children: [
                    // Drifting Soft Clouds (Top layer)
                    _buildFloatingCloud(
                      startX: -80,
                      endX: width + 80,
                      y: height * 0.05,
                      size: 90,
                      opacity: 0.16,
                      durationSec: 28,
                    ),
                    _buildFloatingCloud(
                      startX: width + 50,
                      endX: -90,
                      y: height * 0.18,
                      size: 110,
                      opacity: 0.12,
                      durationSec: 36,
                    ),
                    _buildFloatingCloud(
                      startX: -60,
                      endX: width + 60,
                      y: height * 0.75,
                      size: 130,
                      opacity: 0.10,
                      durationSec: 32,
                    ),

                    // Twinkling Rotating Stars
                    _buildTwinklingStar(
                      left: width * 0.12,
                      top: height * 0.08,
                      emoji: '✨',
                      size: 18,
                      delayMs: 200,
                    ),
                    _buildTwinklingStar(
                      left: width * 0.85,
                      top: height * 0.06,
                      emoji: '⭐',
                      size: 20,
                      delayMs: 600,
                    ),
                    _buildTwinklingStar(
                      left: width * 0.78,
                      top: height * 0.22,
                      emoji: '✨',
                      size: 16,
                      delayMs: 400,
                    ),
                    _buildTwinklingStar(
                      left: width * 0.08,
                      top: height * 0.38,
                      emoji: '💫',
                      size: 22,
                      delayMs: 800,
                    ),
                    _buildTwinklingStar(
                      left: width * 0.90,
                      top: height * 0.55,
                      emoji: '🌟',
                      size: 20,
                      delayMs: 300,
                    ),
                    _buildTwinklingStar(
                      left: width * 0.15,
                      top: height * 0.70,
                      emoji: '✨',
                      size: 16,
                      delayMs: 900,
                    ),
                    _buildTwinklingStar(
                      left: width * 0.82,
                      top: height * 0.82,
                      emoji: '⭐',
                      size: 18,
                      delayMs: 500,
                    ),

                    // Floating Magic Fairy Dust Bubbles (Drifting upwards in pure theme white/lavender)
                    _buildFloatingBubble(
                      x: width * 0.20,
                      startY: height + 20,
                      endY: -40,
                      size: 10,
                      color: Colors.white,
                      durationSec: 11,
                      delayMs: 0,
                    ),
                    _buildFloatingBubble(
                      x: width * 0.45,
                      startY: height + 20,
                      endY: -40,
                      size: 14,
                      color: const Color(0xFFC7B5FB),
                      durationSec: 14,
                      delayMs: 2000,
                    ),
                    _buildFloatingBubble(
                      x: width * 0.72,
                      startY: height + 20,
                      endY: -40,
                      size: 8,
                      color: Colors.white,
                      durationSec: 12,
                      delayMs: 4000,
                    ),
                    _buildFloatingBubble(
                      x: width * 0.88,
                      startY: height + 20,
                      endY: -40,
                      size: 12,
                      color: const Color(0xFFBCA7FB),
                      durationSec: 16,
                      delayMs: 1000,
                    ),
                    _buildFloatingBubble(
                      x: width * 0.06,
                      startY: height + 20,
                      endY: -40,
                      size: 9,
                      color: Colors.white,
                      durationSec: 13,
                      delayMs: 3500,
                    ),
                  ],
                );
              },
            ),
          ),
        ),

        // ── 3. Foreground Child Content ──────────────────────────────
        if (child != null) child!,
      ],
    );
  }

  // Floating horizontal cloud helper
  Widget _buildFloatingCloud({
    required double startX,
    required double endX,
    required double y,
    required double size,
    required double opacity,
    required int durationSec,
  }) {
    return Positioned(
      top: y,
      left: startX,
      child: Opacity(
        opacity: opacity,
        child: Text(
          "☁️",
          style: TextStyle(fontSize: size),
        ),
      )
          .animate(onPlay: (c) => c.repeat())
          .moveX(
            begin: 0,
            end: endX - startX,
            duration: Duration(seconds: durationSec),
            curve: Curves.linear,
          ),
    );
  }

  // Twinkling, spinning star helper
  Widget _buildTwinklingStar({
    required double left,
    required double top,
    required String emoji,
    required double size,
    required int delayMs,
  }) {
    return Positioned(
      left: left,
      top: top,
      child: Text(
        emoji,
        style: TextStyle(fontSize: size),
      )
          .animate(
            delay: Duration(milliseconds: delayMs),
            onPlay: (c) => c.repeat(reverse: true),
          )
          .scale(
            begin: const Offset(0.7, 0.7),
            end: const Offset(1.35, 1.35),
            duration: 1600.ms,
            curve: Curves.easeInOut,
          )
          .rotate(
            begin: -0.05,
            end: 0.1,
            duration: 2200.ms,
            curve: Curves.easeInOut,
          ),
    );
  }

  // Floating magic fairy dust bubble helper
  Widget _buildFloatingBubble({
    required double x,
    required double startY,
    required double endY,
    required double size,
    required Color color,
    required int durationSec,
    required int delayMs,
  }) {
    return Positioned(
      left: x,
      top: startY,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withOpacity(0.35),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.5),
              blurRadius: 6,
              spreadRadius: 1,
            ),
          ],
        ),
      )
          .animate(
            delay: Duration(milliseconds: delayMs),
            onPlay: (c) => c.repeat(),
          )
          .moveY(
            begin: 0,
            end: endY - startY,
            duration: Duration(seconds: durationSec),
            curve: Curves.linear,
          )
          .moveX(
            begin: 0,
            end: (x.toInt() % 2 == 0 ? 15.0 : -15.0),
            duration: (durationSec ~/ 2).seconds,
            curve: Curves.easeInOut,
          ),
    );
  }
}
