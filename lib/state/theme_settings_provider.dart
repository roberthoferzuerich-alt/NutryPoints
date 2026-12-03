import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/models.dart';
import '../data/services/local_storage_service.dart';
import '../core/theme/app_colors.dart';

class ThemeSettingsProvider extends ChangeNotifier {
  static const String _keyLocale = 'np_locale';
  final LocalStorageService _storage = LocalStorageService();

  // Maps MealType.name to an integer color value
  Map<String, int> _mealColors = {};
  ThemeMode _themeMode = ThemeMode.system;
  Locale? _locale;

  ThemeMode get themeMode => _themeMode;
  Locale? get locale => _locale;

  String get localeLabel {
    switch (_locale?.languageCode) {
      case 'de':
        return 'Deutsch';
      case 'en':
        return 'English';
      case 'fr':
        return 'Français';
      case 'it':
        return 'Italiano';
      default:
        return 'Systemstandard';
    }
  }

  String get themeModeLabel {
    switch (_themeMode) {
      case ThemeMode.light:
        return 'Hell';
      case ThemeMode.dark:
        return 'Dunkel';
      case ThemeMode.system:
        return 'Systemstandard';
    }
  }

  ThemeSettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      _mealColors = await _storage.getMealColors();
      final savedMode = await _storage.getThemeMode();
      _themeMode = _parseThemeMode(savedMode);
      final prefs = await SharedPreferences.getInstance();
      final savedLocale = prefs.getString(_keyLocale);
      _locale = (savedLocale != null && savedLocale.isNotEmpty)
          ? Locale(savedLocale)
          : null;
      notifyListeners();
    } catch (_) {
      // Keep defaults on storage error
    }
  }

  ThemeMode _parseThemeMode(String mode) {
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    try {
      await _storage.saveThemeMode(mode.name);
    } catch (_) {
      // Ignore persistence failure
    }
  }

  Future<void> setLocale(Locale? locale) async {
    _locale = locale;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      if (locale == null) {
        await prefs.remove(_keyLocale);
      } else {
        await prefs.setString(_keyLocale, locale.languageCode);
      }
    } catch (_) {}
  }

  Color getMealColor(MealType type, {bool isDark = false}) {
    if (_mealColors.containsKey(type.name)) {
      return Color(_mealColors[type.name]!);
    }
    // Default color if none is set
    return isDark ? AppColors.darkSurface : AppColors.surface;
  }

  Future<void> setMealColor(MealType type, Color color) async {
    _mealColors[type.name] = color.toARGB32();
    notifyListeners();
    try {
      await _storage.saveMealColors(_mealColors);
    } catch (_) {
      // Ignore persistence failure
    }
  }

  Future<void> resetMealColor(MealType type) async {
    _mealColors.remove(type.name);
    notifyListeners();
    try {
      await _storage.saveMealColors(_mealColors);
    } catch (_) {
      // Ignore persistence failure
    }
  }
}
