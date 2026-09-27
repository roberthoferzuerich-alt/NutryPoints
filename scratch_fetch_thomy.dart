import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final query = "Thomy";
  final uri = Uri.parse(
    'https://world.openfoodfacts.org/cgi/search.pl?search_terms=${Uri.encodeComponent(query)}&search_simple=1&action=process&json=1&page_size=100&cc=ch&lc=de',
  );

  final client = HttpClient();
  final request = await client.getUrl(uri);
  request.headers.set(
    'User-Agent',
    'NutriPointsApp/1.0 (contact@nutripoints.app)',
  );
  final response = await request.close().timeout(const Duration(seconds: 10));

  if (response.statusCode == 200) {
    final body = await response.transform(utf8.decoder).join();
    final json = jsonDecode(body) as Map<String, dynamic>;
    final products = json['products'] as List<dynamic>? ?? [];

    print('import \'../models/models.dart\';\n');
    print('class ThomyDatabase {');
    print('  static const List<FoodItem> items = [');

    int count = 0;
    for (var p in products) {
      final pMap = p as Map<String, dynamic>;

      final name =
          (pMap['product_name_de'] ??
                  pMap['product_name'] ??
                  pMap['generic_name'] ??
                  '')
              as String;
      if (name.trim().isEmpty) continue;

      final brand = (pMap['brands'] ?? '') as String;
      if (!brand.toLowerCase().contains('thomy')) continue;

      final barcode = (pMap['code'] ?? '') as String;
      final imageUrl =
          (pMap['image_front_small_url'] ?? pMap['image_url']) as String?;

      final nutriments = (pMap['nutriments'] ?? {}) as Map<String, dynamic>;

      double parseDouble(String key) {
        final val = nutriments[key] ?? nutriments['${key}_100g'] ?? 0.0;
        if (val is Object && val.runtimeType.toString().contains('int'))
          return (val as int).toDouble();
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
      final sodium = parseDouble('sodium') * 1000;
      final calcium = parseDouble('calcium') * 1000;
      final iron = parseDouble('iron') * 1000;
      final magnesium = parseDouble('magnesium') * 1000;
      final potassium = parseDouble('potassium') * 1000;

      final c = calories > 0 ? calories : (protein * 4 + carbs * 4 + fat * 9);
      if (c == 0 && protein == 0 && carbs == 0 && fat == 0) continue;

      String escape(String s) => s.replaceAll("'", "\\'").replaceAll('\n', ' ');

      print('    FoodItem(');
      print('      id: \'thomy_${count}\',');
      print('      name: \'${escape(name)}\',');
      print('      brand: \'${escape(brand)}\',');
      if (barcode.isNotEmpty) print('      barcode: \'$barcode\',');
      print('      servingSize: 100.0,');
      print('      servingUnit: \'g\',');
      print('      calories: $c,');
      print('      protein: $protein,');
      print('      carbs: $carbs,');
      print('      fat: $fat,');
      if (fiber > 0) print('      fiber: $fiber,');
      if (sugar > 0) print('      sugar: $sugar,');
      if (saturatedFat > 0) print('      saturatedFat: $saturatedFat,');
      if (salt > 0) print('      salt: $salt,');
      if (sodium > 0) print('      sodium: $sodium,');
      if (calcium > 0) print('      calcium: $calcium,');
      if (iron > 0) print('      iron: $iron,');
      if (magnesium > 0) print('      magnesium: $magnesium,');
      if (potassium > 0) print('      potassium: $potassium,');
      if (imageUrl != null) print('      imageUrl: \'${escape(imageUrl)}\',');
      print('      dataSourceNote: \'🌐 Open Food Facts (Schweiz)\',');
      print('    ),');

      count++;
    }

    print('  ];');
    print('}');
  }
}
