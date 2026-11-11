import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  // ── New Light Soft-Clay Text Styles ─────────────────────────────
  static const TextStyle headingLarge = TextStyle(
    fontFamily: 'FredokaOne',
    fontSize: 26.0,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
  );

  static const TextStyle headingMedium = TextStyle(
    fontFamily: 'FredokaOne',
    fontSize: 20.0,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
  );

  static const TextStyle headingSmall = TextStyle(
    fontFamily: 'FredokaOne',
    fontSize: 17.0,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
  );

  static const TextStyle subtitle = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 14.0,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 12.0,
    fontWeight: FontWeight.w700,
    color: AppColors.textMuted,
  );

  // ── Backward Compatible Display Text Styles (FredokaOne) ────────
  static const TextStyle displayLarge = TextStyle(
    fontFamily: 'FredokaOne',
    fontSize: 52.0,
    fontWeight: FontWeight.normal,
    letterSpacing: 0.5,
    color: AppColors.textPrimary,
  );

  static const TextStyle displayMedium = TextStyle(
    fontFamily: 'FredokaOne',
    fontSize: 38.0,
    fontWeight: FontWeight.normal,
    letterSpacing: 0.5,
    color: AppColors.textPrimary,
  );

  static const TextStyle displaySmall = TextStyle(
    fontFamily: 'FredokaOne',
    fontSize: 28.0,
    fontWeight: FontWeight.normal,
    letterSpacing: 0.5,
    color: AppColors.textPrimary,
  );

  static const TextStyle displayButton = TextStyle(
    fontFamily: 'FredokaOne',
    fontSize: 20.0,
    fontWeight: FontWeight.normal,
    letterSpacing: 0.5,
    color: Colors.white,
  );

  // Body and Label Text Styles (Nunito)
  static const TextStyle bodyExtraLarge = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 22.0,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.2,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyLargeBold = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 18.0,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 18.0,
    fontWeight: FontWeight.normal,
    letterSpacing: 0.2,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyMediumBold = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 15.0,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 15.0,
    fontWeight: FontWeight.normal,
    letterSpacing: 0.2,
    color: AppColors.textSecondary,
  );

  static const TextStyle bodySmallBold = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 14.0,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 14.0,
    fontWeight: FontWeight.normal,
    letterSpacing: 0.2,
    color: AppColors.textSecondary,
  );
}
