import 'package:flutter/foundation.dart';
import '../data/models/models.dart';
import '../data/repositories/repositories.dart';

class RecipeProvider extends ChangeNotifier {
  final RecipeRepository _recipeRepository;

  String _selectedCategory = 'Alle';
  List<Recipe> _recipes = [];
  bool _isLoading = false;

  // ignore: prefer_initializing_formals
  RecipeProvider({required RecipeRepository recipeRepository})
      : _recipeRepository = recipeRepository {
    loadRecipes();
  }

  String get selectedCategory => _selectedCategory;
  List<Recipe> get recipes => _recipes;
  bool get isLoading => _isLoading;

  Future<void> setCategory(String category) async {
    _selectedCategory = category;
    await loadRecipes();
  }

  Future<void> loadRecipes() async {
    _isLoading = true;
    notifyListeners();
    _recipes = await _recipeRepository.getRecipes(category: _selectedCategory);
    _isLoading = false;
    notifyListeners();
  }
}
