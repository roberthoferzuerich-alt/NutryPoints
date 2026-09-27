import '../models/models.dart';
import '../mock/mock_data.dart';

class AiParsedFoodResult {
  final FoodItem foodItem;
  final double amount;
  final String unit;
  final double calculatedCalories;

  const AiParsedFoodResult({
    required this.foodItem,
    required this.amount,
    required this.unit,
    required this.calculatedCalories,
  });
}

class AiMealParserService {
  /// Parses a natural language text description of a meal and extracts food items with quantities.
  Future<List<AiParsedFoodResult>> parseMealDescription(String description) async {
    // Artificial slight delay to simulate fast AI processing
    await Future.delayed(const Duration(milliseconds: 350));

    if (description.trim().isEmpty) return [];

    final text = description.toLowerCase();
    final List<AiParsedFoodResult> results = [];
    final database = MockData.foodDatabase;

    // Helper map of common keywords to food database entries
    final keywordMap = <String, String>{
      'kaffee': 'f_kaffee',
      'schwarzer kaffee': 'f_kaffee',
      'milchkaffee': 'f_milchkaffee',
      'latte': 'f_milchkaffee',
      'cappuccino': 'f_cappuccino',
      'ei': 'f_eier',
      'eier': 'f_eier',
      'hühnerei': 'f_eier',
      'rührei': 'f_eier',
      'spiegelei': 'f_eier',
      'butter': 'f_butter',
      'apfel': 'f_apfel',
      'äpfel': 'f_apfel',
      'haferflocken': 'f_hafer',
      'müsli': 'f_hafer',
      'porridge': 'f_hafer',
      'brot': 'f_weissbrot',
      'weißbrot': 'f_weissbrot',
      'weizenbrot': 'f_weissbrot',
      'vollkornbrot': 'f4',
      'magerquark': 'f2',
      'quark': 'f2',
      'banane': 'f3',
      'hähnchen': 'f5',
      'hähnchenbrust': 'f5',
      'reis': 'f6',
      'avocado': 'f7',
      'skyr': 'f8',
      'joghurt': 'f_yogurt',
      'yogurt': 'f_yogurt',
      'wassermelone': 'f_wassermelone',
      'melone': 'f_wassermelone',
      'bratwurst': 'f_bratwurst',
      'wurst': 'f_bratwurst',
      'mandeln': 'f11',
      'nüsse': 'f11',
      'lachs': 'f12',
      'oberschiene': 'f_aubergine',
      'aubergine': 'f_aubergine',
      'melanzani': 'f_aubergine',
      'gefüllte oberschiene': 'f_gefuellte_aubergine',
      'gefüllte aubergine': 'f_gefuellte_aubergine',
      'gusgus': 'f_couscous',
      'couscous': 'f_couscous',
      'kuskus': 'f_couscous',
    };

    // Find all matching keywords in text
    final matchedFoodIds = <String>{};

    keywordMap.forEach((keyword, foodId) {
      if (text.contains(keyword) && !matchedFoodIds.contains(foodId)) {
        matchedFoodIds.add(foodId);

        // Try to find food item in database
        FoodItem? matchedItem;
        try {
          matchedItem = database.firstWhere((item) => item.id == foodId);
        } catch (_) {
          matchedItem = database.first;
        }

        // Extract amount & multiplier from sentence context around keyword
        double multiplier = 1.0;

        if (text.contains('2 ') || text.contains('zwei ') || text.contains('doppelt')) {
          multiplier = 2.0;
        } else if (text.contains('3 ') || text.contains('drei ')) {
          multiplier = 3.0;
        } else if (text.contains('4 ') || text.contains('vier ')) {
          multiplier = 4.0;
        } else if (text.contains('1/2') || text.contains('halb')) {
          multiplier = 0.5;
        }

        // Extract explicit grams if written e.g. "150g" or "150 g"
        final RegExp gramRegex = RegExp(r'(\d+)\s*(g|gramm|ml)');
        final gramMatch = gramRegex.firstMatch(text);

        double parsedAmount = matchedItem.servingSize * multiplier;
        if (gramMatch != null && gramMatch.group(1) != null) {
          final double? val = double.tryParse(gramMatch.group(1)!);
          if (val != null && val > 0 && val < 2000) {
            parsedAmount = val;
          }
        }

        final double cals = (parsedAmount / matchedItem.servingSize) * matchedItem.calories;

        results.add(
          AiParsedFoodResult(
            foodItem: matchedItem,
            amount: parsedAmount,
            unit: matchedItem.servingUnit,
            calculatedCalories: cals,
          ),
        );
      }
    });

    // Fallback: If no exact keyword matched, return top relevant items based on search
    if (results.isEmpty) {
      final words = text.split(RegExp(r'\s+'));
      for (final word in words) {
        if (word.length >= 3) {
          for (final item in database) {
            if (item.name.toLowerCase().contains(word) && !results.any((r) => r.foodItem.id == item.id)) {
              results.add(
                AiParsedFoodResult(
                  foodItem: item,
                  amount: item.servingSize,
                  unit: item.servingUnit,
                  calculatedCalories: item.calories,
                ),
              );
              if (results.length >= 3) break;
            }
          }
        }
        if (results.length >= 3) break;
      }
    }

    return results;
  }

