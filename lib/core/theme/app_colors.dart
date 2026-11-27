import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary palette
  static const Color textPrimaryLight = Color(0xFF17201D);
  static const Color textPrimaryDark = Color(0xFFEAEAEA);

  static const Color textSecondaryLight = Color(0xFF6E7772);
  static const Color textSecondaryDark = Color(0xFFA0A0A0);

  static const Color bgHomeLight = Color(0xFFFFFFFF);
  static const Color bgHomeDark = Color(0xFF121212);

  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1E1E1E);

  static const Color surfaceAltLight = Color(0xFFF4F3F1);
  static const Color surfaceAltDark = Color(0xFF2A2A2A);

  static const Color outlineWarmLight = Color(0xFFDADFD7);
  static const Color outlineWarmDark = Color(0xFF3A3A3A);

  // Accents
  static const Color accentGreen = Color(0xFF3F8A63);
  static const Color accentGreenLight = Color(0xFFDCE8D8);
  static const Color accentOrange = Color(0xFFFF6B4A);
  static const Color accentRed = Color(0xFFEF5B67);
  static const Color accentBlue = Color(0xFF4E91D9);
  static const Color accentCarbs = Color(0xFFE8A23A);
  static const Color accentStreakLight = Color(0xFFD98835);
  static const Color accentStreakDark = Color(0xFFFF9800);

  // Water tokens
  static const Color waterPrimaryLight = Color(0xFF1D6EF7);
  static const Color waterPrimaryDark = Color(0xFF5B9EFF);
  static const Color waterPrimaryLightBg = Color(0xFFE8F1FF);
  static const Color waterPrimaryDarkBg = Color(0xFF1C2D4A);

  // Sleep tokens
  static const Color sleepPrimaryLight = Color(0xFF4E91D9);
  static const Color sleepPrimaryDark = Color(0xFF60A5FA);

  // Macros
  static const Color proteinBgLight = Color(0xFFFFF1F2);
  static const Color carbsBgLight = Color(0xFFFFF7E8);
  static const Color fatsBgLight = Color(0xFFEEF5FC);
  
  static const Color proteinBgDark = Color(0xFF3D1A1E);
  static const Color carbsBgDark = Color(0xFF3D2E10);
  static const Color fatsBgDark = Color(0xFF1A2D3D);

  static const Color forest = Color(0xFF000000);
  static const Color ivory = Color(0xFFFFFFFF);

  /// Exact reproduction of Android's res/drawable/bg_home.xml
  static BoxDecoration homeBackground(bool isDark) {
    if (isDark) {
      return const BoxDecoration(
        color: Color(0xFF121212),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1A2E24), // Subtle dark emerald glow from top
            Color(0xFF121212),
            Color(0xFF181D2A), // Subtle dark indigo glow from bottom
          ],
          stops: [0.0, 0.45, 1.0],
        ),
      );
    }
    return const BoxDecoration(
      color: Colors.white,
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFF6F0FA), // #24E8DDF3 lavender glow from top
          Color(0xFFFFFFFF),
          Color(0xFFF3ECF8), // #34E4D5EF lavender glow from bottom
        ],
        stops: [0.0, 0.35, 1.0],
      ),
    );
  }
}
