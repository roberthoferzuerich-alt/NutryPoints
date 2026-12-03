import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/models.dart';
import '../../state/journal_provider.dart';

/// Dialog for logging calories and optional macros directly without searching.
class QuickAddDialog extends StatefulWidget {
  final MealType targetMealType;

  const QuickAddDialog({super.key, required this.targetMealType});

  @override
  State<QuickAddDialog> createState() => _QuickAddDialogState();
}

class _QuickAddDialogState extends State<QuickAddDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController(text: 'Schneller Eintrag');
  final _caloriesCtrl = TextEditingController();
  final _proteinCtrl = TextEditingController();
  final _carbsCtrl = TextEditingController();
  final _fatCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _caloriesCtrl.dispose();
    _proteinCtrl.dispose();
    _carbsCtrl.dispose();
    _fatCtrl.dispose();
    super.dispose();
  }

  double _parseDouble(String raw) {
    final normalized = raw.trim().replaceAll(',', '.');
    return double.tryParse(normalized) ?? 0.0;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameCtrl.text.trim().isEmpty
        ? 'Schneller Eintrag'
        : _nameCtrl.text.trim();
    final calories = _parseDouble(_caloriesCtrl.text);
    final protein = _parseDouble(_proteinCtrl.text);
    final carbs = _parseDouble(_carbsCtrl.text);
    final fat = _parseDouble(_fatCtrl.text);

    final quickItem = FoodItem(
      id: 'quick_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      brand: 'Quick-Add',
      servingSize: 1.0,
      servingUnit: 'Portion',
      calories: calories,
      protein: protein,
      carbs: carbs,
      fat: fat,
      isCustom: true,
    );

    context.read<JournalProvider>().addFoodEntry(
      mealType: widget.targetMealType,
      foodItem: quickItem,
      amount: 1.0,
    );

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.bolt_rounded, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text('Quick-Add (${widget.targetMealType.label})'),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Bezeichnung',
                  hintText: 'z. B. Kantinen-Teller',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _caloriesCtrl,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Kalorien (kcal) *',
                  hintText: 'z. B. 450',
                ),
                validator: (value) {
                  final parsed = _parseDouble(value ?? '');
                  if (parsed <= 0) {
                    return 'Bitte gültige Kalorien > 0 eingeben';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _carbsCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(labelText: 'KH (g)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _proteinCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(labelText: 'Prot (g)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _fatCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(labelText: 'Fett (g)'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Abbrechen'),
        ),
        ElevatedButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.check_rounded, size: 18),
          label: const Text('Hinzufügen'),
        ),
      ],
    );
  }
}
