import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/meal_plan.dart';
import '../data/models/models.dart';

/// State provider for weekly meal planning and auto-generated shopping list.
class MealPlanProvider extends ChangeNotifier {
  static const String _keyPlan = 'np_meal_plan';
  static const String _keyShopping = 'np_shopping_list';

  List<PlannedMeal> _plannedMeals = [];
  List<ShoppingItem> _shoppingList = [];

  List<PlannedMeal> get plannedMeals => List.unmodifiable(_plannedMeals);
  List<ShoppingItem> get shoppingList => List.unmodifiable(_shoppingList);

  int get uncheckedShoppingCount =>
      _shoppingList.where((item) => !item.isChecked).length;

  MealPlanProvider() {
    loadData();
  }

  Future<void> loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final planJson = prefs.getString(_keyPlan);
      if (planJson != null && planJson.isNotEmpty) {
        final decoded = jsonDecode(planJson) as List<dynamic>;
        _plannedMeals = decoded
            .whereType<Map<String, dynamic>>()
            .map(PlannedMeal.fromJson)
            .toList();
      }

      final shopJson = prefs.getString(_keyShopping);
      if (shopJson != null && shopJson.isNotEmpty) {
        final decoded = jsonDecode(shopJson) as List<dynamic>;
        _shoppingList = decoded
            .whereType<Map<String, dynamic>>()
            .map(ShoppingItem.fromJson)
            .toList();
      }
      notifyListeners();
    } catch (_) {
      // Keep empty lists on storage error
    }
  }

  List<PlannedMeal> mealsForDay(int weekday) {
    return _plannedMeals.where((m) => m.weekday == weekday).toList();
  }

  Future<void> addPlannedMeal({
    required int weekday,
    required MealType mealType,
    required String title,
    required double calories,
    List<String> ingredients = const [],
  }) async {
    final meal = PlannedMeal(
      id: 'pm_${DateTime.now().millisecondsSinceEpoch}_${_plannedMeals.length}',
      weekday: weekday,
      mealType: mealType,
      title: title.trim(),
      calories: calories,
      ingredients: ingredients,
    );
    _plannedMeals = [..._plannedMeals, meal];
    notifyListeners();
    await _persist();
  }

  Future<void> removePlannedMeal(String id) async {
    _plannedMeals = _plannedMeals.where((m) => m.id != id).toList();
    notifyListeners();
    await _persist();
  }

  /// Generates shopping list entries from all planned meals' ingredients.
  Future<int> generateShoppingListFromPlan() async {
    final existingNames =
        _shoppingList.map((e) => e.name.toLowerCase().trim()).toSet();
    int added = 0;

    for (final meal in _plannedMeals) {
      for (final rawIng in meal.ingredients) {
        final cleaned = rawIng.trim();
        if (cleaned.isEmpty) continue;
        final lower = cleaned.toLowerCase();
        if (existingNames.add(lower)) {
          _shoppingList = [
            ..._shoppingList,
            ShoppingItem(
              id: 'shop_${DateTime.now().millisecondsSinceEpoch}_$added',
              name: cleaned,
              category: categorizeIngredient(cleaned),
            ),
          ];
          added++;
        }
      }
    }

    if (added > 0) {
      notifyListeners();
      await _persist();
    }
    return added;
  }

  Future<void> addShoppingItem(String name, {String? category}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _shoppingList = [
      ShoppingItem(
        id: 'shop_${DateTime.now().millisecondsSinceEpoch}',
        name: trimmed,
        category: category ?? categorizeIngredient(trimmed),
      ),
      ..._shoppingList,
    ];
    notifyListeners();
    await _persist();
  }

  Future<void> toggleShoppingItem(String id) async {
    _shoppingList = _shoppingList
        .map((item) =>
            item.id == id ? item.copyWith(isChecked: !item.isChecked) : item)
        .toList();
    notifyListeners();
    await _persist();
  }

  Future<void> removeShoppingItem(String id) async {
    _shoppingList = _shoppingList.where((item) => item.id != id).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> clearCheckedItems() async {
    _shoppingList = _shoppingList.where((item) => !item.isChecked).toList();
    notifyListeners();
    await _persist();
  }

  static String categorizeIngredient(String ingredient) {
    final lower = ingredient.toLowerCase();
    if (_matchesAny(lower, [
      'apfel', 'banane', 'beere', 'tomate', 'gurke', 'salat', 'spinat',
      'brokkoli', 'karotte', 'zwiebel', 'knoblauch', 'avocado', 'paprika',
      'zitrone', 'gemüse', 'obst', 'zucchini', 'kartoffel',
    ])) {
      return 'Obst & Gemüse';
    }
    if (_matchesAny(lower, [
      'milch', 'joghurt', 'quark', 'skyr', 'käse', 'butter', 'sahne', 'ei',
      'mozzarella', 'feta',
    ])) {
      return 'Milchprodukte & Eier';
    }
    if (_matchesAny(lower, [
      'hähnchen', 'poulet', 'rind', 'schwein', 'lachs', 'thunfisch', 'fisch',
      'tofu', 'fleisch', 'schinken', 'pute',
    ])) {
      return 'Fleisch, Fisch & Protein';
    }
    if (_matchesAny(lower, [
      'hafer', 'brot', 'reis', 'nudel', 'pasta', 'quinoa', 'mehl', 'müsli',
      'vollkorn', 'brötchen',
    ])) {
      return 'Getreide & Backwaren';
    }
    return 'Sonstiges';
  }

  static bool _matchesAny(String value, List<String> keywords) {
    return keywords.any((k) => value.contains(k));
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _keyPlan,
        jsonEncode(_plannedMeals.map((m) => m.toJson()).toList()),
      );
      await prefs.setString(
        _keyShopping,
        jsonEncode(_shoppingList.map((s) => s.toJson()).toList()),
      );
    } catch (_) {}
  }
}
