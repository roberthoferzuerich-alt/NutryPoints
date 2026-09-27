import 'dart:convert';
import '../mock/swiss_food_database.dart';
import '../models/models.dart';

class CookmateIngredientMatch {
  final String rawText;
  final double amount;
  final String unit;
  final String ingredientName;
  final FoodItem? matchedItem;

  const CookmateIngredientMatch({
    required this.rawText,
    required this.amount,
    required this.unit,
    required this.ingredientName,
    this.matchedItem,
  });

  CookmateIngredientMatch copyWith({FoodItem? matchedItem}) {
    return CookmateIngredientMatch(
      rawText: rawText,
      amount: amount,
      unit: unit,
      ingredientName: ingredientName,
      matchedItem: matchedItem ?? this.matchedItem,
    );
  }
}

class CookmateParsedRecipe {
  final String title;
  final int servings;
  final List<CookmateIngredientMatch> ingredients;
  final List<String> instructions;

  final double? explicitCalories;
  final double? explicitProtein;
  final double? explicitCarbs;
  final double? explicitFat;

  const CookmateParsedRecipe({
    required this.title,
    required this.servings,
    required this.ingredients,
    required this.instructions,
    this.explicitCalories,
    this.explicitProtein,
    this.explicitCarbs,
    this.explicitFat,
  });

  double get totalCalories => explicitCalories != null
      ? explicitCalories! * servings
      : ingredients.fold(
          0.0,
          (sum, item) =>
              sum +
              (item.matchedItem != null
                  ? item.matchedItem!.calories *
                        (item.amount / item.matchedItem!.servingSize)
                  : 0.0),
        );

  double get caloriesPerServing =>
      explicitCalories ??
      (servings > 0 ? totalCalories / servings : totalCalories);

  double get totalProtein => explicitProtein != null
      ? explicitProtein! * servings
      : ingredients.fold(
          0.0,
          (sum, item) =>
              sum +
              (item.matchedItem != null
                  ? item.matchedItem!.protein *
                        (item.amount / item.matchedItem!.servingSize)
                  : 0.0),
        );

  double get proteinPerServing =>
      explicitProtein ??
      (servings > 0 ? totalProtein / servings : totalProtein);

  double get totalCarbs => explicitCarbs != null
      ? explicitCarbs! * servings
      : ingredients.fold(
          0.0,
          (sum, item) =>
              sum +
              (item.matchedItem != null
                  ? item.matchedItem!.carbs *
                        (item.amount / item.matchedItem!.servingSize)
                  : 0.0),
        );

  double get carbsPerServing =>
      explicitCarbs ?? (servings > 0 ? totalCarbs / servings : totalCarbs);

  double get totalFat => explicitFat != null
      ? explicitFat! * servings
      : ingredients.fold(
          0.0,
          (sum, item) =>
              sum +
              (item.matchedItem != null
                  ? item.matchedItem!.fat *
                        (item.amount / item.matchedItem!.servingSize)
                  : 0.0),
        );

  double get fatPerServing =>
      explicitFat ?? (servings > 0 ? totalFat / servings : totalFat);
}

