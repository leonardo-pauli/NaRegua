import 'package:flutter/material.dart';

/// Paleta de cores centralizada do Na Régua (Roxo Profundo + Laranja Vibrante).
class AppColors {
  AppColors._();

  // ─── Brand Orange ────────────────────────────────────────
  static const Color primaryOrange = Color(0xFFF7941D);
  static const Color orangeLight = Color(0xFFFFAA33);
  static const Color orangeDark = Color(0xFFE07A0B);

  // ─── Brand Purple / Deep Indigo ──────────────────────────
  static const Color darkNavy = Color(0xFF2D2B55);
  static const Color navyLight = Color(0xFF423E78);
  static const Color purpleVivid = Color(0xFF5D54A4);
  static const Color purpleSoftDark = Color(0xFFA79BFF);

  // ─── Light Mode Surfaces ─────────────────────────────────
  static const Color white = Color(0xFFFFFFFF);
  static const Color scaffoldBg = Color(0xFFF8F7FC);
  static const Color inputFill = Color(0xFFF3F2F8);

  // ─── Dark Mode Surfaces (OLED-friendly Deep Purple) ──────
  static const Color darkScaffold = Color(0xFF0E0D1B);
  static const Color darkSurface = Color(0xFF18162B);
  static const Color darkSurfaceElevated = Color(0xFF23203E);
  static const Color darkBorder = Color(0xFF2F2B52);
  static const Color darkTextPrimary = Color(0xFFF2F1FA);
  static const Color darkTextSecondary = Color(0xFFA5A2C2);
  static const Color darkTextMuted = Color(0xFF726E91);

  // ─── Borders ─────────────────────────────────────────────
  static const Color inputBorder = Color(0xFFE5E3F0);
  static const Color divider = Color(0xFFE7E5F2);

  // ─── Text (Light) ────────────────────────────────────────
  static const Color textDark = Color(0xFF18162E);
  static const Color textGray = Color(0xFF716F87);
  static const Color textHint = Color(0xFFACA9BE);

  // ─── Functional ──────────────────────────────────────────
  static const Color error = Color(0xFFFF3B30);
  static const Color success = Color(0xFF22C55E);
  static const Color successGreen = Color(0xFF22C55E);
  static const Color textLightGray = Color(0xFFC4C2D4);

  // ─── Signature Gradients ─────────────────────────────────
  static const LinearGradient brandHeroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2B2754), Color(0xFF4A3D8C), Color(0xFFF7941D)],
    stops: [0.0, 0.58, 1.0],
  );

  static const LinearGradient purpleHeaderGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF242147), Color(0xFF393470)],
  );

  static const LinearGradient orangeAccentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFA726), Color(0xFFF7941D), Color(0xFFE67600)],
  );
}

/// Theme-aware semantic colors accessible via `context.palette`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color scaffold;
  final Color surface;
  final Color surfaceElevated;
  final Color border;
  final Color divider;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color brandPurple;
  final Color brandOrange;
  final Color cardShadow;
  final Color chipBg;

  const AppPalette({
    required this.scaffold,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.brandPurple,
    required this.brandOrange,
    required this.cardShadow,
    required this.chipBg,
  });

  static const AppPalette light = AppPalette(
    scaffold: AppColors.scaffoldBg,
    surface: AppColors.white,
    surfaceElevated: AppColors.inputFill,
    border: AppColors.inputBorder,
    divider: AppColors.divider,
    textPrimary: AppColors.textDark,
    textSecondary: AppColors.textGray,
    textMuted: AppColors.textHint,
    brandPurple: AppColors.darkNavy,
    brandOrange: AppColors.primaryOrange,
    cardShadow: Color(0x122D2B55),
    chipBg: Color(0xFFF1EFF8),
  );

  static const AppPalette dark = AppPalette(
    scaffold: AppColors.darkScaffold,
    surface: AppColors.darkSurface,
    surfaceElevated: AppColors.darkSurfaceElevated,
    border: AppColors.darkBorder,
    divider: AppColors.darkBorder,
    textPrimary: AppColors.darkTextPrimary,
    textSecondary: AppColors.darkTextSecondary,
    textMuted: AppColors.darkTextMuted,
    brandPurple: AppColors.purpleSoftDark,
    brandOrange: AppColors.orangeLight,
    cardShadow: Color(0x00000000),
    chipBg: Color(0xFF252245),
  );

  @override
  AppPalette copyWith({
    Color? scaffold,
    Color? surface,
    Color? surfaceElevated,
    Color? border,
    Color? divider,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? brandPurple,
    Color? brandOrange,
    Color? cardShadow,
    Color? chipBg,
  }) {
    return AppPalette(
      scaffold: scaffold ?? this.scaffold,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      brandPurple: brandPurple ?? this.brandPurple,
      brandOrange: brandOrange ?? this.brandOrange,
      cardShadow: cardShadow ?? this.cardShadow,
      chipBg: chipBg ?? this.chipBg,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      scaffold: Color.lerp(scaffold, other.scaffold, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      brandPurple: Color.lerp(brandPurple, other.brandPurple, t)!,
      brandOrange: Color.lerp(brandOrange, other.brandOrange, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      chipBg: Color.lerp(chipBg, other.chipBg, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? AppPalette.dark
          : AppPalette.light);

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}
