import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/calorie_arc_gauge.dart';
import '../../core/widgets/macro_bar.dart';
import '../../core/widgets/custom_button.dart';
import '../../data/models/models.dart';
import '../../state/journal_provider.dart';
import '../../state/water_provider.dart';
import '../../state/weight_provider.dart';
import '../../state/profile_provider.dart';
import '../../state/step_provider.dart';
import '../food_entry/food_search_screen.dart';
import '../food_entry/edit_food_entry_dialog.dart';
import 'heute_details_screen.dart';
import 'nutrition_details_screen.dart';
import 'body_values_screen.dart';
import 'activities_screen.dart';
import 'notes_screen.dart';
import 'streak_calendar_screen.dart';
import 'nutri_points_dialog.dart';
import 'fasting_screen.dart';
import '../../state/gamification_provider.dart';
import '../../state/theme_settings_provider.dart';
import '../../data/services/local_storage_service.dart';

class HeuteScreen extends StatelessWidget {
  const HeuteScreen({super.key});

  IconData _getIconData(int codePoint) {
    if (codePoint == Icons.pets_rounded.codePoint) return Icons.pets_rounded;
    if (codePoint == Icons.pets.codePoint) return Icons.pets;
    if (codePoint == Icons.directions_bike_rounded.codePoint)
      return Icons.directions_bike_rounded;
    if (codePoint == Icons.directions_run_rounded.codePoint)
      return Icons.directions_run_rounded;
    if (codePoint == Icons.directions_walk_rounded.codePoint)
      return Icons.directions_walk_rounded;
    if (codePoint == Icons.hiking_rounded.codePoint)
      return Icons.hiking_rounded;
    if (codePoint == Icons.bolt_rounded.codePoint) return Icons.bolt_rounded;
    if (codePoint == Icons.pedal_bike_rounded.codePoint)
      return Icons.pedal_bike_rounded;
    if (codePoint == Icons.pool_rounded.codePoint) return Icons.pool_rounded;
    if (codePoint == Icons.rowing_rounded.codePoint)
      return Icons.rowing_rounded;
    if (codePoint == Icons.fitness_center_rounded.codePoint)
      return Icons.fitness_center_rounded;
    if (codePoint == Icons.sports_gymnastics_rounded.codePoint)
      return Icons.sports_gymnastics_rounded;
    if (codePoint == Icons.local_fire_department_rounded.codePoint)
      return Icons.local_fire_department_rounded;
    if (codePoint == Icons.self_improvement_rounded.codePoint)
      return Icons.self_improvement_rounded;
    if (codePoint == Icons.sports_soccer_rounded.codePoint)
      return Icons.sports_soccer_rounded;
    if (codePoint == Icons.sports_basketball_rounded.codePoint)
      return Icons.sports_basketball_rounded;
    if (codePoint == Icons.sports_tennis_rounded.codePoint)
      return Icons.sports_tennis_rounded;
    if (codePoint == Icons.sports_handball_rounded.codePoint)
      return Icons.sports_handball_rounded;
    if (codePoint == Icons.sports_score_rounded.codePoint)
      return Icons.sports_score_rounded;
    if (codePoint == Icons.sports_volleyball_rounded.codePoint)
      return Icons.sports_volleyball_rounded;
    if (codePoint == Icons.sports_mma_rounded.codePoint)
      return Icons.sports_mma_rounded;
    if (codePoint == Icons.music_note_rounded.codePoint)
      return Icons.music_note_rounded;
    if (codePoint == Icons.roller_skating_rounded.codePoint)
      return Icons.roller_skating_rounded;
    if (codePoint == Icons.downhill_skiing_rounded.codePoint)
      return Icons.downhill_skiing_rounded;
    if (codePoint == Icons.grass_rounded.codePoint) return Icons.grass_rounded;
    if (codePoint == Icons.cleaning_services_rounded.codePoint)
      return Icons.cleaning_services_rounded;
    return Icons.directions_run_rounded;
  }

