import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/l10n/app_strings.dart';
import '../../data/models/models.dart';
import '../../data/repositories/repositories.dart';
import '../../state/journal_provider.dart';

class CustomFoodEditDialog extends StatefulWidget {
  final FoodEntry entry;

  const CustomFoodEditDialog({super.key, required this.entry});

  @override
  State<CustomFoodEditDialog> createState() => _CustomFoodEditDialogState();
}

class _CustomFoodEditDialogState extends State<CustomFoodEditDialog> {
  late TextEditingController _kcalController;
  late TextEditingController _proteinController;
  late TextEditingController _carbsController;
  late TextEditingController _fatController;
  late TextEditingController _sugarController;
  late TextEditingController _fiberController;

  @override
  void initState() {
    super.initState();
    final food = widget.entry.foodItem;
    // We edit the values based on 100g (or whatever the serving size is)
    // To keep it simple, we just show the exact values of the FoodItem (which is per servingSize).
    _kcalController = TextEditingController(
      text: food.calories.toStringAsFixed(0),
    );
    _proteinController = TextEditingController(
      text: food.protein.toStringAsFixed(1),
    );
    _carbsController = TextEditingController(
      text: food.carbs.toStringAsFixed(1),
    );
    _fatController = TextEditingController(text: food.fat.toStringAsFixed(1));
    _sugarController = TextEditingController(
      text: food.sugar.toStringAsFixed(1),
    );
    _fiberController = TextEditingController(
      text: food.fiber.toStringAsFixed(1),
    );
  }

  @override
  void dispose() {
    _kcalController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _sugarController.dispose();
    _fiberController.dispose();
    super.dispose();
  }

  Future<void> _saveCustomFood() async {
    final kcal = double.tryParse(_kcalController.text.trim()) ?? 0.0;
    final protein = double.tryParse(_proteinController.text.trim()) ?? 0.0;
    final carbs = double.tryParse(_carbsController.text.trim()) ?? 0.0;
    final fat = double.tryParse(_fatController.text.trim()) ?? 0.0;
    final sugar = double.tryParse(_sugarController.text.trim()) ?? 0.0;
    final fiber = double.tryParse(_fiberController.text.trim()) ?? 0.0;

    final oldFood = widget.entry.foodItem;

    // Create updated food item
    final updatedFood = oldFood.copyWith(
      id: oldFood.id.startsWith('custom_')
          ? oldFood.id
          : 'custom_${oldFood.id}',
      calories: kcal,
      protein: protein,
      carbs: carbs,
      fat: fat,
      sugar: sugar,
      fiber: fiber,
      isCustom: true,
      dataSourceNote: 'Manuell korrigiert',
    );

    // Save to persistent repository
    final repo = HybridFoodRepository();
    await repo.addCustomFood(updatedFood);

    // Update current journal entry
    final updatedEntry = widget.entry.copyWith(foodItem: updatedFood);
    if (mounted) {
      await context.read<JournalProvider>().updateEntry(updatedEntry);
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${updatedFood.name} wurde aktualisiert.'),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final food = widget.entry.foodItem;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: AppColors.surface,
      title: Text(
        'Nährwerte bearbeiten',
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${food.name}\n(pro ${food.servingSize.round()} ${food.servingUnit})',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            _buildRow('Kalorien (kcal)', _kcalController),
            const SizedBox(height: 12),
            _buildRow('Eiweiß (g)', _proteinController),
            const SizedBox(height: 12),
            _buildRow('Kohlenhydrate (g)', _carbsController),
            const SizedBox(height: 12),
            _buildRow('davon Zucker (g)', _sugarController),
            const SizedBox(height: 12),
            _buildRow('Fett (g)', _fatController),
            const SizedBox(height: 12),
            _buildRow('Ballaststoffe (g)', _fiberController),
            const SizedBox(height: 12), // Extra padding an der Unterseite
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            AppStrings.cancel,
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        ElevatedButton(
          onPressed: _saveCustomFood,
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
    );
  }

  Widget _buildRow(String label, TextEditingController controller) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            label,
            style: const TextStyle(color: AppColors.textPrimary),
          ),
        ),
        Expanded(
          flex: 2,
          child: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textAlign: TextAlign.right,
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
