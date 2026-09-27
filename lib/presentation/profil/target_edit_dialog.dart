import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/widgets/custom_button.dart';
import '../../data/models/models.dart';
import '../../state/profile_provider.dart';
import 'nutrition_targets_screen.dart';
import 'swiss_auto_calculator_dialog.dart';

class TargetEditDialog extends StatefulWidget {
  const TargetEditDialog({super.key});

  @override
  State<TargetEditDialog> createState() => _TargetEditDialogState();
}

class _TargetEditDialogState extends State<TargetEditDialog> {
  final _formKey = GlobalKey<FormState>();

  late int _calories;
  late double _protein;
  late double _carbs;
  late double _fat;
  late double _water;
  late double _targetWeight;

  @override
  void initState() {
    super.initState();
    final goals = context.read<ProfileProvider>().goals;
    _calories = goals.calorieGoal;
    _protein = goals.proteinGoal;
    _carbs = goals.carbsGoal;
    _fat = goals.fatGoal;
    _water = goals.waterGoalLiters;
    _targetWeight = goals.targetWeightKg;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: AppColors.surface,
      title: const Text(
        AppStrings.editGoals,
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: _calories.toString(),
                decoration: const InputDecoration(labelText: 'Tageskalorien (kcal)'),
                keyboardType: TextInputType.number,
                onSaved: (val) => _calories = int.tryParse(val ?? '') ?? _calories,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _water.toStringAsFixed(2),
                decoration: const InputDecoration(labelText: 'Wasserziel (Liter)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onSaved: (val) => _water = double.tryParse(val ?? '') ?? _water,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _targetWeight.toStringAsFixed(1),
                decoration: const InputDecoration(labelText: 'Zielgewicht (kg)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onSaved: (val) => _targetWeight = double.tryParse(val ?? '') ?? _targetWeight,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: _protein.toStringAsFixed(0),
                      decoration: const InputDecoration(labelText: 'Eiweiß (g)'),
                      keyboardType: TextInputType.number,
                      onSaved: (val) => _protein = double.tryParse(val ?? '') ?? _protein,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      initialValue: _carbs.toStringAsFixed(0),
                      decoration: const InputDecoration(labelText: 'Kohlenh. (g)'),
                      keyboardType: TextInputType.number,
                      onSaved: (val) => _carbs = double.tryParse(val ?? '') ?? _carbs,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      initialValue: _fat.toStringAsFixed(0),
                      decoration: const InputDecoration(labelText: 'Fett (g)'),
                      keyboardType: TextInputType.number,
                      onSaved: (val) => _fat = double.tryParse(val ?? '') ?? _fat,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  showDialog(
                    context: context,
                    builder: (_) => const SwissAutoCalculatorDialog(),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                icon: const Text('🇨🇭 ', style: TextStyle(fontSize: 16)),
                label: const Text(
                  'SGE / BLV Nährwerte automatisch berechnen 🪄',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const NutritionTargetsScreen(),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                icon: const Icon(Icons.tune_rounded, size: 18),
                label: const Text(
                  'Alle Höchstwerte manuell bearbeiten...',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AppStrings.cancel, style: TextStyle(color: AppColors.textSecondary)),
        ),
        DarkPillButton(
          label: AppStrings.save,
          height: 44,
          onPressed: () {
            _formKey.currentState!.save();
            final updatedGoals = NutritionGoals(
              calorieGoal: _calories,
              proteinGoal: _protein,
              carbsGoal: _carbs,
              fatGoal: _fat,
              waterGoalLiters: _water,
              targetWeightKg: _targetWeight,
            );

            context.read<ProfileProvider>().updateGoals(updatedGoals);
            Navigator.of(context).pop();

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Ziele erfolgreich aktualisiert!'),
                backgroundColor: AppColors.primary,
              ),
            );
          },
        ),
      ],
    );
  }
}
