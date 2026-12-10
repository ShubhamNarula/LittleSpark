import 'package:flutter/material.dart';

class AppColors {
  // ── Joyful Montessori Toybox Theme ───────────────────────────────
  static const Color primary = Color(0xFF6B47EB);
  static const Color primaryDark = Color(0xFF4F2FD1);
  static const Color primaryLight = Color(0xFFEDE7FE);
  static const Color primarySubtle = Color(0xFFF6F3FF);

  static const Color scaffoldBg = Color(0xFFF7F5FF);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color cardBorder = Color(0xFFE9E4FF);

  // ── Sky-to-Meadow Toybox Canvas Gradients ────────────────────────
  static const Color gradientTop = Color(0xFF5A36E8);
  static const Color gradientMid = Color(0xFF7552F2);
  static const Color gradientBottom = Color(0xFF9678FA);
  static const Color gradientSoft = Color(0xFFC7B5FB);

  static const List<Color> magicalPurpleGradient = [
    Color(0xFF5833E6),
    Color(0xFF7350F2),
    Color(0xFF8F70FA),
    Color(0xFFB59EFD),
  ];

  static const List<Color> appBackgroundGradient = [
    Color(0xFF5833E6),
    Color(0xFF6F4CEB),
    Color(0xFF8D6DF7),
  ];

  static const List<Color> softPurpleGradient = [
    Color(0xFF6B47EB),
    Color(0xFF8B6BF6),
    Color(0xFFBCA7FB),
  ];

  // Text Colors (WCAG Readable)
  static const Color textPrimary = Color(0xFF1E1B4B);
  static const Color textSecondary = Color(0xFF5B6170);
  static const Color textMuted = Color(0xFF8E95A5);

  // Distinct Montessori Soft Pastel Backgrounds (No monochrome!)
  static const Color pastelMint = Color(0xFFD1FAE5);
  static const Color pastelPeach = Color(0xFFFFEDD5);
  static const Color pastelSky = Color(0xFFE0F2FE);
  static const Color pastelLavender = Color(0xFFEDE9FE);
  static const Color pastelYellow = Color(0xFFFEF3C7);
  static const Color pastelRose = Color(0xFFFCE7F3);

  // Distinct Vibrant Accents
  static const Color mintAccent = Color(0xFF059669);
  static const Color peachAccent = Color(0xFFEA580C);
  static const Color skyAccent = Color(0xFF0284C7);
  static const Color yellowAccent = Color(0xFFD97706);
  static const Color roseAccent = Color(0xFFDB2777);
  static const Color purpleAccent = Color(0xFF6B47EB);

  // ── High-Contrast Arcade Surfaces (fixes purple-on-purple clash) ─
  static const Color bgDark = Color(0xFF1A1442);
  static const Color bgMid = Color(0xFF2B2262);

  static const Color gold = Color(0xFFFFD13B);
  static const Color goldAccent = Color(0xFFFFE347);
  static const Color goldLight = Color(0xFFFFF7D6);
  static const Color coral = Color(0xFFFF6B6B);
  static const Color mint = Color(0xFF10B981);
  static const Color lavender = Color(0xFFA78BFA);
  static const Color skyBlue = Color(0xFF38BDF8);
  static const Color successGreen = Color(0xFF22C55E);
  static const Color warningOrange = Color(0xFFF59E0B);

  // Opacity variants
  static const Color white10 = Color(0x1AFFFFFF);
  static const Color white20 = Color(0x33FFFFFF);
  static const Color white30 = Color(0x4DFFFFFF);
  static const Color white40 = Color(0x66FFFFFF);
  static const Color white60 = Color(0x99FFFFFF);
  static const Color white70 = Color(0xB3FFFFFF);
  static const Color white80 = Color(0xCCFFFFFF);

  // Soft 3D Clay / Toy Shadows
  static const List<BoxShadow> clayShadow = [
    BoxShadow(
      color: Color(0x1A4F2FD1),
      blurRadius: 18,
      offset: Offset(0, 7),
    ),
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> softShadow = [
    BoxShadow(
      color: Color(0x0F000000),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  // Joyful Distinct Color Gradients per Subject/World
  static const List<Color> purpleGradient = [Color(0xFF7C3AED), Color(0xFFEC4899)];
  static const List<Color> mintGradient = [Color(0xFF10B981), Color(0xFF059669)];
  static const List<Color> peachGradient = [Color(0xFFF97316), Color(0xFFFB923C)];
  static const List<Color> skyGradient = [Color(0xFF0EA5E9), Color(0xFF3B82F6)];
  static const List<Color> goldGradient = [Color(0xFFF59E0B), Color(0xFFEAB308)];
  static const List<Color> roseGradient = [Color(0xFFEC4899), Color(0xFFF43F5E)];

  // Subject Module Gradients (Vibrant & Kid-Friendly)
  static const List<Color> alphabetGradient = [Color(0xFFEC4899), Color(0xFF8B5CF6)];
  static const List<Color> numbersGradient = [Color(0xFF3B82F6), Color(0xFF06B6D4)];
  static const List<Color> colorsShapesGradient = [Color(0xFFF97316), Color(0xFFEC4899)];
  static const List<Color> animalsGradient = [Color(0xFF10B981), Color(0xFF0D9488)];
  static const List<Color> fruitsVeggiesGradient = [Color(0xFFEF4444), Color(0xFFF59E0B)];
  static const List<Color> voiceGradient = [Color(0xFF8B5CF6), Color(0xFF6366F1)];
  static const List<Color> rewardsGradient = [Color(0xFFF59E0B), Color(0xFFEA580C)];
  static const List<Color> miniGamesGradient = [Color(0xFF6366F1), Color(0xFF06B6D4)];
  static const List<Color> rhymesGradient = [Color(0xFFD946EF), Color(0xFFEC4899)];
  static const List<Color> adventureGradient = [Color(0xFF6B47EB), Color(0xFF3B82F6)];
  static const List<Color> musicGradient = [Color(0xFFEC4899), Color(0xFFF59E0B)];
  static const List<Color> habitsGradient = [Color(0xFF10B981), Color(0xFF3B82F6)];
  static const List<Color> hindiGradient = [Color(0xFFF97316), Color(0xFFEF4444)];
}
