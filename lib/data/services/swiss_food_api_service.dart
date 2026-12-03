import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/models.dart';

/// Service zur Anbindung an die offizielle Schweizer Nährwertdatenbank API (FoodCASE)
class SwissFoodApiService {
  static const String _baseUrl =
      'https://api.webapp.prod.blv.foodcase-services.com/BLV_WebApp_WS/webresources/BLV-api';
  HttpClient? _client;
  HttpClient get _httpClient => _client ??= HttpClient();

  /// Sucht Lebensmittel über die API (sucht zuerst IDs, lädt dann Details)
  Future<List<FoodItem>> searchFoods(
    String query, {
    String language = 'de',
    int limit = 5,
  }) async {
    if (kIsWeb || query.trim().isEmpty) return [];

    try {
      // 1. Suche nach Lebensmitteln, um die DBIDs zu erhalten
      final searchUri = Uri.parse(
        '$_baseUrl/foods?search=${Uri.encodeComponent(query)}&lang=$language&limit=$limit',
      );
      final searchReq = await _httpClient.getUrl(searchUri);
      searchReq.headers.set('Accept', 'application/json');
      final searchRes = await searchReq.close().timeout(
        const Duration(seconds: 10),
      );

      if (searchRes.statusCode != 200) return [];

      final searchBody = await searchRes.transform(utf8.decoder).join();
      final searchJson = jsonDecode(searchBody);

      if (searchJson is! List) return [];

      final List<FoodItem> results = [];

      // 2. Lade Nährwertdetails für jedes gefundene Lebensmittel herunter
      for (var item in searchJson) {
        if (item is Map<String, dynamic> && item['id'] != null) {
          final dbid = item['id'];
          final foodDetails = await _fetchFoodDetails(dbid, language);
          if (foodDetails != null) {
            results.add(foodDetails);
          }
        }
      }
      return results;
    } catch (e) {
      print('Fehler bei der Swiss Food API: $e');
    }
    return [];
  }

  Future<FoodItem?> _fetchFoodDetails(int dbid, String language) async {
    if (kIsWeb) return null;
    try {
      final detailUri = Uri.parse('$_baseUrl/food/$dbid?lang=$language');
      final req = await _httpClient.getUrl(detailUri);
      req.headers.set('Accept', 'application/json');
      final res = await req.close().timeout(const Duration(seconds: 10));

      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        final json = jsonDecode(body);
        if (json is Map<String, dynamic>) {
          return _parseFoodItem(json);
        }
      }
    } catch (e) {
      print('Fehler beim Laden der Details für $dbid: $e');
    }
    return null;
  }

  FoodItem _parseFoodItem(Map<String, dynamic> item) {
    final values = item['values'] as List<dynamic>? ?? [];

    double getNutrient(List<String> keywords) {
      for (var v in values) {
        if (v is Map<String, dynamic> && v['component'] != null) {
          final comp = v['component'] as Map<String, dynamic>;
          final name = comp['name']?.toString().toLowerCase() ?? '';
          if (keywords.any((k) => name.contains(k))) {
            return (v['value'] as num?)?.toDouble() ?? 0.0;
          }
        }
      }
      return 0.0;
    }

    final name = item['name']?.toString() ?? 'Unbekannt';

    return FoodItem(
      id: 'sfd_${item['id']}',
      name: name,
      brand: 'Schweizer Nährwertdatenbank (BLV)',
      servingSize: 100.0,
      servingUnit: 'g',
      calories: getNutrient([
        'energie, kalorien',
        'energie, kilocalories',
        'energy, kilocalories',
      ]),
      protein: getNutrient(['protein', 'eiweiß', 'eiweiss']),
      carbs: getNutrient(['kohlenhydrate', 'carbohydrate']),
      fat: getNutrient(['fett, total', 'fett', 'fat']),
      sugar: getNutrient(['zucker', 'sugar']),
      fiber: getNutrient(['nahrungsfasern', 'ballaststoffe', 'fibre', 'fiber']),
      dataSourceNote: '🇨🇭 BLV Swiss Food Database',
    );
  }
}
