import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_typography.dart';

class CustomThemeColors extends ThemeExtension<CustomThemeColors> {
  final Color bgHome;
  final Color surface;
  final Color surfaceAlt;
  final Color outlineWarm;
  final Color textPrimary;
  final Color textSecondary;
  final Color waterPrimary;
  final Color waterPrimaryBg;
  final Color accentStreak;
  final Color cardProtein;
  final Color cardCarbs;
  final Color cardFats;

  const CustomThemeColors({
    required this.bgHome,
    required this.surface,
    required this.surfaceAlt,
    required this.outlineWarm,
    required this.textPrimary,
    required this.textSecondary,
    required this.waterPrimary,
    required this.waterPrimaryBg,
    required this.accentStreak,
    required this.cardProtein,
    required this.cardCarbs,
    required this.cardFats,
  });

  @override
  CustomThemeColors copyWith({
    Color? bgHome,
    Color? surface,
    Color? surfaceAlt,
    Color? outlineWarm,
    Color? textPrimary,
    Color? textSecondary,
    Color? waterPrimary,
    Color? waterPrimaryBg,
    Color? accentStreak,
    Color? cardProtein,
    Color? cardCarbs,
    Color? cardFats,
  }) {
    return CustomThemeColors(
      bgHome: bgHome ?? this.bgHome,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      outlineWarm: outlineWarm ?? this.outlineWarm,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      waterPrimary: waterPrimary ?? this.waterPrimary,
      waterPrimaryBg: waterPrimaryBg ?? this.waterPrimaryBg,
      accentStreak: accentStreak ?? this.accentStreak,
      cardProtein: cardProtein ?? this.cardProtein,
      cardCarbs: cardCarbs ?? this.cardCarbs,
      cardFats: cardFats ?? this.cardFats,
    );
  }

  @override
  CustomThemeColors lerp(ThemeExtension<CustomThemeColors>? other, double t) {
    if (other is! CustomThemeColors) return this;
    return CustomThemeColors(
      bgHome: Color.lerp(bgHome, other.bgHome, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      outlineWarm: Color.lerp(outlineWarm, other.outlineWarm, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      waterPrimary: Color.lerp(waterPrimary, other.waterPrimary, t)!,
      waterPrimaryBg: Color.lerp(waterPrimaryBg, other.waterPrimaryBg, t)!,
      accentStreak: Color.lerp(accentStreak, other.accentStreak, t)!,
      cardProtein: Color.lerp(cardProtein, other.cardProtein, t)!,
      cardCarbs: Color.lerp(cardCarbs, other.cardCarbs, t)!,
      cardFats: Color.lerp(cardFats, other.cardFats, t)!,
    );
  }

  static const light = CustomThemeColors(
    bgHome: AppColors.bgHomeLight,
    surface: AppColors.surfaceLight,
    surfaceAlt: AppColors.surfaceAltLight,
    outlineWarm: AppColors.outlineWarmLight,
    textPrimary: AppColors.textPrimaryLight,
    textSecondary: AppColors.textSecondaryLight,
    waterPrimary: AppColors.waterPrimaryLight,
    waterPrimaryBg: AppColors.waterPrimaryLightBg,
    accentStreak: AppColors.accentStreakLight,
    cardProtein: AppColors.proteinBgLight,
    cardCarbs: AppColors.carbsBgLight,
    cardFats: AppColors.fatsBgLight,
  );

  static const dark = CustomThemeColors(
    bgHome: AppColors.bgHomeDark,
    surface: AppColors.surfaceDark,
    surfaceAlt: AppColors.surfaceAltDark,
    outlineWarm: AppColors.outlineWarmDark,
    textPrimary: AppColors.textPrimaryDark,
    textSecondary: AppColors.textSecondaryDark,
    waterPrimary: AppColors.waterPrimaryDark,
    waterPrimaryBg: AppColors.waterPrimaryDarkBg,
    accentStreak: AppColors.accentStreakDark,
    cardProtein: AppColors.proteinBgDark,
    cardCarbs: AppColors.carbsBgDark,
    cardFats: AppColors.fatsBgDark,
  );
}

extension CustomThemeContext on BuildContext {
  CustomThemeColors get colors =>
      Theme.of(this).extension<CustomThemeColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? CustomThemeColors.dark
          : CustomThemeColors.light);
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: AppTypography.fontFamily,
      scaffoldBackgroundColor: AppColors.bgHomeLight,
      colorScheme: const ColorScheme.light(
        primary: AppColors.accentGreen,
        surface: AppColors.surfaceLight,
        onPrimary: Colors.white,
        onSurface: AppColors.textPrimaryLight,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        iconTheme: IconThemeData(color: AppColors.textPrimaryLight),
        titleTextStyle: TextStyle(
          fontFamily: AppTypography.fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimaryLight,
        ),
      ),
      extensions: const [CustomThemeColors.light],
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: AppTypography.fontFamily,
      scaffoldBackgroundColor: AppColors.bgHomeDark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accentGreen,
        surface: AppColors.surfaceDark,
        onPrimary: Colors.white,
        onSurface: AppColors.textPrimaryDark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        iconTheme: IconThemeData(color: AppColors.textPrimaryDark),
        titleTextStyle: TextStyle(
          fontFamily: AppTypography.fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimaryDark,
        ),
      ),
      extensions: const [CustomThemeColors.dark],
    );
  }
}
