import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Transição discreta e fluida entre telas sem exageros decorativos.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (route.isFirst) return child;
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.025),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

/// Tema editorial "Modern Barbershop" do Na Régua.
/// Display: Space Grotesk | Corpo e UI: Plus Jakarta Sans.
class AppTheme {
  AppTheme._();

  static const _pageTransitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: AppPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: AppPageTransitionsBuilder(),
      TargetPlatform.macOS: AppPageTransitionsBuilder(),
      TargetPlatform.linux: AppPageTransitionsBuilder(),
    },
  );

  static bool get _isTestBinding {
    try {
      return WidgetsBinding.instance.runtimeType.toString().contains('Test');
    } catch (_) {
      return false;
    }
  }

  static String? get _bodyFontFamily =>
      _isTestBinding ? null : GoogleFonts.plusJakartaSans().fontFamily;

  static String? get _displayFontFamily =>
      _isTestBinding ? null : GoogleFonts.spaceGrotesk().fontFamily;

  /// Helper público para títulos editoriais com presença arquitetônica.
  static TextStyle displayStyle({
    required Color color,
    double fontSize = 24,
    FontWeight fontWeight = FontWeight.w700,
    double letterSpacing = -0.6,
    double? height,
  }) {
    return TextStyle(
      fontFamily: _displayFontFamily,
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  static TextTheme _buildTextTheme(AppPalette p) {
    final base = TextTheme(
      displaySmall: TextStyle(
        fontFamily: _displayFontFamily,
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: p.textPrimary,
        letterSpacing: -1.0,
        height: 1.08,
      ),
      headlineLarge: TextStyle(
        fontFamily: _displayFontFamily,
        fontSize: 27,
        fontWeight: FontWeight.w700,
        color: p.textPrimary,
        letterSpacing: -0.8,
        height: 1.12,
      ),
      headlineMedium: TextStyle(
        fontFamily: _displayFontFamily,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: p.textPrimary,
        letterSpacing: -0.5,
        height: 1.18,
      ),
      titleLarge: TextStyle(
        fontFamily: _displayFontFamily,
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: p.textPrimary,
        letterSpacing: -0.35,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: p.textPrimary,
        letterSpacing: -0.15,
      ),
      titleSmall: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        color: p.textPrimary,
      ),
      bodyLarge: TextStyle(fontSize: 15.5, color: p.textSecondary, height: 1.5),
      bodyMedium: TextStyle(fontSize: 14, color: p.textSecondary, height: 1.45),
      bodySmall: TextStyle(fontSize: 12.5, color: p.textMuted, height: 1.4),
      labelLarge: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.15,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: p.textMuted,
      ),
    );
    return _isTestBinding ? base : GoogleFonts.plusJakartaSansTextTheme(base).copyWith(
      displaySmall: base.displaySmall,
      headlineLarge: base.headlineLarge,
      headlineMedium: base.headlineMedium,
      titleLarge: base.titleLarge,
    );
  }

  static ThemeData get lightTheme {
    const p = AppPalette.light;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: _bodyFontFamily,
      scaffoldBackgroundColor: p.scaffold,
      extensions: const [AppPalette.light],
      pageTransitionsTheme: _pageTransitions,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.darkNavy,
        brightness: Brightness.light,
        primary: AppColors.darkNavy,
        secondary: AppColors.primaryOrange,
        surface: p.surface,
        error: AppColors.error,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.scaffold,
        foregroundColor: p.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: _displayFontFamily,
          color: p.textPrimary,
          fontSize: 19,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.35,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: p.surface,
        selectedItemColor: AppColors.primaryOrange,
        unselectedItemColor: p.textMuted,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.card,
          side: BorderSide(color: p.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.card,
          side: BorderSide(color: p.border),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.darkNavy,
        contentTextStyle: const TextStyle(
          color: AppColors.white,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.control),
      ),
      textTheme: _buildTextTheme(p),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.darkNavy,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.darkNavy.withValues(alpha: 0.42),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 0),
          minimumSize: const Size(double.infinity, 52),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.control),
          elevation: 0,
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.textPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 0),
          minimumSize: const Size(double.infinity, 52),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.control),
          side: BorderSide(color: p.border, width: 1.25),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.control,
          borderSide: BorderSide(color: p.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.control,
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppRadius.control,
          borderSide: BorderSide(color: AppColors.primaryOrange, width: 1.6),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.control,
          borderSide: BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.control,
          borderSide: BorderSide(color: AppColors.error, width: 1.6),
        ),
        hintStyle: TextStyle(color: p.textMuted, fontSize: 14.5),
      ),
      dividerTheme: DividerThemeData(color: p.divider, thickness: 1, space: 1),
    );
  }

  static ThemeData get darkTheme {
    const p = AppPalette.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: _bodyFontFamily,
      scaffoldBackgroundColor: p.scaffold,
      extensions: const [AppPalette.dark],
      pageTransitionsTheme: _pageTransitions,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryOrange,
        brightness: Brightness.dark,
        primary: AppColors.orangeLight,
        secondary: AppColors.purpleSoftDark,
        surface: p.surface,
        onSurface: p.textPrimary,
        error: AppColors.error,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.scaffold,
        foregroundColor: p.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: _displayFontFamily,
          color: p.textPrimary,
          fontSize: 19,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.35,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: p.surface,
        selectedItemColor: AppColors.orangeLight,
        unselectedItemColor: p.textMuted,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.card,
          side: BorderSide(color: p.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.card,
          side: BorderSide(color: p.border),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.darkSurfaceElevated,
        contentTextStyle: TextStyle(
          color: p.textPrimary,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.control,
          side: BorderSide(color: p.border),
        ),
      ),
      textTheme: _buildTextTheme(p),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryOrange,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.primaryOrange.withValues(
            alpha: 0.35,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 0),
          minimumSize: const Size(double.infinity, 52),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.control),
          elevation: 0,
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.textPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 0),
          minimumSize: const Size(double.infinity, 52),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.control),
          side: BorderSide(color: p.border, width: 1.25),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.control,
          borderSide: BorderSide(color: p.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.control,
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppRadius.control,
          borderSide: BorderSide(color: AppColors.orangeLight, width: 1.6),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.control,
          borderSide: BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.control,
          borderSide: BorderSide(color: AppColors.error, width: 1.6),
        ),
        hintStyle: TextStyle(color: p.textMuted, fontSize: 14.5),
      ),
      dividerTheme: DividerThemeData(color: p.divider, thickness: 1, space: 1),
    );
  }
}
