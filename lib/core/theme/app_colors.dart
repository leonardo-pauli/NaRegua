import 'package:flutter/material.dart';

/// Paleta "Modern Barbershop" do Na Régua.
/// Roxo profundo dominante + Laranja queimado de destaque + Neutros editoriais.
class AppColors {
  AppColors._();

  // ─── Brand Burnt Orange (Destaque intencional) ───────────
  static const Color primaryOrange = Color(0xFFD95F18);
  static const Color orangeLight = Color(0xFFEB7B35);
  static const Color orangeDark = Color(0xFFB34B0E);

  // ─── Brand Deep Plum (Dominante) ─────────────────────────
  static const Color darkNavy = Color(0xFF221A3B);
  static const Color deepPlum = Color(0xFF161028);
  static const Color navyLight = Color(0xFF332856);
  static const Color purpleVivid = Color(0xFF473A73);
  static const Color purpleSoftDark = Color(0xFFC2B7E8);

  // ─── Light Mode Editorial Neutrals ───────────────────────
  static const Color white = Color(0xFFFFFFFF);
  static const Color scaffoldBg = Color(0xFFF6F5F2);
  static const Color inputFill = Color(0xFFEFEDE8);

  // ─── Dark Mode Deep Obsidian Neutrals ────────────────────
  static const Color darkScaffold = Color(0xFF0F0E15);
  static const Color darkSurface = Color(0xFF171520);
  static const Color darkSurfaceElevated = Color(0xFF211E2E);
  static const Color darkBorder = Color(0xFF2C283D);
  static const Color darkTextPrimary = Color(0xFFF4F3F7);
  static const Color darkTextSecondary = Color(0xFFA7A3B8);
  static const Color darkTextMuted = Color(0xFF726E84);

  // ─── Hairline Borders ────────────────────────────────────
  static const Color inputBorder = Color(0xFFE2DFD9);
  static const Color divider = Color(0xFFE7E4DE);

  // ─── Typography (Light) ──────────────────────────────────
  static const Color textDark = Color(0xFF14121D);
  static const Color textGray = Color(0xFF5C596B);
  static const Color textHint = Color(0xFF8C889C);

  // ─── Semantic Status ─────────────────────────────────────
  static const Color error = Color(0xFFC9352B);
  static const Color success = Color(0xFF1B8A5A);
  static const Color successGreen = Color(0xFF1B8A5A);
  static const Color warning = Color(0xFFC77D12);
  static const Color textLightGray = Color(0xFFC4C1D0);

  // ─── Solid / Subtle Tonal Surfaces (zero gradientes decorativos) ──
  static const LinearGradient brandHeroGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF221A3B), Color(0xFF1A1330)],
  );

  static const LinearGradient purpleHeaderGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF221A3B), Color(0xFF1B1430)],
  );

  static const LinearGradient orangeAccentGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFFD95F18), Color(0xFFC95512)],
  );
}

/// Cores semânticas sensíveis ao tema acessíveis via `context.palette`.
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
    cardShadow: Color(0x0A14121D),
    chipBg: Color(0xFFECEAE4),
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
    chipBg: Color(0xFF211E2E),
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
