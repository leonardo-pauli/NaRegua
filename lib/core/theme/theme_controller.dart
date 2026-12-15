import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists and broadcasts the app's [ThemeMode] (light, dark, or system).
class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController._() : super(ThemeMode.light);

  static final ThemeController instance = ThemeController._();

  static const String _storageKey = 'app_theme_mode_v1';

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_storageKey);
      value = _fromStorage(saved);
    } catch (_) {
      // Keep default light theme when preferences are unavailable.
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (value == mode) return;
    value = mode;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, _toStorage(mode));
    } catch (_) {}
  }

  Future<void> toggleLightDark(BuildContext context) {
    final currentlyDark = Theme.of(context).brightness == Brightness.dark;
    return setThemeMode(currentlyDark ? ThemeMode.light : ThemeMode.dark);
  }

  static ThemeMode _fromStorage(String? raw) {
    return switch (raw) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
  }

  static String _toStorage(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
      ThemeMode.light => 'light',
    };
  }
}
