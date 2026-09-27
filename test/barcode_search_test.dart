import 'package:flutter_test/flutter_test.dart';
import 'package:yazio/data/repositories/repositories.dart';
import 'package:yazio/state/food_search_provider.dart';

void main() {
  group('Barcode Search Provider Tests', () {
    late MockFoodRepository foodRepository;
    late FoodSearchProvider foodSearchProvider;

    setUp(() {
      foodRepository = MockFoodRepository();
      foodSearchProvider = FoodSearchProvider(foodRepository: foodRepository);
    });

    test('scanBarcode returns valid Haferflocken food item for barcode 4000540001002', () async {
      final foodItem = await foodSearchProvider.scanBarcode('4000540001002');
      expect(foodItem, isNotNull);
      expect(foodItem!.name, contains('Haferflocken'));
      expect(foodItem.barcode, equals('4000540001002'));
    });

    test('scanBarcode returns valid Magerquark food item for barcode 4337256123456', () async {
      final foodItem = await foodSearchProvider.scanBarcode('4337256123456');
      expect(foodItem, isNotNull);
      expect(foodItem!.name, contains('Magerquark'));
      expect(foodItem.barcode, equals('4337256123456'));
    });

    test('scanBarcode returns null for unknown non-existent barcode in mock repo', () async {
      final foodItem = await foodSearchProvider.scanBarcode('0000000000000');
      expect(foodItem, isNull);
    });

    test('checkLocalFoodExists detects existing food by barcode or name', () async {
      final existingByBarcode = await foodSearchProvider.checkLocalFoodExists(barcode: '4000540001002');
      expect(existingByBarcode, isNotNull);
      expect(existingByBarcode!.barcode, equals('4000540001002'));

      final existingByName = await foodSearchProvider.checkLocalFoodExists(name: 'Magerquark');
      expect(existingByName, isNotNull);

      final nonExistent = await foodSearchProvider.checkLocalFoodExists(barcode: '9999999999999');
      expect(nonExistent, isNull);
    });

    test('importFoodToDatabase saves new scanned item to database', () async {
      final scannedItem = await foodSearchProvider.scanBarcode('4000540001002');
      expect(scannedItem, isNotNull);

      final imported = await foodSearchProvider.importFoodToDatabase(scannedItem!);
      expect(imported.name, equals(scannedItem.name));

      final checkImported = await foodSearchProvider.checkLocalFoodExists(barcode: scannedItem.barcode);
      expect(checkImported, isNotNull);
    });
  });
}
