import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/calorie_arc_gauge.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/macro_bar.dart';
import '../../../state/journal_provider.dart';
import '../../../state/profile_provider.dart';
import '../../../state/step_provider.dart';

/// Isolated calorie & macro overview section using Selector3 to avoid
/// unnecessary rebuilds when unrelated providers (water, fasting, weight) update.
class CalorieOverviewSection extends StatelessWidget {
  const CalorieOverviewSection({super.key});

  @override
  Widget build(BuildContext context) {
    final dividerColor = Theme.of(context).dividerColor;

    return Selector3<
      JournalProvider,
      ProfileProvider,
      StepProvider,
      ({
        int eaten,
        double carbs,
        double protein,
        double fat,
        int calGoal,
        double carbsGoal,
        double proteinGoal,
        double fatGoal,
        int burned,
      })
    >(
      selector: (_, journal, profile, steps) => (
        eaten: journal.totalEatenCalories,
        carbs: journal.totalCarbs,
        protein: journal.totalProtein,
        fat: journal.totalFat,
        calGoal: profile.goals.calorieGoal,
        carbsGoal: profile.goals.carbsGoal,
        proteinGoal: profile.goals.proteinGoal,
        fatGoal: profile.goals.fatGoal,
        burned: steps.totalActivityBurnedCalories.round(),
      ),
      builder: (context, data, _) {
        return CustomCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            children: [
              CalorieArcGauge(
                eatenCalories: data.eaten,
                targetCalories: data.calGoal,
                burnedCalories: data.burned,
              ),
              const SizedBox(height: 16),
              Divider(color: dividerColor, height: 1),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: MacroBar(
                      label: AppStrings.carbs,
                      current: data.carbs,
                      goal: data.carbsGoal,
                      activeColor: AppColors.carbs,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: MacroBar(
                      label: AppStrings.protein,
                      current: data.protein,
                      goal: data.proteinGoal,
                      activeColor: AppColors.protein,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: MacroBar(
                      label: AppStrings.fat,
                      current: data.fat,
                      goal: data.fatGoal,
                      activeColor: AppColors.fat,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
