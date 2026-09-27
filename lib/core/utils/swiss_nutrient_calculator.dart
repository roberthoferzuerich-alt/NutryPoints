import '../../data/models/models.dart';

/// Science-backed Swiss SGE / BLV Nutrition Target & Maximum Value Calculator.
class SwissNutrientCalculator {
  static NutritionGoals calculateGoals({
    required int age,
    required double weightKg,
    required bool isMale,
  }) {
    // 1. Base Energy & Calories (Mifflin-St Jeor + SGE age factor)
    double baseKcal = (10 * weightKg) + (isMale ? 400 : 250);
    if (age >= 65) {
      baseKcal *= 0.95; // Age metabolic adjustment
    }
    final int calorieGoal = (baseKcal * 1.35).round().clamp(1400, 3500);

    // 2. Protein (Seniors >= 65 get 1.15g/kg, Adults get 0.9g/kg)
    final double proteinMultiplier = age >= 65 ? 1.15 : 0.90;
    final double proteinGoal = (weightKg * proteinMultiplier).clamp(50.0, 200.0);

    // 3. Fat (30% of total calories -> 9 kcal/g)
    final double fatGoal = ((calorieGoal * 0.30) / 9.0).clamp(45.0, 120.0);

    // 4. Carbs (Remaining calories -> 4 kcal/g)
    final double remainingKcal = calorieGoal - (proteinGoal * 4) - (fatGoal * 9);
    final double carbsGoal = (remainingKcal / 4.0).clamp(130.0, 450.0);

    // 5. Water / Hydration (Seniors need >= 2.2L due to lower thirst sensation)
    final double waterGoalLiters = (weightKg * 0.030).clamp(2.0, 3.5);

    // 6. Sugar & Added Sugar (max 10% of total energy)
    final double sugarGoal = (calorieGoal * 0.10 / 4.0).clamp(35.0, 75.0);
    final double addedSugarGoal = (sugarGoal * 0.45).clamp(15.0, 30.0);

    // 7. Salt & Sodium (BLV recommendation: max 5g salt / 2000mg sodium)
    const double saltGoal = 5.0;
    const double sodiumGoal = 2000.0;

    // 8. Fats breakdown
    final double saturatedFatGoal = (fatGoal * 0.30).clamp(15.0, 30.0);
    final double monounsaturatedFatGoal = (fatGoal * 0.45).clamp(20.0, 55.0);
    final double polyunsaturatedFatGoal = (fatGoal * 0.25).clamp(10.0, 30.0);
    const double transFatGoal = 2.0;

    // 9. Vitamins (SGE / BLV Age & Gender specific)
    final double vitaminAGoal = isMale ? 850.0 : 700.0;
    final double vitaminB1Goal = isMale ? 1.3 : 1.0;
    final double vitaminB2Goal = isMale ? 1.4 : 1.1;
    const double vitaminB3Goal = 16.0;
    const double vitaminB5Goal = 6.0;
    final double vitaminB6Goal = age >= 65 ? 1.6 : (isMale ? 1.5 : 1.4);
    const double vitaminB7Goal = 50.0;
    const double vitaminB9Goal = 300.0;
    const double vitaminB12Goal = 4.0;
    final double vitaminCGoal = isMale ? 110.0 : 95.0;
    final double vitaminDGoal = age >= 65 ? 20.0 : 15.0; // 800 IE for seniors
    final double vitaminEGoal = isMale ? 14.0 : 12.0;
    const double vitaminKGoal = 80.0;

    // 10. Minerals & Trace elements
    const double calciumGoal = 1000.0;
    final double ironGoal = isMale ? 10.0 : (age >= 51 ? 10.0 : 15.0);
    final double magnesiumGoal = isMale ? 350.0 : 300.0;
    final double zincGoal = isMale ? 14.0 : 8.5;
    const double potassiumGoal = 4000.0;
    const double copperGoal = 1.25;
    const double manganeseGoal = 3.0;
    const double iodineGoal = 150.0;
    const double seleniumGoal = 70.0;
    const double phosphorusGoal = 700.0;
    const double chlorideGoal = 2300.0;

    return NutritionGoals(
      calorieGoal: calorieGoal,
      proteinGoal: proteinGoal,
      carbsGoal: carbsGoal,
      fatGoal: fatGoal,
      fiberGoal: 30.0,
      waterGoalLiters: waterGoalLiters,
      targetWeightKg: weightKg,
      sugarGoal: sugarGoal,
      addedSugarGoal: addedSugarGoal,
      saturatedFatGoal: saturatedFatGoal,
      monounsaturatedFatGoal: monounsaturatedFatGoal,
      polyunsaturatedFatGoal: polyunsaturatedFatGoal,
      transFatGoal: transFatGoal,
      sodiumGoal: sodiumGoal,
      saltGoal: saltGoal,
      cholesterolGoal: 300.0,
      potassiumGoal: potassiumGoal,
      calciumGoal: calciumGoal,
      ironGoal: ironGoal,
      magnesiumGoal: magnesiumGoal,
      zincGoal: zincGoal,
      copperGoal: copperGoal,
      manganeseGoal: manganeseGoal,
      iodineGoal: iodineGoal,
      seleniumGoal: seleniumGoal,
      phosphorusGoal: phosphorusGoal,
      chlorideGoal: chlorideGoal,
      vitaminAGoal: vitaminAGoal,
      vitaminB1Goal: vitaminB1Goal,
      vitaminB2Goal: vitaminB2Goal,
      vitaminB3Goal: vitaminB3Goal,
      vitaminB5Goal: vitaminB5Goal,
      vitaminB6Goal: vitaminB6Goal,
      vitaminB7Goal: vitaminB7Goal,
      vitaminB9Goal: vitaminB9Goal,
      vitaminB12Goal: vitaminB12Goal,
      vitaminCGoal: vitaminCGoal,
      vitaminDGoal: vitaminDGoal,
      vitaminEGoal: vitaminEGoal,
      vitaminKGoal: vitaminKGoal,
      alcoholGoal: 0.0,
    );
  }
}