  /// Analyzes a meal photo / camera image and extracts recognized dishes and ingredients.
  Future<List<AiParsedFoodResult>> analyzeMealImage(String imageCategory) async {
    // Artificial slight delay for AI vision scanning animation
    await Future.delayed(const Duration(milliseconds: 600));

    final database = MockData.foodDatabase;

    FoodItem findFood(String id) {
      try {
        return database.firstWhere((item) => item.id == id);
      } catch (_) {
        return database.first;
      }
    }

    if (imageCategory == 'lunch' || imageCategory.contains('Hähnchen')) {
      final item1 = findFood('f5'); // Hähnchenbrustfilet
      final item2 = findFood('f6'); // Basmati Reis
      final item3 = findFood('f7'); // Avocado

      return [
        AiParsedFoodResult(foodItem: item1, amount: 150, unit: item1.servingUnit, calculatedCalories: 165),
        AiParsedFoodResult(foodItem: item2, amount: 150, unit: item2.servingUnit, calculatedCalories: 195),
        AiParsedFoodResult(foodItem: item3, amount: 50, unit: item3.servingUnit, calculatedCalories: 80),
      ];
    } else if (imageCategory == 'dinner' || imageCategory.contains('Bratwurst')) {
      final item1 = findFood('f_bratwurst'); // Bratwurst
      final item2 = findFood('f_wassermelone'); // Wassermelone
      final item3 = findFood('f_yogurt'); // Yogurt

      return [
        AiParsedFoodResult(foodItem: item1, amount: 80, unit: item1.servingUnit, calculatedCalories: 231),
        AiParsedFoodResult(foodItem: item2, amount: 150, unit: item2.servingUnit, calculatedCalories: 56),
        AiParsedFoodResult(foodItem: item3, amount: 150, unit: item3.servingUnit, calculatedCalories: 92),
      ];
    } else if (imageCategory == 'snack' || imageCategory.contains('Salat')) {
      final item1 = findFood('f9'); // Griechischer Joghurt
      final item2 = findFood('f_apfel'); // Apfel
      final item3 = findFood('f11'); // Mandeln

      return [
        AiParsedFoodResult(foodItem: item1, amount: 150, unit: item1.servingUnit, calculatedCalories: 110),
        AiParsedFoodResult(foodItem: item2, amount: 130, unit: item2.servingUnit, calculatedCalories: 85),
        AiParsedFoodResult(foodItem: item3, amount: 30, unit: item3.servingUnit, calculatedCalories: 175),
      ];
    } else {
      // Default: Breakfast plate (Eier, Brot, Butter, Kaffee)
      final item1 = findFood('f_eier'); // Hühnereier
      final item2 = findFood('f_weissbrot'); // Weißbrot
      final item3 = findFood('f_butter'); // Butter
      final item4 = findFood('f_kaffee'); // Schwarzer Kaffee

      return [
        AiParsedFoodResult(foodItem: item1, amount: 120, unit: item1.servingUnit, calculatedCalories: 164),
        AiParsedFoodResult(foodItem: item2, amount: 90, unit: item2.servingUnit, calculatedCalories: 223),
        AiParsedFoodResult(foodItem: item3, amount: 10, unit: item3.servingUnit, calculatedCalories: 74),
        AiParsedFoodResult(foodItem: item4, amount: 200, unit: item4.servingUnit, calculatedCalories: 4),
      ];
    }
  }
}
