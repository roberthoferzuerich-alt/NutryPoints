import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/activity_icons.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/custom_button.dart';
import 'widgets/calorie_overview_section.dart';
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

  IconData _getIconData(int codePoint) =>
      ActivityIcons.fromCodePoint(codePoint);

  void _openFoodSearch(BuildContext context, MealType mealType) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FoodSearchScreen(targetMealType: mealType),
      ),
    );
  }

  String _buildGreeting(String userName) {
    final hour = DateTime.now().hour;
    final prefix = hour < 11
        ? 'Guten Morgen'
        : (hour < 18 ? 'Guten Tag' : 'Guten Abend');
    final trimmed = userName.trim();
    if (trimmed.isNotEmpty && trimmed != 'Nutzer') {
      return '$prefix, $trimmed';
    }
    return prefix;
  }

  void _showExitConfirmationDialog(BuildContext context) {
    final textPrimary = Theme.of(context).colorScheme.onSurface;
    final textSecondary = Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          'App beenden?',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: textPrimary,
          ),
        ),
        content: Text(
          'Möchtest du die Anwendung wirklich verlassen?',
          style: TextStyle(color: textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Abbrechen',
              style: TextStyle(color: textSecondary),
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
    final themeSettings = context.watch<ThemeSettingsProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.textPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;
    final cardBorder = isDark
        ? AppColors.darkCardBorder
        : AppColors.cardBorder;
    final bottomNavClearance = MediaQuery.paddingOf(context).bottom + 108;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _buildGreeting(profile.profile.name),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: textPrimary,
                letterSpacing: -0.4,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              Formatters.formatDateFull(DateTime.now()),
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          // Interactive Top Pill Badges (NutriPoints 💎 & Streak 🔥)
          Semantics(
            button: true,
            label: 'NutriPoints: ${gami.points}',
            child: Tooltip(
              message: 'NutriPoints & Level',
              child: _buildBadge(
                context,
                icon: Icons.diamond_rounded,
                iconColor: const Color(0xFF0EA5E9),
                tintColor: const Color(0xFF0EA5E9),
                value: '${gami.points}',
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) => const NutriPointsDialog(),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 6),
          Semantics(
            button: true,
            label: 'Streak: ${gami.streakDays} Tage',
            child: Tooltip(
              message: 'Streak-Kalender',
              child: _buildBadge(
                context,
                icon: Icons.local_fire_department_rounded,
                iconColor: gami.isStreakActiveToday
                    ? const Color(0xFFF97316)
                    : textSecondary,
                tintColor: gami.isStreakActiveToday
                    ? const Color(0xFFF97316)
                    : textSecondary,
                value: '${gami.streakDays}',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const StreakCalendarScreen(),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 2),
          IconButton(
            tooltip: isDark ? 'Heller Modus' : 'Dunkler Modus',
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            onPressed: () {
              themeSettings.setThemeMode(
                isDark ? ThemeMode.light : ThemeMode.dark,
              );
            },
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: textPrimary,
              size: 21,
            ),
          ),
          IconButton(
            tooltip: 'Kalender',
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const StreakCalendarScreen(),
                ),
              );
            },
            icon: Icon(
              Icons.calendar_month_rounded,
              color: textPrimary,
              size: 21,
            ),
          ),
          IconButton(
            tooltip: 'App beenden',
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            onPressed: () => _showExitConfirmationDialog(context),
            icon: const Icon(
              Icons.power_settings_new_rounded,
              color: Colors.redAccent,
              size: 21,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 780;

          final primaryColumn = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildOverviewHeader(context),
              const SizedBox(height: 10),
              const CalorieOverviewSection(),
              const SizedBox(height: 16),
              _buildTipBanner(context),
              const SizedBox(height: 16),
              const FastingSummaryCard(),
            ],
          );

          final secondaryColumn = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section 3: Ernährung (Meals Today)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.nutrition,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: textPrimary,
                      letterSpacing: -0.3,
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
                    child: Text(
                      AppStrings.more,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.darkPrimary
                            : AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              CustomCard(
                padding: EdgeInsets.zero,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Column(
                    children: [
                      _buildMealRow(
                        context,
                        mealType: MealType.breakfast,
                        title: AppStrings.breakfast,
                        icon: Icons.coffee_rounded,
                        accentColor: const Color(0xFFF59E0B),
                        eatenCalories: journal
                            .getMeal(MealType.breakfast)
                            .totalCalories
                            .round(),
                        maxCalories: 609,
                      ),
                      Divider(color: cardBorder, height: 1),
                      _buildMealRow(
                        context,
                        mealType: MealType.lunch,
                        title: AppStrings.lunch,
                        icon: Icons.ramen_dining_rounded,
                        accentColor: const Color(0xFF10B981),
                        eatenCalories: journal
                            .getMeal(MealType.lunch)
                            .totalCalories
                            .round(),
                        maxCalories: 811,
                      ),
                      Divider(color: cardBorder, height: 1),
                      _buildMealRow(
                        context,
                        mealType: MealType.dinner,
                        title: AppStrings.dinner,
                        icon: Icons.rice_bowl_rounded,
                        accentColor: const Color(0xFF6366F1),
                        eatenCalories: journal
                            .getMeal(MealType.dinner)
                            .totalCalories
                            .round(),
                        maxCalories: 507,
                      ),
                      Divider(color: cardBorder, height: 1),
                      _buildMealRow(
                        context,
                        mealType: MealType.snack,
                        title: AppStrings.snacks,
                        icon: Icons.apple_rounded,
                        accentColor: const Color(0xFFEC4899),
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

              // Section 4: Wasserzähler
              Text(
                AppStrings.waterCounter,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 10),
              CustomCard(
                child: Column(
                  children: [
                    Text(
                      AppStrings.water,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Ziel: ${Formatters.formatLiters(water.waterGoalLiters)}',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      Formatters.formatLiters(water.currentLiters),
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Glass Icons Grid Row
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: List.generate(8, (index) {
                        final filledCount =
                            (water.currentLiters / 0.25).floor();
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
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 44,
                            height: 54,
                            decoration: BoxDecoration(
                              color: isFilled
                                  ? AppColors.waterBlue
                                  : (isDark
                                      ? AppColors.darkSurfaceVariant
                                      : AppColors.waterBg),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isFilled
                                    ? AppColors.waterBlue
                                    : (isDark
                                        ? AppColors.darkCardBorder
                                        : const Color(0xFFBAE6FD)),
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
                                  ? Icon(
                                      Icons.add_rounded,
                                      color: textPrimary,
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

              // Section 5: Körperwerte
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.bodyValues,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: textPrimary,
                      letterSpacing: -0.3,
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
                    child: Text(
                      AppStrings.more,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.darkPrimary
                            : AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              CustomCard(
                child: Column(
                  children: [
                    Text(
                      AppStrings.weight,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Ziel: ${Formatters.formatWeight(weight.targetWeightKg)}',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularIconButton(
                          icon: Icons.remove_rounded,
                          tooltip: 'Gewicht verringern',
                          onPressed: () => weight.decrementWeight(),
                        ),
                        const SizedBox(width: 18),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              Formatters.formatWeight(weight.currentWeightKg),
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: textPrimary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 18),
                        CircularIconButton(
                          icon: Icons.add_rounded,
                          tooltip: 'Gewicht erhöhen',
                          onPressed: () => weight.incrementWeight(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Section 6: Aktivitäten
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.activities,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: textPrimary,
                      letterSpacing: -0.3,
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
                    child: Text(
                      AppStrings.more,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.darkPrimary
                            : AppColors.primary,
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
                  (act) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: CustomCard(
                      padding: const EdgeInsets.all(14),
                      borderRadius: 18,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.waterBlue.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _getIconData(act.iconCodePoint),
                              color: AppColors.waterBlue,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  act.title,
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${act.durationMinutes} Min · ${act.burnedKcal} kcal',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Aktivität löschen',
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              color: textSecondary,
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
                ),
              ],

              const SizedBox(height: 24),

              // Section 7: Notizen
              Text(
                AppStrings.notes,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 8),
              const TodayNotesCard(),
            ],
          );

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(16, 8, 16, bottomNavClearance),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1020),
                child: isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 5, child: primaryColumn),
                          const SizedBox(width: 24),
                          Expanded(flex: 6, child: secondaryColumn),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          primaryColumn,
                          const SizedBox(height: 24),
                          secondaryColumn,
                        ],
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOverviewHeader(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          AppStrings.overview,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const HeuteDetailsScreen()),
            );
          },
          child: Text(
            AppStrings.details,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.darkPrimary : AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTipBanner(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.textPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;

    return CustomCard(
      padding: const EdgeInsets.all(18),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [
                AppColors.darkTipGradientStart,
                AppColors.darkTipGradientEnd,
              ]
            : const [AppColors.tipGradientStart, AppColors.tipGradientEnd],
      ),
      borderColor: isDark
          ? const Color(0xFF3A4D3E)
          : const Color(0xFFE7DFC4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TAGES-TIPP',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: isDark
                        ? const Color(0xFFFCD34D)
                        : const Color(0xFFB45309),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Ausgewogen bleiben',
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Trinke morgens direkt 500 ml Wasser für optimalen Start.',
                  style: TextStyle(
                    fontSize: 13,
                    color: textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          DarkPillButton(
            label: 'Lesen',
            height: 44,
            onPressed: () {},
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
    required Color accentColor,
    required int eatenCalories,
    required int maxCalories,
  }) {
    final themeSettings = context.watch<ThemeSettingsProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final bgColor = themeSettings.getMealColor(mealType, isDark: isDark);
    final defaultBg = isDark ? AppColors.darkSurface : AppColors.surface;
    final isCustomColor = bgColor.toARGB32() != defaultBg.toARGB32();
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.textPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;
    final trackColor = isDark
        ? AppColors.darkSurfaceVariant
        : const Color(0xFFE7EFEA);
    final ratio = maxCalories > 0
        ? (eatenCalories / maxCalories).clamp(0.0, 1.0)
        : 0.0;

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
                  color: accentColor.withValues(alpha: isDark ? 0.2 : 0.12),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: accentColor, size: 24),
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
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: textSecondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: SizedBox(
                        height: 6,
                        width: double.infinity,
                        child: Stack(
                          alignment: Alignment.centerLeft,
                          children: [
                            Container(color: trackColor),
                            TweenAnimationBuilder<double>(
                              tween: Tween<double>(begin: 0, end: ratio),
                              duration: disableAnimations
                                  ? Duration.zero
                                  : const Duration(milliseconds: 550),
                              curve: Curves.easeOutCubic,
                              builder: (context, animatedRatio, _) {
                                return FractionallySizedBox(
                                  widthFactor: animatedRatio,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: accentColor,
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.pill,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      eatenCalories > 0
                          ? '${Formatters.formatCalories(eatenCalories)} / ${Formatters.formatCalories(maxCalories)} kcal'
                          : 'Noch nichts eingetragen · Ziel ${Formatters.formatCalories(maxCalories)} kcal',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              CircularAddButton(
                tooltip: '$title hinzufügen',
                onPressed: () => _openFoodSearch(context, mealType),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required Color tintColor,
    required String value,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: tintColor.withValues(alpha: isDark ? 0.18 : 0.12),
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(
              color: tintColor.withValues(alpha: 0.25),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: iconColor, size: 17),
              const SizedBox(width: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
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
