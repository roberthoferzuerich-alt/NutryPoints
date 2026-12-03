import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/custom_button.dart';
import '../../data/models/models.dart';
import '../../state/journal_provider.dart';
import '../food_entry/food_search_screen.dart';
import '../food_entry/edit_food_entry_dialog.dart';
import '../heute/daily_nutrition_analysis_screen.dart';
import '../food_entry/cookmate_import_dialog.dart';
import 'copy_meal_screen.dart';
import 'meal_templates_screen.dart';
import '../../state/theme_settings_provider.dart';
import '../../state/meal_template_provider.dart';

class TagebuchScreen extends StatelessWidget {
  const TagebuchScreen({super.key});

  Future<void> _selectDate(
    BuildContext context,
    JournalProvider journal,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: journal.selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      journal.setSelectedDate(picked);
    }
  }

  void _openSearch(BuildContext context, MealType mealType) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FoodSearchScreen(targetMealType: mealType),
      ),
    );
  }

  Future<void> _saveAsTemplateDialog(
    BuildContext context,
    MealType type,
    String defaultTitle,
    List<FoodEntry> entries,
  ) async {
    final ctrl = TextEditingController(text: 'Mein $defaultTitle');
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Als Vorlage speichern'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Name der Vorlage',
            hintText: 'z. B. Power-Frühstück',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Abbrechen'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Speichern'),
          ),
        ],
      ),
    );

    if (name != null && name.isNotEmpty && context.mounted) {
      await context.read<MealTemplateProvider>().createFromEntries(
        name: name,
        defaultMealType: type,
        entries: entries,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vorlage „$name“ gespeichert!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final journal = context.watch<JournalProvider>();
    final now = DateTime.now();
    final isToday =
        journal.selectedDate.year == now.year &&
        journal.selectedDate.month == now.month &&
        journal.selectedDate.day == now.day;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          AppStrings.navTagebuch,
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmarks_outlined, color: AppColors.primary),
            tooltip: 'Mahlzeiten-Vorlagen',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const MealTemplatesScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Text('👨‍🍳', style: TextStyle(fontSize: 20)),
            tooltip: 'Cookmate Rezept-Import',
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) =>
                    const CookmateImportDialog(targetMealType: MealType.lunch),
              );
            },
          ),
          IconButton(
            icon: const Icon(
              Icons.calendar_month_rounded,
              color: AppColors.primary,
            ),
            onPressed: () => _selectDate(context, journal),
          ),
        ],
      ),
      body: Column(
        children: [
          // Date Switcher Header (< Date >)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: AppColors.surface,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left_rounded, size: 28),
                  onPressed: () {
                    journal.setSelectedDate(
                      journal.selectedDate.subtract(const Duration(days: 1)),
                    );
                  },
                ),
                GestureDetector(
                  onTap: () => _selectDate(context, journal),
                  child: Text(
                    Formatters.formatDateFull(journal.selectedDate),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right_rounded, size: 28),
                  onPressed: () {
                    journal.setSelectedDate(
                      journal.selectedDate.add(const Duration(days: 1)),
                    );
                  },
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: AppColors.cardBorder),

          // List of Meals
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              children: [
                _buildMealCard(
                  context,
                  journal,
                  MealType.breakfast,
                  AppStrings.breakfast,
                  Icons.coffee_rounded,
                  isToday,
                ),
                const SizedBox(height: 16),
                _buildMealCard(
                  context,
                  journal,
                  MealType.lunch,
                  AppStrings.lunch,
                  Icons.ramen_dining_rounded,
                  isToday,
                ),
                const SizedBox(height: 16),
                _buildMealCard(
                  context,
                  journal,
                  MealType.dinner,
                  AppStrings.dinner,
                  Icons.rice_bowl_rounded,
                  isToday,
                ),
                const SizedBox(height: 16),
                _buildMealCard(
                  context,
                  journal,
                  MealType.snack,
                  AppStrings.snacks,
                  Icons.apple_rounded,
                  isToday,
                ),
                const SizedBox(height: 24),

                // Daily Summary Card at Bottom
                CustomCard(
                  backgroundColor: AppColors.primaryLight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        AppStrings.dailySummary,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildSummaryItem(
                            'Kalorien',
                            '${journal.totalEatenCalories} kcal',
                          ),
                          _buildSummaryItem(
                            'Eiweiß',
                            Formatters.formatGram(journal.totalProtein),
                          ),
                          _buildSummaryItem(
                            'Kohlenhydr.',
                            Formatters.formatGram(journal.totalCarbs),
                          ),
                          _buildSummaryItem(
                            'Fett',
                            Formatters.formatGram(journal.totalFat),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: DarkPillButton(
                          label: 'Detaillierte Nährwert-Analyse 📊',
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    const DailyNutritionAnalysisScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 80), // Padding for FAB
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openSearch(context, MealType.breakfast),
        backgroundColor: AppColors.darkButton,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          AppStrings.addFood,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildMealCard(
    BuildContext context,
    JournalProvider journal,
    MealType type,
    String title,
    IconData icon,
    bool isToday,
  ) {
    final meal = journal.getMeal(type);
    final entries = meal.entries;
    final themeSettings = context.watch<ThemeSettingsProvider>();
    final bgColor = themeSettings.getMealColor(type);

    return CustomCard(
      backgroundColor: bgColor,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Meal Header Row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Text(
                '${meal.totalCalories.round()} kcal',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              if (entries.isNotEmpty)
                IconButton(
                  icon: const Icon(
                    Icons.bookmark_add_outlined,
                    color: AppColors.primary,
                    size: 22,
                  ),
                  tooltip: 'Als Vorlage speichern',
                  onPressed: () => _saveAsTemplateDialog(
                    context,
                    type,
                    title,
                    entries,
                  ),
                ),
              if (!isToday && entries.isNotEmpty)
                IconButton(
                  icon: const Icon(
                    Icons.copy_rounded,
                    color: AppColors.primary,
                  ),
                  tooltip: 'In heutigen Tag kopieren',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            CopyMealScreen(mealType: type, entries: entries),
                      ),
                    );
                  },
                ),
              CircularAddButton(
                size: 36,
                onPressed: () => _openSearch(context, type),
              ),
            ],
          ),

          if (entries.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(color: AppColors.cardBorder, height: 1),
            const SizedBox(height: 8),

            // Entries List
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: entries.length,
              separatorBuilder: (context, index) =>
                  const Divider(color: AppColors.cardBorder, height: 1),
              itemBuilder: (context, index) {
                final entry = entries[index];
                return InkWell(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => EditFoodEntryDialog(entry: entry),
                    );
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8.0,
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
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${entry.amount.toStringAsFixed(0)} ${entry.foodItem.servingUnit} • E: ${entry.calculatedProtein.toStringAsFixed(1)}g | K: ${entry.calculatedCarbs.toStringAsFixed(1)}g | F: ${entry.calculatedFat.toStringAsFixed(1)}g',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${entry.calculatedCalories.round()} kcal',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          tooltip: 'Menge bearbeiten',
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
                );
              },
            ),
          ] else ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                AppStrings.noEntriesYet,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryDark,
          ),
        ),
      ],
    );
  }
}
