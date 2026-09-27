import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:yazio/data/repositories/repositories.dart';
import 'package:yazio/main.dart';
import 'package:yazio/state/journal_provider.dart';
import 'package:yazio/state/water_provider.dart';
import 'package:yazio/state/weight_provider.dart';
import 'package:yazio/state/food_search_provider.dart';
import 'package:yazio/state/recipe_provider.dart';
import 'package:yazio/state/profile_provider.dart';

void main() {
  testWidgets('NutriPoints app smoke test', (WidgetTester tester) async {
    await initializeDateFormatting('de_DE', null);
    final foodRepo = MockFoodRepository();
    final journalRepo = MockJournalRepository();
    final waterRepo = MockWaterRepository();
    final weightRepo = MockWeightRepository();
    final recipeRepo = MockRecipeRepository();
    final userRepo = MockUserRepository();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<FoodRepository>.value(value: foodRepo),
          Provider<JournalRepository>.value(value: journalRepo),
          Provider<WaterRepository>.value(value: waterRepo),
          Provider<WeightRepository>.value(value: weightRepo),
          Provider<RecipeRepository>.value(value: recipeRepo),
          Provider<UserRepository>.value(value: userRepo),
          ChangeNotifierProvider(create: (_) => JournalProvider(journalRepository: journalRepo)),
          ChangeNotifierProvider(create: (_) => WaterProvider(waterRepository: waterRepo)),
          ChangeNotifierProvider(create: (_) => WeightProvider(weightRepository: weightRepo)),
          ChangeNotifierProvider(create: (_) => FoodSearchProvider(foodRepository: foodRepo)),
          ChangeNotifierProvider(create: (_) => RecipeProvider(recipeRepository: recipeRepo)),
          ChangeNotifierProvider(create: (_) => ProfileProvider(userRepository: userRepo)),
        ],
        child: const NutriPointsApp(),
      ),
    );

    expect(find.text('Nutri Points'), findsOneWidget);
    expect(find.text('Ohne Konto starten'), findsOneWidget);
  });
}