  void _openFoodSearch(BuildContext context, MealType mealType) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FoodSearchScreen(targetMealType: mealType),
      ),
    );
  }

  void _showExitConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'App beenden?',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        content: const Text(
          'Möchtest du die Anwendung wirklich verlassen?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Abbrechen',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              SystemNavigator.pop();
            },
            child: const Text(
              'Beenden',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final journal = context.watch<JournalProvider>();
    final water = context.watch<WaterProvider>();
    final weight = context.watch<WeightProvider>();
    final profile = context.watch<ProfileProvider>();
    final steps = context.watch<StepProvider>();
    final gami = context.watch<GamificationProvider>();
    final goals = profile.goals;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          AppStrings.navHeute,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          // Interactive Top Badges (NutriPoints 💎 & Streak 🔥)
          GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                builder: (_) => const NutriPointsDialog(),
              );
            },
            child: Tooltip(
              message: 'NutriPoints & Level',
              child: _buildBadge(
                icon: Icons.diamond_rounded,
                iconColor: Colors.blueAccent,
                value: '${gami.points}',
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const StreakCalendarScreen()),
              );
            },
            child: Tooltip(
              message: 'Streak-Kalender',
              child: _buildBadge(
                icon: Icons.local_fire_department_rounded,
                iconColor: gami.isStreakActiveToday
                    ? Colors.deepOrangeAccent
                    : Colors.grey,
                value: '${gami.streakDays}',
              ),
            ),
          ),
          const SizedBox(width: 10),
          IconButton(
            tooltip: 'Kalender',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const StreakCalendarScreen()),
              );
            },
            icon: const Icon(
              Icons.business_center_rounded,
              color: AppColors.textPrimary,
            ),
          ),
          IconButton(
            tooltip: 'App beenden',
            onPressed: () => _showExitConfirmationDialog(context),
            icon: const Icon(
              Icons.power_settings_new_rounded,
              color: Colors.redAccent,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Subtitle: Aktuelles Datum
            Text(
              Formatters.formatDateFull(DateTime.now()),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),

            // Section 1: Übersicht (Calorie Gauge Card)
            _buildOverviewHeader(context),
            const SizedBox(height: 10),
            CustomCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Column(
                children: [
                  CalorieArcGauge(
                    eatenCalories: journal.totalEatenCalories,
                    targetCalories: goals.calorieGoal,
                    burnedCalories: steps.totalActivityBurnedCalories.round(),
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: AppColors.cardBorder, height: 1),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: MacroBar(
                          label: AppStrings.carbs,
                          current: journal.totalCarbs,
                          goal: goals.carbsGoal,
                          activeColor: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: MacroBar(
                          label: AppStrings.protein,
                          current: journal.totalProtein,
                          goal: goals.proteinGoal,
                          activeColor: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: MacroBar(
                          label: AppStrings.fat,
                          current: journal.totalFat,
                          goal: goals.fatGoal,
                          activeColor: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Section 2: Banner / Daily Tip Card (Matching Yellow Banner style)
            _buildTipBanner(context),
            const SizedBox(height: 16),

            // Section 2b: Intermittent Fasting Summary Card
            const FastingSummaryCard(),

            const SizedBox(height: 20),

            // Section 3: Ernährung (Meals Today)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  AppStrings.nutrition,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const NutritionDetailsScreen(),
                      ),
                    );
                  },
                  child: const Text(
                    AppStrings.more,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            CustomCard(
              padding: EdgeInsets.zero,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Column(
                  children: [
                    _buildMealRow(
                      context,
                      mealType: MealType.breakfast,
                      title: AppStrings.breakfast,
                      icon: Icons.coffee_rounded,
                      iconBgColor: const Color(0xFFF1F5F9),
                      eatenCalories: journal
                          .getMeal(MealType.breakfast)
                          .totalCalories
                          .round(),
                      maxCalories: 609,
                    ),
                    const Divider(color: AppColors.cardBorder, height: 1),
                    _buildMealRow(
                      context,
                      mealType: MealType.lunch,
                      title: AppStrings.lunch,
                      icon: Icons.ramen_dining_rounded,
                      iconBgColor: const Color(0xFFF1F5F9),
                      eatenCalories: journal
                          .getMeal(MealType.lunch)
                          .totalCalories
                          .round(),
                      maxCalories: 811,
                    ),
                    const Divider(color: AppColors.cardBorder, height: 1),
                    _buildMealRow(
                      context,
                      mealType: MealType.dinner,
                      title: AppStrings.dinner,
                      icon: Icons.rice_bowl_rounded,
                      iconBgColor: const Color(0xFFF1F5F9),
                      eatenCalories: journal
                          .getMeal(MealType.dinner)
                          .totalCalories
                          .round(),
                      maxCalories: 507,
                    ),
                    const Divider(color: AppColors.cardBorder, height: 1),
                    _buildMealRow(
                      context,
                      mealType: MealType.snack,
                      title: AppStrings.snacks,
                      icon: Icons.apple_rounded,
                      iconBgColor: const Color(0xFFF1F5F9),
                      eatenCalories: journal
                          .getMeal(MealType.snack)
                          .totalCalories
                          .round(),
                      maxCalories: 101,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Section 4: Wasserzähler (Water Card matching screenshot)
            const Text(
              AppStrings.waterCounter,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            CustomCard(
              child: Column(
                children: [
                  const Text(
                    AppStrings.water,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Ziel: ${Formatters.formatLiters(water.waterGoalLiters)}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    Formatters.formatLiters(water.currentLiters),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Glass Icons Grid Row (Matching water glasses in screenshot)
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: List.generate(8, (index) {
                      final filledCount = (water.currentLiters / 0.25).floor();
                      final isFilled = index < filledCount;
                      final isNextToAdd = index == filledCount;

                      return GestureDetector(
                        onTap: () {
                          if (isFilled) {
                            water.removeGlass();
                          } else {
                            water.addGlass();
                          }
                        },
                        child: Container(
                          width: 44,
                          height: 54,
                          decoration: BoxDecoration(
                            color: isFilled
                                ? AppColors.waterBlue
                                : AppColors.waterBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isFilled
                                  ? AppColors.waterBlue
                                  : const Color(0xFFBAE6FD),
                              width: 1.5,
                            ),
                          ),
                          child: Center(
                            child: isFilled
                                ? const Icon(
                                    Icons.water_drop_rounded,
                                    color: Colors.white,
                                    size: 22,
                                  )
                                : isNextToAdd
                                ? const Icon(
                                    Icons.add,
                                    color: AppColors.textPrimary,
                                    size: 20,
                                  )
                                : const Icon(
                                    Icons.local_drink_outlined,
                                    color: AppColors.waterBlue,
                                    size: 20,
                                  ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Section 5: Körperwerte (Weight Card matching screenshot)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  AppStrings.bodyValues,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const BodyValuesScreen(),
                      ),
                    );
                  },
                  child: const Text(
                    AppStrings.more,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            CustomCard(
              child: Column(
                children: [
                  const Text(
                    AppStrings.weight,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Ziel: ${Formatters.formatWeight(weight.targetWeightKg)}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularIconButton(
                        icon: Icons.remove,
                        onPressed: () {
                          weight.decrementWeight();
                        },
                      ),
                      const SizedBox(width: 16),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            Formatters.formatWeight(weight.currentWeightKg),
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      CircularIconButton(
                        icon: Icons.add,
                        onPressed: () {
                          weight.incrementWeight();
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Section 6: Aktivitäten Card (Matching screenshot)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  AppStrings.activities,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ActivitiesScreen(),
                      ),
                    );
                  },
                  child: const Text(
                    AppStrings.more,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            _buildStepsCard(context, steps),

            if (steps.loggedActivities.isNotEmpty) ...[
              const SizedBox(height: 10),
              ...steps.loggedActivities.map(
                (act) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x06000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F7FA),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _getIconData(act.iconCodePoint),
                          color: const Color(0xFF13B5F2),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              act.title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${act.durationMinutes} Min • ${act.burnedKcal} kcal',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: Colors.grey,
                          size: 20,
                        ),
                        onPressed: () {
                          steps.removeActivity(act.id);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Section 7: Notizen Card (Matching screenshot)
            const Text(
              AppStrings.notes,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),

            const TodayNotesCard(),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          AppStrings.overview,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const HeuteDetailsScreen()),
            );
          },
          child: const Text(
            AppStrings.details,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTipBanner(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bannerYellow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6),
            width: double.infinity,
            alignment: Alignment.center,
            child: const Text(
              'Tages-Tipp',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(top: 2),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Ausgewogen bleiben',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Trinke morgens direkt 500 ml Wasser für optimalen Start.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                DarkPillButton(label: 'Lesen', height: 40, onPressed: () {}),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openMealDetailSheet(
    BuildContext context,
    MealType mealType,
    String title,
    IconData icon,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Consumer<JournalProvider>(
          builder: (context, journal, _) {
            final meal = journal.getMeal(mealType);
            final entries = meal.entries;

            return Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(context).padding.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.cardBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(
                          color: AppColors.primaryLight,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, color: AppColors.primary, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              '${meal.totalCalories.round()} kcal gesamt',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(sheetContext).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: AppColors.cardBorder, height: 1),
                  const SizedBox(height: 12),
                  if (entries.isEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24.0),
                      child: Center(
                        child: Text(
                          'Noch keine Lebensmittel für diese Mahlzeit eingetragen.',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: entries.length,
                        separatorBuilder: (_, _) => const Divider(
                          color: AppColors.cardBorder,
                          height: 1,
                        ),
                        itemBuilder: (context, index) {
                          final entry = entries[index];
                          return InkWell(
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (_) =>
                                    EditFoodEntryDialog(entry: entry),
                              );
                            },
                            onDoubleTap: () {
                              showDialog(
                                context: context,
                                builder: (_) =>
                                    EditFoodEntryDialog(entry: entry),
                              );
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 10.0,
                                horizontal: 4.0,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          entry.foodItem.name,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${entry.amount.round()} ${entry.foodItem.servingUnit} · E: ${entry.calculatedProtein.toStringAsFixed(1)}g | K: ${entry.calculatedCarbs.toStringAsFixed(1)}g | F: ${entry.calculatedFat.toStringAsFixed(1)}g',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '${entry.calculatedCalories.round()} kcal',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      color: AppColors.primary,
                                      size: 20,
                                    ),
                                    tooltip: 'Bearbeiten',
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (_) =>
                                            EditFoodEntryDialog(entry: entry),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: DarkPillButton(
                      label: '$title hinzufügen',
                      height: 48,
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        _openFoodSearch(context, mealType);
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMealRow(
    BuildContext context, {
    required MealType mealType,
    required String title,
    required IconData icon,
    required Color iconBgColor,
    required int eatenCalories,
    required int maxCalories,
  }) {
    final themeSettings = context.watch<ThemeSettingsProvider>();
    final bgColor = themeSettings.getMealColor(mealType);
    final isCustomColor = bgColor.value != AppColors.surface.value;

    return Material(
      color: isCustomColor ? bgColor : Colors.transparent,
      child: InkWell(
        onTap: () => _openMealDetailSheet(context, mealType, title, icon),
        onDoubleTap: () => _openMealDetailSheet(context, mealType, title, icon),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.cardBorder, width: 1.5),
                ),
                child: Icon(icon, color: AppColors.textPrimary, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 13,
                          color: AppColors.textPrimary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$eatenCalories / $maxCalories kcal',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              CircularAddButton(
                onPressed: () => _openFoodSearch(context, mealType),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge({
    required IconData icon,
    required Color iconColor,
    required String value,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(width: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildStepsCard(BuildContext context, StepProvider steps) {
    if (!steps.isConnected) {
      return CustomCard(
        child: Column(
          children: [
            Row(
              children: [
                const Icon(
                  Icons.directions_run_rounded,
                  size: 40,
                  color: Colors.blueAccent,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        AppStrings.steps,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Mit Apple Health / Health Connect synchronisieren',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DarkPillButton(
              label: 'Mit Health verbinden',
              onPressed: () async {
                final success = await steps.connectHealth();
                if (context.mounted && success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Erfolgreich mit Health synchronisiert!'),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => _showManualStepDialog(context, steps),
              child: const Text(
                AppStrings.trackStepsManually,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.directions_run_rounded,
                  size: 28,
                  color: Colors.blueAccent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Text(
                          AppStrings.steps,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: AppColors.success,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Verbunden',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                    const Text(
                      'Live-Sync mit Health aktiv',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: steps.isSyncing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync_rounded, color: AppColors.primary),
                onPressed: () => steps.syncSteps(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                Formatters.formatNumber(steps.stepCount),
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                'Ziel: ${Formatters.formatNumber(steps.stepGoal)} Schritte',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: steps.progressRatio,
              minHeight: 8,
              backgroundColor: const Color(0xFFE2E8F0),
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.bannerYellow.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      size: 16,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '~${steps.totalActivityBurnedCalories.round()} kcal verbrannt',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: () => _showManualStepDialog(context, steps),
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 16,
                  color: AppColors.primary,
                ),
                label: const Text(
                  'Anpassen',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showManualStepDialog(BuildContext context, StepProvider steps) {
    final controller = TextEditingController(
      text: steps.stepCount > 0 ? steps.stepCount.toString() : '',
    );

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Schritte eintragen',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Gib deine heute absolvierten Schritte manuell ein:',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Schrittanzahl',
                hintText: 'z. B. 8000',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(
              'Abbrechen',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              final count = int.tryParse(controller.text.trim()) ?? 0;
              steps.setManualSteps(count);
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$count Schritte gespeichert.'),
                  backgroundColor: AppColors.primary,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
  }
}

class TodayNotesCard extends StatefulWidget {
  final DateTime? date;
  const TodayNotesCard({super.key, this.date});

  @override
  State<TodayNotesCard> createState() => _TodayNotesCardState();
}

class _TodayNotesCardState extends State<TodayNotesCard> {
  final LocalStorageService _storage = LocalStorageService();
  String _noteText = '';
  List<String> _noteTags = [];
  bool _isLoading = true;

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  void initState() {
    super.initState();
    _loadNote();
  }

  Future<void> _loadNote() async {
    final targetDate = widget.date ?? DateTime.now();
    final key = _dateKey(targetDate);
    final text = await _storage.getNoteText(key);
    final tags = await _storage.getNoteTags(key);

    if (mounted) {
      setState(() {
        _noteText = text;
        _noteTags = tags;
        _isLoading = false;
      });
    }
  }

  void _openNotesScreen() async {
    final targetDate = widget.date ?? DateTime.now();
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => NotesScreen(date: targetDate)),
    );
    if (updated == true && mounted) {
      _loadNote();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const CustomCard(
        child: SizedBox(
          height: 120,
          child: Center(
            child: CircularProgressIndicator(
              color: AppColors.primary,
              strokeWidth: 2,
            ),
          ),
        ),
      );
    }

    final hasContent = _noteText.trim().isNotEmpty || _noteTags.isNotEmpty;

    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!hasContent) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Icon(Icons.wb_sunny_rounded, color: Colors.amber, size: 36),
                Icon(
                  Icons.thunderstorm_rounded,
                  color: Colors.indigo,
                  size: 36,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Center(
              child: Column(
                children: const [
                  Text(
                    AppStrings.howWasYourDay,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    AppStrings.trackHealthMood,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            DarkPillButton(
              label: AppStrings.addNote,
              onPressed: _openNotesScreen,
            ),
          ] else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: const [
                    Icon(
                      Icons.edit_note_rounded,
                      color: AppColors.primary,
                      size: 28,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Erfasste Notiz',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: _openNotesScreen,
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  label: const Text(
                    'Bearbeiten',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_noteText.trim().isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Text(
                  _noteText,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.textPrimary,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (_noteTags.isNotEmpty) ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _noteTags.map((tag) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F7FA),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF13B5F2)),
                    ),
                    child: Text(
                      tag,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0288D1),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],
            DarkPillButton(
              label: 'Notiz bearbeiten',
              onPressed: _openNotesScreen,
            ),
          ],
        ],
      ),
    );
  }
}
