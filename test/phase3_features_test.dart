import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yazio/data/models/models.dart';
import 'package:yazio/data/services/local_storage_service.dart';
import 'package:yazio/data/services/nutrition_trends_service.dart';
import 'package:yazio/state/gamification_provider.dart';
import 'package:yazio/state/meal_plan_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MealPlanProvider & Einkaufsliste', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('plant Mahlzeiten und generiert kategorisierte Einkaufsliste', () async {
      final provider = MealPlanProvider();
      await provider.loadData();

      await provider.addPlannedMeal(
        weekday: 1,
        mealType: MealType.lunch,
        title: 'Lachs-Bowl',
        calories: 620,
        ingredients: ['Lachs', 'Brokkoli', 'Reis'],
      );
      expect(provider.mealsForDay(1).length, 1);

      final added = await provider.generateShoppingListFromPlan();
      expect(added, 3);
      expect(provider.uncheckedShoppingCount, 3);

      expect(
        MealPlanProvider.categorizeIngredient('Brokkoli'),
        'Obst & Gemüse',
      );
      expect(
        MealPlanProvider.categorizeIngredient('Lachs'),
        'Fleisch, Fisch & Protein',
      );

      final firstId = provider.shoppingList.first.id;
      await provider.toggleShoppingItem(firstId);
      expect(provider.uncheckedShoppingCount, 2);

      await provider.clearCheckedItems();
      expect(provider.shoppingList.length, 2);
    });
  });

  group('GamificationProvider Weekly Challenges', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('schließt Wochen-Challenge ab und vergibt NutriPoints', () async {
      final gami = GamificationProvider();
      await gami.init();
      final initialPoints = gami.points;

      await gami.incrementChallenge('ch_fasting_3', by: 3);
      expect(gami.completedChallengesCount, 1);
      expect(gami.points, initialPoints + 60);
    });
  });

  group('NutritionTrendsService', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('berechnet 7-Tage-Durchschnitte und Mikronährstoff-Werte', () async {
      final storage = LocalStorageService();
      final item = const FoodItem(
        id: 't1',
        name: 'Test-Mahlzeit',
        servingSize: 100,
        servingUnit: 'g',
        calories: 500,
        protein: 30,
        carbs: 50,
        fat: 15,
        vitaminC: 55,
      );
      final day = DateTime(2026, 12, 3);
      await storage.saveJournalEntries('2026-12-03', [
        FoodEntry(
          id: 'e1',
          foodItem: item,
          amount: 100,
          mealType: MealType.lunch,
          timestamp: day,
        ),
      ]);

      final service = NutritionTrendsService(storage: storage);
      final report = await service.buildReport(
        days: 7,
        goals: const NutritionGoals(),
        endDate: day,
      );

      expect(report.trackedDaysCount, 1);
      expect(report.avgCalories, closeTo(500, 0.1));
      expect(report.avgProtein, closeTo(30, 0.1));
      final vitC = report.micronutrients.firstWhere((m) => m.name == 'Vitamin C');
      expect(vitC.average, closeTo(55, 0.1));
      expect(vitC.percent, 50);
    });
  });
}
