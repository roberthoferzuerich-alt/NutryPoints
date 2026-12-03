import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yazio/data/models/fasting_session.dart';
import 'package:yazio/data/models/models.dart';
import 'package:yazio/state/fasting_provider.dart';
import 'package:yazio/state/meal_template_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MealTemplateProvider', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('erstellt, benennt um und löscht Mahlzeiten-Vorlagen persistent', () async {
      final provider = MealTemplateProvider();
      await provider.loadTemplates();

      final item = const FoodItem(
        id: 'f1',
        name: 'Haferflocken',
        servingSize: 100,
        servingUnit: 'g',
        calories: 370,
        protein: 13.5,
        carbs: 59,
        fat: 7,
      );
      final entry = FoodEntry(
        id: 'e1',
        foodItem: item,
        amount: 50,
        mealType: MealType.breakfast,
        timestamp: DateTime(2026, 12, 3),
      );

      final created = await provider.createFromEntries(
        name: 'Standard-Frühstück',
        defaultMealType: MealType.breakfast,
        entries: [entry],
      );

      expect(provider.templates.length, 1);
      expect(created.totalCalories, closeTo(185, 0.1));

      await provider.renameTemplate(created.id, 'Power-Müsli');
      expect(provider.templates.first.name, 'Power-Müsli');

      // Reload from SharedPreferences
      final reloaded = MealTemplateProvider();
      await reloaded.loadTemplates();
      expect(reloaded.templates.length, 1);
      expect(reloaded.templates.first.name, 'Power-Müsli');

      await provider.deleteTemplate(created.id);
      expect(provider.templates, isEmpty);
    });
  });

  group('FastingProvider & FastingPhaseInfo', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('startet und beendet Fasten-Sessions und speichert Historie', () async {
      final provider = FastingProvider();
      await provider.loadState();

      await provider.selectPlan(FastingPlan.f16_8);
      expect(provider.selectedPlan, FastingPlan.f16_8);
      expect(provider.isFasting, false);

      final start = DateTime.now().subtract(const Duration(hours: 17));
      await provider.startFasting(startTime: start);
      expect(provider.isFasting, true);
      expect(provider.activeSession!.progress(), 1.0);
      expect(provider.activeSession!.goalReached, true);

      final finished = await provider.stopFasting();
      expect(finished, isNotNull);
      expect(provider.isFasting, false);
      expect(provider.history.length, 1);
      expect(provider.completedSessionsCount, 1);
    });

    test('ordnet Stoffwechselphasen korrekt nach Dauer zu', () {
      expect(
        FastingPhaseInfo.forElapsed(const Duration(hours: 2)).title,
        'Verdauungsphase',
      );
      expect(
        FastingPhaseInfo.forElapsed(const Duration(hours: 8)).title,
        'Blutzucker stabilisiert sich',
      );
      expect(
        FastingPhaseInfo.forElapsed(const Duration(hours: 14)).title,
        'Fettverbrennung aktiv',
      );
      expect(
        FastingPhaseInfo.forElapsed(const Duration(hours: 17)).title,
        'Autophagie & Zellreinigung',
      );
    });
  });
}
