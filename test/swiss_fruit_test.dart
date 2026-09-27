import 'package:flutter_test/flutter_test.dart';
import 'package:yazio/data/mock/swiss_food_database.dart';
import 'package:yazio/data/repositories/repositories.dart';
import 'package:yazio/state/food_search_provider.dart';

void main() {
  group('Swiss Fruit Database Tests', () {
    late MockFoodRepository foodRepository;
    late FoodSearchProvider foodSearchProvider;

    setUp(() {
      foodRepository = MockFoodRepository();
      foodSearchProvider = FoodSearchProvider(foodRepository: foodRepository);
    });

    test('Swiss Food Database contains all essential Swiss domestic fruits', () {
      final fruits = SwissFoodDatabase.items.where((item) => item.id.startsWith('ch_blv_fruit_') || item.id == 'ch_blv_15').toList();
      
      expect(fruits.length, greaterThanOrEqualTo(25));
      
      for (final fruit in fruits) {
        expect(fruit.name, contains('Schweizer'));
        expect(fruit.brand, contains('Schweiz'));
        expect(fruit.calories, greaterThan(0));
        expect(fruit.carbs, greaterThanOrEqualTo(0));
      }
    });

    test('Search finds specific Swiss fruits by name', () async {
      await foodSearchProvider.search('Zwetschgen');
      expect(foodSearchProvider.searchResults.any((item) => item.name.contains('Fellenberg Zwetschgen')), isTrue);

      await foodSearchProvider.search('Walliser Aprikosen');
      expect(foodSearchProvider.searchResults.any((item) => item.name.contains('Walliser Aprikosen')), isTrue);

      await foodSearchProvider.search('Williams Birne');
      expect(foodSearchProvider.searchResults.any((item) => item.name.contains('Williams Birne')), isTrue);

      await foodSearchProvider.search('Erdbeeren');
      expect(foodSearchProvider.searchResults.any((item) => item.name.contains('Schweizer Erdbeeren')), isTrue);

      await foodSearchProvider.search('Tessiner');
      expect(foodSearchProvider.searchResults.any((item) => item.name.contains('Tessiner Edelkastanien')), isTrue);
    });
  });
}
