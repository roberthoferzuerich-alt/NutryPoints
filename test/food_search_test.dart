import 'package:flutter_test/flutter_test.dart';
import 'package:yazio/data/repositories/repositories.dart';
import 'package:yazio/state/food_search_provider.dart';

void main() {
  group('Food Search & AI Parsing Tests', () {
    late MockFoodRepository foodRepository;
    late FoodSearchProvider foodSearchProvider;

    setUp(() {
      foodRepository = MockFoodRepository();
      foodSearchProvider = FoodSearchProvider(foodRepository: foodRepository);
    });

    test('search finds Oberschiene, gefüllte Oberschiene, and Gusgus', () async {
      await foodSearchProvider.search('Oberschiene');
      expect(foodSearchProvider.searchResults.length, greaterThanOrEqualTo(2));
      expect(foodSearchProvider.searchResults.any((item) => item.name.contains('Oberschiene')), isTrue);

      await foodSearchProvider.search('Gusgus');
      expect(foodSearchProvider.searchResults.length, greaterThanOrEqualTo(1));
      expect(foodSearchProvider.searchResults.any((item) => item.name.contains('Gusgus')), isTrue);
    });

    test('AI meal parser identifies Oberschiene, gefüllte Oberschiene, and Gusgus', () async {
      final results = await foodSearchProvider.parseAiMeal('200g Gusgus mit 150g gefüllte Oberschiene');
      expect(results.length, greaterThanOrEqualTo(2));
      expect(results.any((r) => r.foodItem.name.contains('Gusgus')), isTrue);
      expect(results.any((r) => r.foodItem.name.contains('Gefüllte Aubergine')), isTrue);
    });
  });
}
