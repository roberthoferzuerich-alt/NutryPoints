import 'package:flutter/material.dart';
import '../data/models/models.dart';
import '../data/services/local_storage_service.dart';
import '../core/theme/app_colors.dart';

class ThemeSettingsProvider extends ChangeNotifier {
  final LocalStorageService _storage = LocalStorageService();

  // Maps MealType.name to an integer color value
  Map<String, int> _mealColors = {};

  ThemeSettingsProvider() {
    _loadColors();
  }

  Future<void> _loadColors() async {
    _mealColors = await _storage.getMealColors();
    notifyListeners();
  }

  Color getMealColor(MealType type) {
    if (_mealColors.containsKey(type.name)) {
      return Color(_mealColors[type.name]!);
    }
    // Default color if none is set
    return AppColors.surface;
  }

  Future<void> setMealColor(MealType type, Color color) async {
    _mealColors[type.name] = color.value;
    await _storage.saveMealColors(_mealColors);
    notifyListeners();
  }

  Future<void> resetMealColor(MealType type) async {
    _mealColors.remove(type.name);
    await _storage.saveMealColors(_mealColors);
    notifyListeners();
  }
}
