import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/l10n/app_strings.dart';
import 'data/repositories/repositories.dart';
import 'state/journal_provider.dart';
import 'state/water_provider.dart';
import 'state/weight_provider.dart';
import 'state/food_search_provider.dart';
import 'state/recipe_provider.dart';
import 'state/profile_provider.dart';
import 'state/step_provider.dart';
import 'state/gamification_provider.dart';
import 'state/theme_settings_provider.dart';
import 'presentation/onboarding/welcome_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('de_DE', null);

  // Instantiate Repositories (Persistent SharedPreferences + Hybrid Open Food Facts API)
  final foodRepo = HybridFoodRepository();
  final journalRepo = PersistentJournalRepository();
  final waterRepo = PersistentWaterRepository();
  final weightRepo = PersistentWeightRepository();
  final recipeRepo = MockRecipeRepository();
  final userRepo = PersistentUserRepository();

  runApp(
    MultiProvider(
      providers: [
        // Repository Providers
        Provider<FoodRepository>.value(value: foodRepo),
        Provider<JournalRepository>.value(value: journalRepo),
        Provider<WaterRepository>.value(value: waterRepo),
        Provider<WeightRepository>.value(value: weightRepo),
        Provider<RecipeRepository>.value(value: recipeRepo),
        Provider<UserRepository>.value(value: userRepo),

        // State ChangeNotifiers
        ChangeNotifierProvider(
          create: (_) => JournalProvider(journalRepository: journalRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => WaterProvider(waterRepository: waterRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => WeightProvider(weightRepository: weightRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => FoodSearchProvider(foodRepository: foodRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => RecipeProvider(recipeRepository: recipeRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => ProfileProvider(userRepository: userRepo),
        ),
        ChangeNotifierProvider(create: (_) => StepProvider()),
        ChangeNotifierProvider(create: (_) => GamificationProvider()),
        ChangeNotifierProvider(create: (_) => ThemeSettingsProvider()),
      ],
      child: const NutriPointsApp(),
    ),
  );
}

class NutriPointsApp extends StatelessWidget {
  const NutriPointsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const WelcomeScreen(),
    );
  }
}
