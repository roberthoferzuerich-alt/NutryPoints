import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/custom_button.dart';
import '../../data/models/models.dart';
import '../../state/journal_provider.dart';
import '../../state/profile_provider.dart';
import '../food_entry/food_search_screen.dart';
import '../food_entry/edit_food_entry_dialog.dart';
import 'nutrient_meal_breakdown_screen.dart';

/// Screen displaying the daily detailed breakdown (Ziel, Mahlzeiten, Nährwerte, Vitamine & Mineralstoffe).
class HeuteDetailsScreen extends StatefulWidget {
  const HeuteDetailsScreen({super.key});

  @override
  State<HeuteDetailsScreen> createState() => _HeuteDetailsScreenState();
}

class _HeuteDetailsScreenState extends State<HeuteDetailsScreen> {
  MealType _selectedMeal = MealType.breakfast;

  void _openFoodSearch(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FoodSearchScreen(targetMealType: _selectedMeal),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final journal = context.watch<JournalProvider>();
    final profile = context.watch<ProfileProvider>();
    final goals = profile.goals;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          AppStrings.navHeute,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.only(
              left: 16.0,
              right: 16.0,
              top: 8.0,
              bottom:
                  MediaQuery.of(context).padding.bottom +
                  90.0, // Space for sticky bottom button + system gesture bar
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // SECTION 1: ZIEL
                const Text(
                  'Ziel',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                CustomCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      _GoalProgressRow(
                        label: 'Kalorien',
                        current: journal.totalEatenCalories.round(),
                        goal: goals.calorieGoal,
                        unit: 'kcal',
                      ),
                      const SizedBox(height: 16),
                      _GoalProgressRow(
                        label: AppStrings.carbs,
                        current: journal.totalCarbs.round(),
                        goal: goals.carbsGoal.round(),
                        unit: 'g',
                      ),
                      const SizedBox(height: 16),
                      _GoalProgressRow(
                        label: AppStrings.protein,
                        current: journal.totalProtein.round(),
                        goal: goals.proteinGoal.round(),
                        unit: 'g',
                      ),
                      const SizedBox(height: 16),
                      _GoalProgressRow(
                        label: AppStrings.fat,
                        current: journal.totalFat.round(),
                        goal: goals.fatGoal.round(),
                        unit: 'g',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // SECTION 2: MAHLZEITEN
                const Text(
                  'Mahlzeiten',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                CustomCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Meal Pills Selector
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: Row(
                          children: [
                            _MealPill(
                              label: AppStrings.breakfast,
                              icon: Icons.coffee_rounded,
                              isSelected: _selectedMeal == MealType.breakfast,
                              onTap: () => setState(
                                () => _selectedMeal = MealType.breakfast,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _MealPill(
                              label: AppStrings.lunch,
                              icon: Icons.ramen_dining_rounded,
                              isSelected: _selectedMeal == MealType.lunch,
                              onTap: () => setState(
                                () => _selectedMeal = MealType.lunch,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _MealPill(
                              label: AppStrings.dinner,
                              icon: Icons.rice_bowl_rounded,
                              isSelected: _selectedMeal == MealType.dinner,
                              onTap: () => setState(
                                () => _selectedMeal = MealType.dinner,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _MealPill(
                              label: AppStrings.snacks,
                              icon: Icons.apple_rounded,
                              isSelected: _selectedMeal == MealType.snack,
                              onTap: () => setState(
                                () => _selectedMeal = MealType.snack,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Unlocked Meal Detail Card
                      _MealDetailCard(
                        mealType: _selectedMeal,
                        journal: journal,
                        onAddFood: () => _openFoodSearch(context),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // SECTION 3: NÄHRWERTE (Chart Card)
                const Text(
                  'Nährwerte',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                _NutrientChartCard(journal: journal, goals: goals),

                const SizedBox(height: 24),

                // SECTION 4: NÄHRWERTTABELLE (Detailed breakdown card)
                CustomCard(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 16,
                  ),
                  child: Column(
                    children: [
                      // Primary Macros
                      _NutrientRow(
                        label: 'Kalorien',
                        value: '${journal.totalEatenCalories.round()} kcal',
                        isBold: true,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => NutrientMealBreakdownScreen(
                                nutrientName: 'Kalorien',
                                unit: 'kcal',
                                goal: goals.calorieGoal.toDouble(),
                                getNutrient: (meal) => meal.totalCalories,
                                primaryColor: AppColors.primary,
                              ),
                            ),
                          );
                        },
                      ),
                      const Divider(color: AppColors.cardBorder, height: 16),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4.0, top: 4.0),
                        child: Row(
                          children: const [
                            Expanded(flex: 5, child: SizedBox()),
                            Expanded(
                              flex: 2,
                              child: Text(
                                'ø',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                'Ziel',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                'Übrig',
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _NutrientRow(
                        label: AppStrings.protein,
                        current: journal.totalProtein,
                        goal: goals.proteinGoal,
                        unit: 'g',
                        progressColor: Colors.orange,
                        isBold: true,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => NutrientMealBreakdownScreen(
                                nutrientName: AppStrings.protein,
                                unit: 'g',
                                goal: goals.proteinGoal,
                                getNutrient: (meal) => meal.totalProtein,
                                primaryColor: Colors.orange,
                              ),
                            ),
                          );
                        },
                      ),
                      _NutrientRow(
                        label: AppStrings.carbs,
                        current: journal.totalCarbs,
                        goal: goals.carbsGoal,
                        unit: 'g',
                        progressColor: Colors.teal,
                        isBold: true,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => NutrientMealBreakdownScreen(
                                nutrientName: AppStrings.carbs,
                                unit: 'g',
                                goal: goals.carbsGoal,
                                getNutrient: (meal) => meal.totalCarbs,
                                primaryColor: Colors.teal,
                              ),
                            ),
                          );
                        },
                      ),
                      _NutrientRow(
                        label: 'Ballaststoffe',
                        current: journal.totalFiber,
                        goal: goals.fiberGoal,
                        unit: 'g',
                        progressColor: Colors.grey.shade500,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => NutrientMealBreakdownScreen(
                                nutrientName: 'Ballaststoffe',
                                unit: 'g',
                                goal: goals.fiberGoal,
                                getNutrient: (meal) => meal.totalFiber,
                                primaryColor: Colors.grey.shade500,
                              ),
                            ),
                          );
                        },
                      ),
                      _NutrientRow(
                        label: 'Zucker',
                        current: journal.totalSugar,
                        goal: goals.sugarGoal,
                        unit: 'g',
                        progressColor: Colors.grey.shade800,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => NutrientMealBreakdownScreen(
                                nutrientName: 'Zucker',
                                unit: 'g',
                                goal: goals.sugarGoal,
                                getNutrient: (meal) => meal.totalSugar,
                                primaryColor: Colors.grey.shade800,
                              ),
                            ),
                          );
                        },
                      ),
                      _NutrientRow(
                        label: 'Zuckerzusatz',
                        value:
                            '${journal.totalAddedSugar.toStringAsFixed(1)} g',
                        indentLevel: 1,
                      ),
                      _NutrientRow(
                        label: 'Fette',
                        current: journal.totalFat,
                        goal: goals.fatGoal,
                        unit: 'g',
                        progressColor: Colors.purple,
                        isBold: true,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => NutrientMealBreakdownScreen(
                                nutrientName: 'Fette',
                                unit: 'g',
                                goal: goals.fatGoal,
                                getNutrient: (meal) => meal.totalFat,
                                primaryColor: Colors.purple,
                              ),
                            ),
                          );
                        },
                      ),
                      _NutrientRow(
                        label: 'Gesättigte Fettsäuren',
                        current: journal.totalSaturatedFat,
                        goal: goals.saturatedFatGoal,
                        unit: 'g',
                        progressColor: Colors.purple.shade300,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => NutrientMealBreakdownScreen(
                                nutrientName: 'Gesättigte Fettsäuren',
                                unit: 'g',
                                goal: goals.saturatedFatGoal,
                                getNutrient: (meal) => meal.totalSaturatedFat,
                                primaryColor: Colors.purple.shade300,
                              ),
                            ),
                          );
                        },
                      ),
                      _NutrientRow(
                        label: 'Einfach unges. Fettsäuren',
                        value:
                            '${journal.totalMonounsaturatedFat.toStringAsFixed(1)} g',
                        indentLevel: 1,
                      ),
                      _NutrientRow(
                        label: 'Mehrfach unges. Fettsäuren',
                        value:
                            '${journal.totalPolyunsaturatedFat.toStringAsFixed(1)} g',
                        indentLevel: 1,
                      ),
                      _NutrientRow(
                        label: 'Transfettsäuren',
                        value: '${journal.totalTransFat.toStringAsFixed(1)} g',
                        indentLevel: 1,
                      ),

                      const Divider(color: AppColors.cardBorder, height: 24),

                      // Sonstiges Header & Rows
                      _SectionHeader('Sonstiges'),
                      _NutrientRow(
                        label: 'Alkohol',
                        value: '${journal.totalAlcohol.toStringAsFixed(1)} g',
                      ),
                      _NutrientRow(
                        label: 'Cholesterin',
                        value: '${journal.totalCholesterol.round()} mg',
                      ),
                      _NutrientRow(
                        label: 'Natrium',
                        value: '${journal.totalSodium.round()} mg',
                      ),
                      _NutrientRow(
                        label: 'Salz',
                        value: '${journal.totalSalt.toStringAsFixed(2)} g',
                      ),
                      _NutrientRow(
                        label: 'Wasser',
                        value: '${journal.totalWaterContent.round()} ml',
                      ),

                      const Divider(color: AppColors.cardBorder, height: 24),

                      // Vitamine Header & Rows
                      _SectionHeader('Vitamine'),
                      _NutrientRow(
                        label: 'Vitamin A',
                        value: '${journal.totalVitaminA.round()} µg',
                      ),
                      _NutrientRow(
                        label: 'Vitamin B1 (Thiamin)',
                        value:
                            '${journal.totalVitaminB1.toStringAsFixed(2)} mg',
                      ),
                      _NutrientRow(
                        label: 'Vitamin B11 (Folsäure)',
                        value: '${journal.totalVitaminB9.round()} µg',
                      ),
                      _NutrientRow(
                        label: 'Vitamin B12',
                        value:
                            '${journal.totalVitaminB12.toStringAsFixed(1)} µg',
                      ),
                      _NutrientRow(
                        label: 'Vitamin B2 (Riboflavin)',
                        value:
                            '${journal.totalVitaminB2.toStringAsFixed(2)} mg',
                      ),
                      _NutrientRow(
                        label: 'Vitamin B3 (Niacin)',
                        value:
                            '${journal.totalVitaminB3.toStringAsFixed(1)} mg',
                      ),
                      _NutrientRow(
                        label: 'Vitamin B5 (Pantothensäure)',
                        value:
                            '${journal.totalVitaminB5.toStringAsFixed(1)} mg',
                      ),
                      _NutrientRow(
                        label: 'Vitamin B6',
                        value:
                            '${journal.totalVitaminB6.toStringAsFixed(2)} mg',
                      ),
                      _NutrientRow(
                        label: 'Vitamin B7 (Biotin)',
                        value: '${journal.totalVitaminB7.round()} µg',
                      ),
                      _NutrientRow(
                        label: 'Vitamin C',
                        value: '${journal.totalVitaminC.toStringAsFixed(1)} mg',
                      ),
                      _NutrientRow(
                        label: 'Vitamin D',
                        value: '${journal.totalVitaminD.toStringAsFixed(1)} µg',
                      ),
                      _NutrientRow(
                        label: 'Vitamin E',
                        value: '${journal.totalVitaminE.toStringAsFixed(1)} mg',
                      ),
                      _NutrientRow(
                        label: 'Vitamin K',
                        value: '${journal.totalVitaminK.round()} µg',
                      ),

                      const Divider(color: AppColors.cardBorder, height: 24),

                      // Mineralstoffe Header & Rows
                      _SectionHeader('Mineralstoffe'),
                      _NutrientRow(
                        label: 'Chlorid',
                        value: '${journal.totalChloride.round()} mg',
                      ),
                      _NutrientRow(
                        label: 'Eisen',
                        value: '${journal.totalIron.toStringAsFixed(1)} mg',
                      ),
                      _NutrientRow(
                        label: 'Jod',
                        value: '${journal.totalIodine.round()} µg',
                      ),
                      _NutrientRow(
                        label: 'Kalium',
                        value: '${journal.totalPotassium.round()} mg',
                      ),
                      _NutrientRow(
                        label: 'Kalzium',
                        value: '${journal.totalCalcium.round()} mg',
                      ),
                      _NutrientRow(
                        label: 'Kupfer',
                        value: '${journal.totalCopper.toStringAsFixed(2)} mg',
                      ),
                      _NutrientRow(
                        label: 'Magnesium',
                        value: '${journal.totalMagnesium.round()} mg',
                      ),
                      _NutrientRow(
                        label: 'Mangan',
                        value:
                            '${journal.totalManganese.toStringAsFixed(2)} mg',
                      ),
                      _NutrientRow(
                        label: 'Phosphor',
                        value: '${journal.totalPhosphorus.round()} mg',
                      ),
                      _NutrientRow(
                        label: 'Selen',
                        value: '${journal.totalSelenium.round()} µg',
                      ),
                      _NutrientRow(
                        label: 'Zink',
                        value: '${journal.totalZinc.toStringAsFixed(1)} mg',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // STICKY BOTTOM BUTTON: Mahlzeiten tracken
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              color: AppColors.background,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 12.0,
                  ),
                  child: DarkPillButton(
                    label: 'Mahlzeiten tracken',
                    onPressed: () => _openFoodSearch(context),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// HELPER WIDGETS
// ==========================================

/// Goal progress row with label, values and green progress indicator line.
class _GoalProgressRow extends StatelessWidget {
  final String label;
  final int current;
  final int goal;
  final String unit;

  const _GoalProgressRow({
    required this.label,
    required this.current,
    required this.goal,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final double progress = goal > 0 ? (current / goal).clamp(0.0, 1.0) : 0.0;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              '$current / $goal $unit',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final barWidth = constraints.maxWidth;
            final filledWidth = barWidth * progress;

            return Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.centerLeft,
              children: [
                // Background Track
                Container(
                  height: 6,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                // Active Progress Fill
                Container(
                  height: 6,
                  width: filledWidth,
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                // Circle Indicator dot at start or current position
                Positioned(
                  left: filledWidth > 0
                      ? (filledWidth - 4).clamp(0.0, barWidth - 8)
                      : 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Pill widget for meal selector (Frühstück, Mittagessen, Abendessen, Snacks)
class _MealPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _MealPill({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE6F3EE) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.cardBorder,
            width: isSelected ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fully Unlocked Meal Detail Card
class _MealDetailCard extends StatelessWidget {
  final MealType mealType;
  final JournalProvider journal;
  final VoidCallback onAddFood;

  const _MealDetailCard({
    required this.mealType,
    required this.journal,
    required this.onAddFood,
  });

  @override
  Widget build(BuildContext context) {
    final meal = journal.getMeal(mealType);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _GoalProgressRow(
            label: 'Kalorien',
            current: meal.totalCalories.round(),
            goal: meal.maxCalories.round(),
            unit: 'kcal',
          ),
          const SizedBox(height: 12),
          _GoalProgressRow(
            label: AppStrings.carbs,
            current: meal.totalCarbs.round(),
            goal: 74,
            unit: 'g',
          ),
          const SizedBox(height: 12),
          _GoalProgressRow(
            label: AppStrings.protein,
            current: meal.totalProtein.round(),
            goal: 30,
            unit: 'g',
          ),
          const SizedBox(height: 12),
          _GoalProgressRow(
            label: AppStrings.fat,
            current: meal.totalFat.round(),
            goal: 20,
            unit: 'g',
          ),
          if (meal.entries.isNotEmpty) ...[
            const Divider(color: AppColors.cardBorder, height: 24),
            ...meal.entries.map(
              (entry) => InkWell(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) => EditFoodEntryDialog(entry: entry),
                  );
                },
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 6.0,
                    horizontal: 4.0,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.foodItem.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              '${entry.amount.round()} ${entry.foodItem.servingUnit} · ${entry.calculatedCalories.round()} kcal',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.edit_outlined,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        tooltip: 'Bearbeiten',
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (_) => EditFoodEntryDialog(entry: entry),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Center(
            child: TextButton.icon(
              onPressed: onAddFood,
              icon: const Icon(
                Icons.add_circle_outline,
                color: AppColors.primary,
                size: 20,
              ),
              label: Text(
                '${mealType.label} hinzufügen',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fully Unlocked Interactive Nutrient Chart Card
class _NutrientChartCard extends StatelessWidget {
  final JournalProvider journal;
  final NutritionGoals goals;

  const _NutrientChartCard({required this.journal, required this.goals});

  @override
  Widget build(BuildContext context) {
    final double totalEatenCarbs = journal.totalCarbs;
    final double totalEatenProtein = journal.totalProtein;
    final double totalEatenFat = journal.totalFat;

    final double totalGrams =
        (totalEatenCarbs + totalEatenProtein + totalEatenFat);
    final double carbsPct = totalGrams > 0
        ? (totalEatenCarbs / totalGrams * 100)
        : 0;
    final double proteinPct = totalGrams > 0
        ? (totalEatenProtein / totalGrams * 100)
        : 0;
    final double fatPct = totalGrams > 0
        ? (totalEatenFat / totalGrams * 100)
        : 0;

    return CustomCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              _ChartLegendItem(
                label: 'Aktuell (% der Makros)',
                color: AppColors.primary,
              ),
              _ChartLegendItem(
                label: 'Empfohlene Verteilung',
                color: AppColors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _MacroBarColumn(
                label: 'Kohlenhydrate',
                currentPct: '${carbsPct.round()}%',
                targetPct: '50%',
                currentGrams: journal.totalCarbs.round(),
                goalGrams: goals.carbsGoal.round(),
                color: AppColors.carbs,
              ),
              _MacroBarColumn(
                label: 'Eiweiß',
                currentPct: '${proteinPct.round()}%',
                targetPct: '20%',
                currentGrams: journal.totalProtein.round(),
                goalGrams: goals.proteinGoal.round(),
                color: AppColors.protein,
              ),
              _MacroBarColumn(
                label: 'Fett',
                currentPct: '${fatPct.round()}%',
                targetPct: '30%',
                currentGrams: journal.totalFat.round(),
                goalGrams: goals.fatGoal.round(),
                color: AppColors.fat,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChartLegendItem extends StatelessWidget {
  final String label;
  final Color color;

  const _ChartLegendItem({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.circle, size: 8, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _MacroBarColumn extends StatelessWidget {
  final String label;
  final String currentPct;
  final String targetPct;
  final int currentGrams;
  final int goalGrams;
  final Color color;

  const _MacroBarColumn({
    required this.label,
    required this.currentPct,
    required this.targetPct,
    required this.currentGrams,
    required this.goalGrams,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final double ratio = goalGrams > 0
        ? (currentGrams / goalGrams).clamp(0.1, 1.0)
        : 0.1;
    final double barHeight = 80.0 * ratio;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              currentPct,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '/ $targetPct',
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: 24,
          height: 90,
          alignment: Alignment.bottomCenter,
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Container(
            width: 24,
            height: barHeight,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          '$currentGrams / $goalGrams g',
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

/// Custom Section Header for Nutrient Table
class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w900,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

/// Single Nutrient Row item
class _NutrientRow extends StatelessWidget {
  final String label;
  final String? value;
  final double? current;
  final double? goal;
  final String? unit;
  final Color? progressColor;
  final bool isBold;
  final int indentLevel;
  final VoidCallback? onTap;

  const _NutrientRow({
    required this.label,
    this.value,
    this.current,
    this.goal,
    this.unit,
    this.progressColor,
    this.isBold = false,
    this.indentLevel = 0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final double leftPadding = indentLevel * 16.0;

    Widget content;

    if (current != null &&
        goal != null &&
        unit != null &&
        progressColor != null) {
      final remaining = (goal! - current!).clamp(0.0, double.infinity);
      final double progress = goal! > 0
          ? (current! / goal!).clamp(0.0, 1.0)
          : 0.0;

      String format(double val) => val == val.roundToDouble()
          ? val.toInt().toString()
          : val.toStringAsFixed(1);

      content = Padding(
        padding: EdgeInsets.only(
          left: leftPadding,
          top: 10,
          bottom: 6,
          right: 8,
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: isBold ? 15 : 14,
                      fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    format(current!),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    format(goal!),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    '${format(remaining)} $unit',
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 5,
                backgroundColor: const Color(0xFFE2E8F0),
                valueColor: AlwaysStoppedAnimation<Color>(progressColor!),
              ),
            ),
            const SizedBox(height: 2),
          ],
        ),
      );
    } else {
      content = Padding(
        padding: EdgeInsets.only(
          left: leftPadding,
          top: 6,
          bottom: 6,
          right: 8,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: isBold ? 16 : 15,
                  fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (value != null)
              Text(
                value!,
                style: TextStyle(
                  fontSize: isBold ? 16 : 15,
                  fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
          ],
        ),
      );
    }

    if (onTap != null) {
      return InkWell(onTap: onTap, child: content);
    }
    return content;
  }
}

/// Yellow "🔒 Pro" Badge Widget
class ProBadge extends StatelessWidget {
  final bool compact;

  const ProBadge({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 16,
        vertical: compact ? 3 : 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.bannerYellow,
        borderRadius: BorderRadius.circular(compact ? 12 : 20),
        boxShadow: compact
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.lock_rounded,
            size: compact ? 12 : 16,
            color: AppColors.textPrimary,
          ),
          const SizedBox(width: 4),
          Text(
            'Pro',
            style: TextStyle(
              fontSize: compact ? 12 : 14,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Painter for rendering crisp diagonal lines over locked Pro cards
class DiagonalStripesPainter extends CustomPainter {
  final Color color;
  final double stripeWidth;
  final double gap;

  DiagonalStripesPainter({
    this.color = const Color(0xFFE2E8F0),
    this.stripeWidth = 1.8,
    this.gap = 10.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = stripeWidth
      ..style = PaintingStyle.stroke;

    final double total = size.width + size.height;
    for (double i = -size.height; i < total; i += gap) {
      canvas.drawLine(
        Offset(i, size.height),
        Offset(i + size.height, 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
