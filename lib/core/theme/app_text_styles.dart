import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  // Display Text Styles (FredokaOne)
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
    fontWeight: FontWeight.w800, // ExtraBold
    letterSpacing: 0.2,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyLargeBold = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 18.0,
    fontWeight: FontWeight.w700, // Bold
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

  static const TextStyle titleMedium = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 16.0,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyMediumBold = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 15.0,
    fontWeight: FontWeight.w700, // Bold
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

  // Minimum font size is 14sp as requested
  static const TextStyle bodySmallBold = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 14.0,
    fontWeight: FontWeight.w700, // Bold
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

  // White variants for colored banners, chips & buttons
  static const TextStyle whiteBodyLargeBold = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 18.0,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
    color: Colors.white,
  );

  static const TextStyle whiteBodyMediumBold = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 15.0,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
    color: Colors.white,
  );

  static const TextStyle whiteBodySmallBold = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 14.0,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
    color: Colors.white,
  );
}
