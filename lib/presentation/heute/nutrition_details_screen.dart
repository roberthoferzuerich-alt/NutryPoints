import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/l10n/app_strings.dart';
import '../../data/models/models.dart';
import '../../state/journal_provider.dart';
import '../food_entry/edit_food_entry_dialog.dart';
import '../food_entry/food_search_screen.dart';

class NutritionDetailsScreen extends StatefulWidget {
  const NutritionDetailsScreen({super.key});

  @override
  State<NutritionDetailsScreen> createState() => _NutritionDetailsScreenState();
}

class _NutritionDetailsScreenState extends State<NutritionDetailsScreen> {
  bool _isEditingMode = false;

  void _openFoodSearch(MealType mealType) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FoodSearchScreen(targetMealType: mealType),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final journal = context.watch<JournalProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary, size: 24),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          AppStrings.nutrition, // Ernährung
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isEditingMode ? Icons.check_rounded : Icons.edit_outlined,
              color: AppColors.textPrimary,
              size: 22,
            ),
            tooltip: _isEditingMode ? 'Fertig' : 'Bearbeiten',
            onPressed: () {
              setState(() {
                _isEditingMode = !_isEditingMode;
              });
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        children: [
          _buildMealSection(
            context,
            journal: journal,
            mealType: MealType.breakfast,
            title: AppStrings.breakfast,
            emoji: '☕',
            iconData: Icons.coffee_rounded,
          ),
          const SizedBox(height: 24),
          _buildMealSection(
            context,
            journal: journal,
            mealType: MealType.lunch,
            title: AppStrings.lunch,
            emoji: '🍝',
            iconData: Icons.ramen_dining_rounded,
          ),
          const SizedBox(height: 24),
          _buildMealSection(
            context,
            journal: journal,
            mealType: MealType.dinner,
            title: AppStrings.dinner,
            emoji: '🥗',
            iconData: Icons.rice_bowl_rounded,
          ),
          const SizedBox(height: 24),
          _buildMealSection(
            context,
            journal: journal,
            mealType: MealType.snack,
            title: AppStrings.snacks,
            emoji: '🍎',
            iconData: Icons.apple_rounded,
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildMealSection(
    BuildContext context, {
    required JournalProvider journal,
    required MealType mealType,
    required String title,
    required String emoji,
    required IconData iconData,
  }) {
    final meal = journal.getMeal(mealType);
    final entries = meal.entries;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Meal Title & Total Calories Header Row
        InkWell(
          onTap: () => _openFoodSearch(mealType),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6.0),
            child: Row(
              children: [
                // Emoji Icon
                Text(
                  emoji,
                  style: const TextStyle(fontSize: 22),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                Text(
                  '${meal.totalCalories.round()} kcal',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 4),

        // Food Entry Rows
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Noch keine Einträge',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade500,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _openFoodSearch(mealType),
                  icon: const Icon(Icons.add, size: 16, color: AppColors.primary),
                  label: const Text(
                    'Hinzufügen',
                    style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: entries.length,
            separatorBuilder: (context, index) => const Divider(
              height: 1,
              color: Color(0xFFE2E8F0),
            ),
            itemBuilder: (context, index) {
              final entry = entries[index];
              return _buildFoodEntryRow(context, journal, entry);
            },
          ),

        const SizedBox(height: 8),
        const Divider(height: 1, color: Color(0xFFE2E8F0)),
      ],
    );
  }

  Widget _buildFoodEntryRow(BuildContext context, JournalProvider journal, FoodEntry entry) {
    // Format serving description string
    String portionDesc;
    if (entry.foodItem.servingUnit == 'Stück' || entry.foodItem.servingUnit == 'Ei' || entry.foodItem.servingUnit == 'Wurst') {
      portionDesc = '${(entry.amount / entry.foodItem.servingSize).toStringAsFixed(0)} ${entry.foodItem.servingUnit} (${entry.amount.round()} g)';
    } else if (entry.foodItem.servingUnit == 'Scheibe' || entry.foodItem.servingUnit == 'Scheiben') {
      final count = (entry.amount / 45).round();
      portionDesc = '${count > 0 ? count : 1} Scheiben (${entry.amount.round()} g)';
    } else if (entry.foodItem.servingUnit == 'Tasse' || entry.foodItem.servingUnit == 'Glas') {
      portionDesc = '1 Tasse, groß (${entry.amount.round()} ml)';
    } else if (entry.foodItem.servingUnit == 'Portion') {
      portionDesc = '1 Portion (${entry.amount.round()} g)';
    } else {
      portionDesc = '${entry.amount.round()} ${entry.foodItem.servingUnit}';
    }

    return InkWell(
      onTap: () {
        showDialog(
          context: context,
          builder: (_) => EditFoodEntryDialog(entry: entry),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14.0),
        child: Row(
          children: [
            // Delete button when in editing mode
            if (_isEditingMode)
              IconButton(
                icon: const Icon(Icons.remove_circle_outline, color: AppColors.error, size: 22),
                onPressed: () {
                  journal.removeEntry(entry.id);
                },
              ),

            // Food Name & Portion Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.foodItem.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    portionDesc,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 12),

            // Calories amount
            Text(
              '${entry.calculatedCalories.round()} kcal',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(width: 8),

            // Right Chevron Icon (matching reference screenshot)
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF64748B),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
