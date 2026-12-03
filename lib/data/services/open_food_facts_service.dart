import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/models.dart';

/// Service for fetching real food items and nutritional values from Open Food Facts API.
class OpenFoodFactsService {
  HttpClient? _client;
  HttpClient get _httpClient => _client ??= HttpClient();

  /// Search Open Food Facts database by product name query
  Future<List<FoodItem>> searchFoods(String query) async {
    if (kIsWeb || query.trim().isEmpty) return [];

    try {
      final uri = Uri.parse(
        'https://world.openfoodfacts.org/cgi/search.pl?search_terms=${Uri.encodeComponent(query)}&search_simple=1&action=process&json=1&page_size=40&cc=ch&lc=de',
      );

      final request = await _httpClient.getUrl(uri);
      request.headers.set('User-Agent', 'NutriPointsApp/1.0 (contact@nutripoints.app)');
      final response = await request.close().timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final body = await response.transform(utf8.decoder).join();
        final json = jsonDecode(body) as Map<String, dynamic>;
        final products = json['products'] as List<dynamic>? ?? [];

        return products.map((p) => _parseProduct(p as Map<String, dynamic>)).whereType<FoodItem>().toList();
      }
    } catch (_) {
      // Return empty list on network failure or timeout
    }
    return [];
  }

  /// Find product by barcode number from Open Food Facts
  Future<FoodItem?> findByBarcode(String barcode) async {
    if (kIsWeb || barcode.trim().isEmpty) return null;

    try {
      final uri = Uri.parse('https://world.openfoodfacts.org/api/v2/product/$barcode.json');
      final request = await _httpClient.getUrl(uri);
      request.headers.set('User-Agent', 'NutriPointsApp/1.0 (contact@nutripoints.app)');
      final response = await request.close().timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final body = await response.transform(utf8.decoder).join();
        final json = jsonDecode(body) as Map<String, dynamic>;
        if (json['status'] == 1 && json['product'] != null) {
          return _parseProduct(json['product'] as Map<String, dynamic>);
        }
      }
    } catch (_) {
      // Fallback
    }
    return null;
  }

  FoodItem? _parseProduct(Map<String, dynamic> p) {
    try {
      final name = (p['product_name_de'] ?? p['product_name'] ?? p['generic_name'] ?? '') as String;
      if (name.trim().isEmpty) return null;

      final brand = (p['brands'] ?? '') as String;
      final barcode = (p['code'] ?? '') as String;
      final imageUrl = (p['image_front_small_url'] ?? p['image_url']) as String?;

      final nutriments = (p['nutriments'] ?? {}) as Map<String, dynamic>;

      double parseDouble(String key) {
        final val = nutriments[key] ?? nutriments['${key}_100g'] ?? 0.0;
        if (val is Object && val.runtimeType.toString().contains('int')) return (val as int).toDouble();
        if (val is double) return val;
        if (val is num) return val.toDouble();
        if (val is String) return double.tryParse(val) ?? 0.0;
        return 0.0;
      }

      final calories = parseDouble('energy-kcal');
      final protein = parseDouble('proteins');
      final carbs = parseDouble('carbohydrates');
      final fat = parseDouble('fat');
      final fiber = parseDouble('fiber');
      final sugar = parseDouble('sugars');
      final saturatedFat = parseDouble('saturated-fat');
      final salt = parseDouble('salt');
      final sodium = parseDouble('sodium') * 1000; // convert g to mg
      final calcium = parseDouble('calcium') * 1000;
      final iron = parseDouble('iron') * 1000;
      final magnesium = parseDouble('magnesium') * 1000;
      final potassium = parseDouble('potassium') * 1000;

      return FoodItem(
        id: barcode.isNotEmpty ? 'off_$barcode' : 'off_${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        brand: brand.isNotEmpty ? brand : null,
        barcode: barcode.isNotEmpty ? barcode : null,
        servingSize: 100.0,
        servingUnit: 'g',
        calories: calories > 0 ? calories : (protein * 4 + carbs * 4 + fat * 9),
        protein: protein,
        carbs: carbs,
        fat: fat,
        fiber: fiber,
        sugar: sugar,
        saturatedFat: saturatedFat,
        salt: salt,
        sodium: sodium,
        calcium: calcium,
        iron: iron,
        magnesium: magnesium,
        potassium: potassium,
        imageUrl: imageUrl,
        dataSourceNote: '🌐 Open Food Facts (Schweiz)',
      );
    } catch (_) {
      return null;
    }
  }
}
