import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/meal_template.dart';
import '../data/models/models.dart';

/// State provider for saving, managing, and reusing meal templates.
class MealTemplateProvider extends ChangeNotifier {
  static const String _storageKey = 'np_meal_templates';

  List<MealTemplate> _templates = [];
  bool _isLoaded = false;

  List<MealTemplate> get templates => List.unmodifiable(_templates);
  bool get isLoaded => _isLoaded;

  MealTemplateProvider() {
    loadTemplates();
  }

  Future<void> loadTemplates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_storageKey);
      if (jsonStr != null && jsonStr.isNotEmpty) {
        final decoded = jsonDecode(jsonStr) as List<dynamic>;
        _templates = decoded
            .whereType<Map<String, dynamic>>()
            .map(MealTemplate.fromJson)
            .toList();
      }
    } catch (_) {
      _templates = [];
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = jsonEncode(_templates.map((t) => t.toJson()).toList());
      await prefs.setString(_storageKey, jsonStr);
    } catch (_) {
      // Ignore persistence errors
    }
  }

  Future<MealTemplate> createFromEntries({
    required String name,
    required MealType defaultMealType,
    required List<FoodEntry> entries,
  }) async {
    final template = MealTemplate(
      id: 'tpl_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      defaultMealType: defaultMealType,
      items: entries
          .map((e) => MealTemplateItem(foodItem: e.foodItem, amount: e.amount))
          .toList(),
      createdAt: DateTime.now(),
    );
    _templates = [template, ..._templates];
    notifyListeners();
    await _persist();
    return template;
  }

  Future<void> renameTemplate(String id, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    _templates = _templates
        .map((t) => t.id == id ? t.copyWith(name: trimmed) : t)
        .toList();
    notifyListeners();
    await _persist();
  }

  Future<void> deleteTemplate(String id) async {
    _templates = _templates.where((t) => t.id != id).toList();
    notifyListeners();
    await _persist();
  }
}
