import 'package:flutter/foundation.dart';
import '../data/models/models.dart';
import '../data/repositories/repositories.dart';
import '../data/services/ai_meal_parser_service.dart';

class FoodSearchProvider extends ChangeNotifier {
  final FoodRepository _foodRepository;
  final AiMealParserService _aiParserService = AiMealParserService();

  String _searchQuery = '';
  List<FoodItem> _searchResults = [];
  List<FoodItem> _recentFoods = [];
  List<FoodItem> _favoriteFoods = [];
  List<AiParsedFoodResult> _aiParsedResults = [];
  bool _isLoading = false;
  bool _isAiParsing = false;

  // ignore: prefer_initializing_formals
  FoodSearchProvider({required FoodRepository foodRepository})
      : _foodRepository = foodRepository {
    init();
  }

  String get searchQuery => _searchQuery;
  List<FoodItem> get searchResults => _searchResults;
  List<FoodItem> get recentFoods => _recentFoods;
  List<FoodItem> get favoriteFoods => _favoriteFoods;
  List<AiParsedFoodResult> get aiParsedResults => _aiParsedResults;
  bool get isLoading => _isLoading;
  bool get isAiParsing => _isAiParsing;

  Future<void> init() async {
    _recentFoods = await _foodRepository.getRecentFoods();
    _favoriteFoods = await _foodRepository.getFavoriteFoods();
    _searchResults = _recentFoods;
    notifyListeners();
  }

  Future<void> search(String query) async {
    _searchQuery = query;
    _isLoading = true;
    notifyListeners();

    _searchResults = await _foodRepository.searchFoods(query);
    _isLoading = false;
    notifyListeners();
  }

  Future<List<AiParsedFoodResult>> parseAiMeal(String prompt) async {
    _isAiParsing = true;
    notifyListeners();

    _aiParsedResults = await _aiParserService.parseMealDescription(prompt);
    _isAiParsing = false;
    notifyListeners();
    return _aiParsedResults;
  }

  void clearAiResults() {
    _aiParsedResults = [];
    notifyListeners();
  }

  Future<FoodItem?> scanBarcode(String code) async {
    return await _foodRepository.findByBarcode(code);
  }

  Future<FoodItem?> checkLocalFoodExists({String? barcode, String? name}) async {
    return await _foodRepository.findLocalFood(barcode: barcode, name: name);
  }

  Future<FoodItem> importFoodToDatabase(FoodItem food) async {
    final imported = await _foodRepository.addCustomFood(food);
    await init();
    return imported;
  }

  Future<void> toggleFavorite(String foodId) async {
    await _foodRepository.toggleFavorite(foodId);
    _favoriteFoods = await _foodRepository.getFavoriteFoods();
    await search(_searchQuery);
  }

  Future<FoodItem> addCustomFood(FoodItem food) async {
    final created = await _foodRepository.addCustomFood(food);
    await init();
    return created;
  }
}