class CookmateImporterService {
  /// Parses Cookmate export content (JSON, XML or Plaintext) and matches ingredients with Swiss BLV database.
  static CookmateParsedRecipe parseCookmateExport(String rawContent) {
    // Extract macros globally from the raw string (works for JSON, XML, and Text)
    final kcalMatch = RegExp(
      r'(?:kcal|kalorien|calories)[\s:"\u0027]*(\d+[\.,]?\d*)',
      caseSensitive: false,
    ).firstMatch(rawContent);
    final proteinMatch = RegExp(
      r'(?:eiweiß|eiweiss|protein|proteinContent)[\s:"\u0027]*(\d+[\.,]?\d*)',
      caseSensitive: false,
    ).firstMatch(rawContent);
    final carbsMatch = RegExp(
      r'(?:kohlenhydrate|carbs|carbohydrateContent)[\s:"\u0027]*(\d+[\.,]?\d*)',
      caseSensitive: false,
    ).firstMatch(rawContent);
    final fatMatch = RegExp(
      r'(?:fett|fat|fatContent)[\s:"\u0027]*(\d+[\.,]?\d*)',
      caseSensitive: false,
    ).firstMatch(rawContent);

    final extKcal = kcalMatch != null
        ? double.tryParse(kcalMatch.group(1)!.replaceAll(',', '.'))
        : null;
    final extProtein = proteinMatch != null
        ? double.tryParse(proteinMatch.group(1)!.replaceAll(',', '.'))
        : null;
    final extCarbs = carbsMatch != null
        ? double.tryParse(carbsMatch.group(1)!.replaceAll(',', '.'))
        : null;
    final extFat = fatMatch != null
        ? double.tryParse(fatMatch.group(1)!.replaceAll(',', '.'))
        : null;

    final trimmed = rawContent.trim();
    if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
      return _parseJson(trimmed, extKcal, extProtein, extCarbs, extFat);
    } else if (trimmed.startsWith('<')) {
      return _parseXml(trimmed, extKcal, extProtein, extCarbs, extFat);
    } else {
      return _parsePlainText(trimmed, extKcal, extProtein, extCarbs, extFat);
    }
  }

  static CookmateParsedRecipe _parseJson(
    String jsonStr,
    double? kcal,
    double? prot,
    double? carb,
    double? fat,
  ) {
    try {
      dynamic parsed = jsonDecode(jsonStr);
      if (parsed is List && parsed.isNotEmpty) {
        parsed = parsed.first;
      }
      return _parseSingleJsonMap(
        parsed as Map<String, dynamic>,
        kcal,
        prot,
        carb,
        fat,
      );
    } catch (_) {}

    return _parsePlainText(jsonStr, kcal, prot, carb, fat);
  }

  static List<CookmateParsedRecipe> parseMultipleCookmateExport(
    String jsonStr,
  ) {
    List<CookmateParsedRecipe> recipes = [];
    try {
      dynamic parsed = jsonDecode(jsonStr);
      if (parsed is List) {
        for (var item in parsed) {
          if (item is Map<String, dynamic>) {
            // Extract macros specifically for this item if they exist in string form or structured form
            double? kcal, prot, carb, fat;

            final strRep = jsonEncode(item);
            final kcalMatch = RegExp(
              r'(?:kcal|kalorien|calories)[\s:"\u0027]*(\d+[\.,]?\d*)',
              caseSensitive: false,
            ).firstMatch(strRep);
            final protMatch = RegExp(
              r'(?:eiweiß|eiweiss|protein|proteinContent)[\s:"\u0027]*(\d+[\.,]?\d*)',
              caseSensitive: false,
            ).firstMatch(strRep);
            final carbMatch = RegExp(
              r'(?:kohlenhydrate|carbs|carbohydrateContent)[\s:"\u0027]*(\d+[\.,]?\d*)',
              caseSensitive: false,
            ).firstMatch(strRep);
            final fatMatch = RegExp(
              r'(?:fett|fat|fatContent)[\s:"\u0027]*(\d+[\.,]?\d*)',
              caseSensitive: false,
            ).firstMatch(strRep);

            if (kcalMatch != null)
              kcal = double.tryParse(kcalMatch.group(1)!.replaceAll(',', '.'));
            if (protMatch != null)
              prot = double.tryParse(protMatch.group(1)!.replaceAll(',', '.'));
            if (carbMatch != null)
              carb = double.tryParse(carbMatch.group(1)!.replaceAll(',', '.'));
            if (fatMatch != null)
              fat = double.tryParse(fatMatch.group(1)!.replaceAll(',', '.'));

            try {
              recipes.add(_parseSingleJsonMap(item, kcal, prot, carb, fat));
            } catch (_) {}
          }
        }
      } else if (parsed is Map<String, dynamic>) {
        recipes.add(parseCookmateExport(jsonStr));
      }
    } catch (_) {
      recipes.add(parseCookmateExport(jsonStr));
    }
    return recipes;
  }

  static CookmateParsedRecipe _parseSingleJsonMap(
    Map<String, dynamic> parsed,
    double? kcal,
    double? prot,
    double? carb,
    double? fat,
  ) {
    try {
      final title =
          (parsed['name'] ??
                  parsed['title'] ??
                  parsed['recipe_title'] ??
                  'Cookmate Rezept')
              .toString();
      final yieldVal =
          parsed['yield'] ?? parsed['servings'] ?? parsed['recipe_yield'] ?? 4;
      final servings =
          int.tryParse(yieldVal.toString().replaceAll(RegExp(r'[^\d]'), '')) ??
          4;

      final rawIngredients =
          parsed['ingredients'] ?? parsed['ingredient'] ?? [];
      List<String> ingredientLines = [];
      if (rawIngredients is List) {
        ingredientLines = rawIngredients.map((e) => e.toString()).toList();
      } else if (rawIngredients is String) {
        ingredientLines = rawIngredients.split('\n');
      }

      final rawInstructions =
          parsed['instructions'] ??
          parsed['steps'] ??
          parsed['preparation'] ??
          '';
      List<String> instructions = [];
      if (rawInstructions is List) {
        instructions = rawInstructions.map((e) => e.toString()).toList();
      } else if (rawInstructions is String) {
        instructions = rawInstructions
            .split('\n')
            .where((l) => l.trim().isNotEmpty)
            .toList();
      }

      return _buildRecipe(
        title,
        servings,
        ingredientLines,
        instructions,
        explicitCalories: kcal,
        explicitProtein: prot,
        explicitCarbs: carb,
        explicitFat: fat,
      );
    } catch (_) {
      // Fallback
      return _buildRecipe('Fehlerhaftes Rezept', 1, [], []);
    }
  }

  static CookmateParsedRecipe _parseXml(
    String xmlStr,
    double? kcal,
    double? prot,
    double? carb,
    double? fat,
  ) {
    final titleMatch = RegExp(
      r'<(?:title|name)>(.*?)</(?:title|name)>',
      caseSensitive: false,
    ).firstMatch(xmlStr);
    final title = titleMatch?.group(1)?.trim() ?? 'Cookmate Import Rezept';

    final yieldMatch = RegExp(
      r'<(?:yield|servings)>(.*?)</(?:yield|servings)>',
      caseSensitive: false,
    ).firstMatch(xmlStr);
    final servings =
        int.tryParse(
          yieldMatch?.group(1)?.replaceAll(RegExp(r'[^\d]'), '') ?? '',
        ) ??
        4;

    final ingMatches = RegExp(
      r'<(?:item|ingredient)>(.*?)</(?:item|ingredient)>',
      caseSensitive: false,
    ).allMatches(xmlStr);
    final ingredientLines = ingMatches
        .map((m) => m.group(1)?.trim() ?? '')
        .where((s) => s.isNotEmpty)
        .toList();

    return _buildRecipe(
      title,
      servings,
      ingredientLines,
      [],
      explicitCalories: kcal,
      explicitProtein: prot,
      explicitCarbs: carb,
      explicitFat: fat,
    );
  }

  static CookmateParsedRecipe _parsePlainText(
    String text,
    double? kcal,
    double? prot,
    double? carb,
    double? fat,
  ) {
    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    String title = 'Cookmate Import Rezept';
    int servings = 4;
    List<String> ingredientLines = [];
    List<String> instructions = [];

    bool inIngredients = false;
    bool inInstructions = false;

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (i == 0 &&
          !line.toLowerCase().startsWith('zutat') &&
          !line.toLowerCase().startsWith('portion')) {
        title = line.replaceAll(RegExp(r'^[#*\s]+'), '');
        continue;
      }

      if (line.toLowerCase().contains('portion')) {
        final foundNum = int.tryParse(line.replaceAll(RegExp(r'[^\d]'), ''));
        if (foundNum != null && foundNum > 0) servings = foundNum;
        continue;
      }

      if (line.toLowerCase().startsWith('zutaten') ||
          line.toLowerCase().startsWith('ingredients')) {
        inIngredients = true;
        inInstructions = false;
        continue;
      }

      if (line.toLowerCase().startsWith('zubereitung') ||
          line.toLowerCase().startsWith('anleitung') ||
          line.toLowerCase().startsWith('instructions')) {
        inInstructions = true;
        inIngredients = false;
        continue;
      }

      // Ignore lines that just contain macros to avoid treating them as ingredients
      if (line.toLowerCase().contains(
        RegExp(
          r'^(kcal|kalorien|eiweiß|eiweiss|protein|kohlenhydrate|carbs|fett|fat)\b',
        ),
      )) {
        continue;
      }

      if (inInstructions) {
        instructions.add(line);
      } else if (inIngredients ||
          line.contains(
            RegExp(r'\d+\s*(g|ml|tl|el|kg|stück)', caseSensitive: false),
          )) {
        ingredientLines.add(line);
      } else if (ingredientLines.isEmpty) {
        // If we haven't found any section header, treat unknown lines as ingredients if they don't look like macros
        if (!line.toLowerCase().contains('kcal')) {
          ingredientLines.add(line);
        }
      }
    }

    if (ingredientLines.isEmpty) {
      ingredientLines = lines
          .skip(1)
          .where((l) => !l.toLowerCase().contains('kcal'))
          .toList();
    }

    return _buildRecipe(
      title,
      servings,
      ingredientLines,
      instructions,
      explicitCalories: kcal,
      explicitProtein: prot,
      explicitCarbs: carb,
      explicitFat: fat,
    );
  }

  static CookmateParsedRecipe _buildRecipe(
    String title,
    int servings,
    List<String> rawIngredients,
    List<String> instructions, {
    double? explicitCalories,
    double? explicitProtein,
    double? explicitCarbs,
    double? explicitFat,
  }) {
    final matches = rawIngredients
        .map((line) => _matchIngredient(line))
        .toList();

    return CookmateParsedRecipe(
      title: title,
      servings: servings > 0 ? servings : 4,
      ingredients: matches,
      instructions: instructions,
      explicitCalories: explicitCalories,
      explicitProtein: explicitProtein,
      explicitCarbs: explicitCarbs,
      explicitFat: explicitFat,
    );
  }

  static CookmateIngredientMatch _matchIngredient(String line) {
    final cleaned = line.replaceAll(RegExp(r'^[-*•\d+\.]+\s*'), '').trim();

    // Regex for parsing amount, unit, and name
    final match = RegExp(
      r'^(\d+[\.,]?\d*)\s*(g|ml|kg|l|el|tl|stück|stk|scheibe[n]?|portion[en]?|dose[n]?|becher)?\s*(.*)$',
      caseSensitive: false,
    ).firstMatch(cleaned);

    double amount = 100.0;
    String unit = 'g';
    String name = cleaned;

    if (match != null) {
      final amtStr = match.group(1)?.replaceAll(',', '.') ?? '100';
      amount = double.tryParse(amtStr) ?? 100.0;
      unit = (match.group(2) ?? 'g').toLowerCase();
      name = match.group(3)?.trim() ?? cleaned;

      if (name.startsWith('g ') || name.startsWith('ml ')) {
        name = name.substring(2).trim();
      }
    }

    if (unit == 'kg') {
      amount *= 1000;
      unit = 'g';
    } else if (unit == 'l') {
      amount *= 1000;
      unit = 'ml';
    } else if (unit == 'el') {
      amount *= 15;
      unit = 'g';
    } else if (unit == 'tl') {
      amount *= 5;
      unit = 'g';
    }

    // Match with Swiss Food Database & Swiss BLV references
    FoodItem? matched = _findSwissMatch(name);

    return CookmateIngredientMatch(
      rawText: line,
      amount: amount,
      unit: unit,
      ingredientName: name.isNotEmpty ? name : cleaned,
      matchedItem: matched,
    );
  }

  static FoodItem? _findSwissMatch(String query) {
    if (query.trim().isEmpty) return null;
    final lowerQuery = query.toLowerCase();

    // 1. Direct match in Swiss BLV database
    for (final item in SwissFoodDatabase.items) {
      final itemName = item.name.toLowerCase();
      if (itemName.contains(lowerQuery) ||
          lowerQuery.contains(
            itemName.replaceAll('schweizer ', '').replaceAll(' aop', ''),
          )) {
        return item;
      }
    }

    // 2. Keyword fallback matching for Swiss staples
    if (lowerQuery.contains('emmentaler') || lowerQuery.contains('käse')) {
      return SwissFoodDatabase.items.firstWhere((e) => e.id == 'ch_blv_1');
    }
    if (lowerQuery.contains('bündnerfleisch') ||
        lowerQuery.contains('trockenfleisch')) {
      return SwissFoodDatabase.items.firstWhere((e) => e.id == 'ch_blv_4');
    }
    if (lowerQuery.contains('müesli') || lowerQuery.contains('haferflocken')) {
      return SwissFoodDatabase.items.firstWhere((e) => e.id == 'ch_blv_5');
    }
    if (lowerQuery.contains('cervelat') || lowerQuery.contains('wurst')) {
      return SwissFoodDatabase.items.firstWhere((e) => e.id == 'ch_blv_6');
    }
    if (lowerQuery.contains('zopf') || lowerQuery.contains('brot')) {
      return SwissFoodDatabase.items.firstWhere((e) => e.id == 'ch_blv_11');
    }
    if (lowerQuery.contains('quark')) {
      return SwissFoodDatabase.items.firstWhere((e) => e.id == 'ch_blv_12');
    }
    if (lowerQuery.contains('apfel') || lowerQuery.contains('äpfel')) {
      return SwissFoodDatabase.items.firstWhere((e) => e.id == 'ch_blv_15');
    }
    if (lowerQuery.contains('birne') || lowerQuery.contains('birnen')) {
      return SwissFoodDatabase.items.firstWhere(
        (e) => e.id == 'ch_blv_fruit_birne_williams',
      );
    }
    if (lowerQuery.contains('kirsch') || lowerQuery.contains('chirse')) {
      return SwissFoodDatabase.items.firstWhere(
        (e) => e.id == 'ch_blv_fruit_kirsche_suess',
      );
    }
    if (lowerQuery.contains('zwetschg') || lowerQuery.contains('pflaum')) {
      return SwissFoodDatabase.items.firstWhere(
        (e) => e.id == 'ch_blv_fruit_zwetschge',
      );
    }
    if (lowerQuery.contains('erdbeer')) {
      return SwissFoodDatabase.items.firstWhere(
        (e) => e.id == 'ch_blv_fruit_erdbeere',
      );
    }
    if (lowerQuery.contains('himbeer')) {
      return SwissFoodDatabase.items.firstWhere(
        (e) => e.id == 'ch_blv_fruit_himbeere',
      );
    }
    if (lowerQuery.contains('brombeer')) {
      return SwissFoodDatabase.items.firstWhere(
        (e) => e.id == 'ch_blv_fruit_brombeere',
      );
    }
    if (lowerQuery.contains('heidelbeer') || lowerQuery.contains('blaubeer')) {
      return SwissFoodDatabase.items.firstWhere(
        (e) => e.id == 'ch_blv_fruit_heidelbeere',
      );
    }
    if (lowerQuery.contains('johannisbeer') ||
        lowerQuery.contains('meerträubli')) {
      return SwissFoodDatabase.items.firstWhere(
        (e) => e.id == 'ch_blv_fruit_johannisbeere_rot',
      );
    }
    if (lowerQuery.contains('aprikos') || lowerQuery.contains('marille')) {
      return SwissFoodDatabase.items.firstWhere(
        (e) => e.id == 'ch_blv_fruit_aprikose_wallis',
      );
    }
    if (lowerQuery.contains('marroni') || lowerQuery.contains('kastanie')) {
      return SwissFoodDatabase.items.firstWhere(
        (e) => e.id == 'ch_blv_fruit_marroni',
      );
    }
    if (lowerQuery.contains('traube') || lowerQuery.contains('chasselas')) {
      return SwissFoodDatabase.items.firstWhere(
        (e) => e.id == 'ch_blv_fruit_traube_weiss',
      );
    }
    if (lowerQuery.contains('rhabarber')) {
      return SwissFoodDatabase.items.firstWhere(
        (e) => e.id == 'ch_blv_fruit_rhabarber',
      );
    }
    if (lowerQuery.contains('rüebli') || lowerQuery.contains('karotte')) {
      return SwissFoodDatabase.items.firstWhere((e) => e.id == 'ch_blv_16');
    }

    // Default fallback: Generisches Lebensmittel mit geschätzten Nährwerten
    return FoodItem(
      id: 'cookmate_${query.hashCode}',
      name: query,
      brand: 'Cookmate Import',
      servingSize: 100,
      servingUnit: 'g',
      calories: 150,
      protein: 5.0,
      carbs: 15.0,
      fat: 6.0,
      dataSourceNote: '👨‍🍳 Cookmate Import (BLV Nährwertschätzung)',
    );
  }

  /// Official Swiss sample Cookmate export for demonstration.
  static const String sampleCookmateJson = '''
{
  "name": "Schweizer Älplermagronen (BLV Original)",
  "yield": 4,
  "ingredients": [
    "250g Magronen (Pennen / Teigwaren)",
    "400g Schweizer Festkochende Kartoffeln",
    "200g Schweizer Emmentaler AOP (gerieben)",
    "150ml Schweizer Rahm (Vollrahm)",
    "100g Zwiebeln (in Ringen angedünstet)",
    "200g Schweizer Apfelmus"
  ],
  "instructions": [
    "Kartoffeln schälen und in Würfel schneiden.",
    "Kartoffeln und Magronen im Salzwasser ca. 10 Minuten gar kochen.",
    "Abgiessen, lagenweise mit dem geriebenen Emmentaler AOP in einer Schüssel schichten.",
    "Heißen Rahm darüber giessen und mit den angedünsteten Zwiebelringen belegen.",
    "Zusammen mit dem frischen Schweizer Apfelmus servieren!"
  ]
}
''';
}
