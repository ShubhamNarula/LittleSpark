import 'package:flutter/material.dart';

class AppColors {
  // ── Modern 3D Soft-Clay Kids Theme (New Design) ─────────────────
  static const Color primary = Color(0xFF6B47EB);
  static const Color primaryDark = Color(0xFF5331D4);
  static const Color primaryLight = Color(0xFFEDE7FE);
  static const Color primarySubtle = Color(0xFFF5F2FE);

  static const Color scaffoldBg = Color(0xFF5532D9);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color cardBorder = Color(0xFFEDE9FE);

  // ── Signature Image 2 Magical Purple Gradient Theme ──────────────
  static const Color gradientTop = Color(0xFF5532D9);
  static const Color gradientMid = Color(0xFF704BE9);
  static const Color gradientBottom = Color(0xFF8F6CF6);
  static const Color gradientSoft = Color(0xFFC7B5FB);

  static const List<Color> magicalPurpleGradient = [
    Color(0xFF5532D9),
    Color(0xFF704BE9),
    Color(0xFF8F6CF6),
    Color(0xFFBCA7FB),
  ];

  static const List<Color> appBackgroundGradient = [
    Color(0xFF5532D9),
    Color(0xFF6E47E8),
    Color(0xFF8E6AF6),
  ];

  static const List<Color> softPurpleGradient = [
    Color(0xFF6B47EB),
    Color(0xFF8B6BF6),
    Color(0xFFBCA7FB),
  ];

  // Text Colors
  static const Color textPrimary = Color(0xFF1E1B4B);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textMuted = Color(0xFF9CA3AF);

  // Soft Pastel Card Backgrounds - All unified to magical purple theme
  static const Color pastelMint = Color(0xFFEDE7FE);
  static const Color pastelPeach = Color(0xFFEDE7FE);
  static const Color pastelSky = Color(0xFFEDE7FE);
  static const Color pastelLavender = Color(0xFFEDE7FE);
  static const Color pastelYellow = Color(0xFFEDE7FE);
  static const Color pastelRose = Color(0xFFEDE7FE);

  // Accent Colors - All unified to magical purple theme
  static const Color mintAccent = Color(0xFF6B47EB);
  static const Color peachAccent = Color(0xFF6B47EB);
  static const Color skyAccent = Color(0xFF6B47EB);
  static const Color yellowAccent = Color(0xFF6B47EB);
  static const Color roseAccent = Color(0xFF6B47EB);
  static const Color purpleAccent = Color(0xFF6B47EB);

  // ── Backward Compatible Aliases (Unified to Magical Purple Theme) ───────
  static const Color bgDark = Color(0xFF5532D9);
  static const Color bgMid = Color(0xFF704BE9);

  static const Color gold = Color(0xFFFFD13B);
  static const Color goldAccent = Color(0xFFFFE347);
  static const Color goldLight = Color(0xFFFFF7D6);
  static const Color coral = Color(0xFF8B5CF6);
  static const Color mint = Color(0xFF704BE9);
  static const Color lavender = Color(0xFF8B5CF6);
  static const Color skyBlue = Color(0xFF704BE9);
  static const Color successGreen = Color(0xFF8B5CF6);
  static const Color warningOrange = Color(0xFF704BE9);

  // Opacity variants
  static const Color white10 = Color(0x1AFFFFFF);
  static const Color white20 = Color(0x33FFFFFF);
  static const Color white30 = Color(0x4DFFFFFF);
  static const Color white40 = Color(0x66FFFFFF);
  static const Color white60 = Color(0x99FFFFFF);
  static const Color white70 = Color(0xB3FFFFFF);
  static const Color white80 = Color(0xCCFFFFFF);

  // Soft Neumorphic / Clay Shadows
  static const List<BoxShadow> clayShadow = [
    BoxShadow(
      color: Color(0x127C5CFC),
      blurRadius: 18,
      offset: Offset(0, 8),
    ),
    BoxShadow(
      color: Color(0x06000000),
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> softShadow = [
    BoxShadow(
      color: Color(0x0C000000),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  // Gradients - 100% Unified to Magical Purple Gradient Theme!
  static const List<Color> purpleGradient = magicalPurpleGradient;
  static const List<Color> mintGradient = [Color(0xFF6B47EB), Color(0xFF8B6BF6)];
  static const List<Color> peachGradient = [Color(0xFF704BE9), Color(0xFF9065FD)];
  static const List<Color> skyGradient = [Color(0xFF5532D9), Color(0xFF704BE9)];
  static const List<Color> goldGradient = [Color(0xFF704BE9), Color(0xFF8F6CF6)];
  static const List<Color> roseGradient = [Color(0xFF6B47EB), Color(0xFF8F6CF6)];

  // Module Gradients - 100% Unified to Magical Purple Gradient Theme!
  static const List<Color> alphabetGradient = magicalPurpleGradient;
  static const List<Color> numbersGradient = magicalPurpleGradient;
  static const List<Color> colorsShapesGradient = magicalPurpleGradient;
  static const List<Color> animalsGradient = magicalPurpleGradient;
  static const List<Color> fruitsVeggiesGradient = magicalPurpleGradient;
  static const List<Color> voiceGradient = magicalPurpleGradient;
  static const List<Color> rewardsGradient = magicalPurpleGradient;
  static const List<Color> miniGamesGradient = magicalPurpleGradient;
  static const List<Color> rhymesGradient = magicalPurpleGradient;
  static const List<Color> adventureGradient = magicalPurpleGradient;
}
