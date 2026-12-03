import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/l10n/app_strings.dart';
import 'l10n/app_localizations.dart';
import 'data/repositories/repositories.dart';
import 'data/services/database_migration_service.dart';
import 'state/journal_provider.dart';
import 'state/water_provider.dart';
import 'state/weight_provider.dart';
import 'state/food_search_provider.dart';
import 'state/recipe_provider.dart';
import 'state/profile_provider.dart';
import 'state/step_provider.dart';
import 'state/gamification_provider.dart';
import 'state/theme_settings_provider.dart';
import 'state/meal_template_provider.dart';
import 'state/fasting_provider.dart';
import 'state/meal_plan_provider.dart';
import 'state/reminder_settings_provider.dart';
import 'presentation/onboarding/welcome_screen.dart';
import 'features/releases/screens/release_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await initializeDateFormatting('de_DE', null);
  } catch (_) {
    // Fallback if locale data initialization fails on web
  }

  // Trigger one-time background migration to local SQLite on mobile/desktop
  if (!kIsWeb) {
    DatabaseMigrationService().migrateIfNeeded().catchError(
      (_) => const MigrationResult(
        alreadyMigrated: false,
        migratedRecords: 0,
        tableCounts: {},
      ),
    );
  }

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
        ChangeNotifierProvider(create: (_) => MealTemplateProvider()),
        ChangeNotifierProvider(create: (_) => FastingProvider()),
        ChangeNotifierProvider(create: (_) => MealPlanProvider()),
        ChangeNotifierProvider(create: (_) => ReminderSettingsProvider()),
      ],
      child: const NutriPointsApp(),
    ),
  );
}

class NutriPointsApp extends StatelessWidget {
  const NutriPointsApp({super.key});

  bool _isReleaseRoute(String? routeName) {
    final uri = Uri.tryParse(routeName ?? '');
    if (uri != null) {
      if (uri.path == ReleaseScreen.routeName ||
          uri.path.endsWith(ReleaseScreen.routeName) ||
          uri.queryParameters['view'] == 'releases') {
        return true;
      }
    }
    final baseUri = Uri.base;
    if (baseUri.queryParameters['view'] == 'releases' ||
        baseUri.fragment == ReleaseScreen.routeName ||
        baseUri.fragment == 'releases') {
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeSettingsProvider>(
      builder: (context, themeProvider, _) {
        return MaterialApp(
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          locale: themeProvider.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          onGenerateInitialRoutes: (initialRoute) {
            final homeRoute = MaterialPageRoute<void>(
              settings: const RouteSettings(name: '/'),
              builder: (_) => const WelcomeScreen(),
            );
            if (_isReleaseRoute(initialRoute)) {
              return [
                homeRoute,
                MaterialPageRoute<void>(
                  settings: const RouteSettings(name: ReleaseScreen.routeName),
                  builder: (_) => const ReleaseScreen(),
                ),
              ];
            }
            return [homeRoute];
          },
          onGenerateRoute: (settings) {
            if (_isReleaseRoute(settings.name)) {
              return MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => const ReleaseScreen(),
              );
            }
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => const WelcomeScreen(),
            );
          },
        );
      },
    );
  }
}
