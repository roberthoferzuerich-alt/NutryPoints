import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/l10n/app_strings.dart';
import '../../data/models/models.dart';
import '../../state/journal_provider.dart';
import 'custom_food_edit_dialog.dart';

class EditFoodEntryDialog extends StatefulWidget {
  final FoodEntry entry;

  const EditFoodEntryDialog({super.key, required this.entry});

  @override
  State<EditFoodEntryDialog> createState() => _EditFoodEntryDialogState();
}

class _EditFoodEntryDialogState extends State<EditFoodEntryDialog> {
  late TextEditingController _controller;
  late double _amount;

  @override
  void initState() {
    super.initState();
    _amount = widget.entry.amount;
    _controller = TextEditingController(text: _amount.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double get _factor => _amount / widget.entry.foodItem.servingSize;
  int get _calcCalories => (widget.entry.foodItem.calories * _factor).round();
  double get _calcProtein => widget.entry.foodItem.protein * _factor;
  double get _calcCarbs => widget.entry.foodItem.carbs * _factor;
  double get _calcFat => widget.entry.foodItem.fat * _factor;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: AppColors.surface,
      title: Row(
        children: [
          Expanded(
            child: Text(
              widget.entry.foodItem.name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
            tooltip: 'Nährwerte bearbeiten',
            onPressed: () {
              Navigator.of(context).pop();
              showDialog(
                context: context,
                builder: (_) => CustomFoodEditDialog(entry: widget.entry),
              );
            },
          ),
          IconButton(
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Colors.redAccent,
            ),
            tooltip: 'Eintrag löschen',
            onPressed: () async {
              await context.read<JournalProvider>().removeEntry(
                widget.entry.id,
              );
              if (context.mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${widget.entry.foodItem.name} entfernt.'),
                    backgroundColor: AppColors.primary,
                  ),
                );
              }
            },
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Menge in ${widget.entry.foodItem.servingUnit} anpassen:',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              autofocus: true,
              decoration: InputDecoration(
                suffixText: widget.entry.foodItem.servingUnit,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (val) {
                setState(() {
                  _amount = double.tryParse(val.trim()) ?? widget.entry.amount;
                });
              },
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _macroInfo('Kalorien', '$_calcCalories kcal'),
                    const SizedBox(width: 16),
                    _macroInfo('Eiweiß', '${_calcProtein.toStringAsFixed(1)}g'),
                    const SizedBox(width: 16),
                    _macroInfo(
                      'Kohlenhydr.',
                      '${_calcCarbs.toStringAsFixed(1)}g',
                    ),
                    const SizedBox(width: 16),
                    _macroInfo('Fett', '${_calcFat.toStringAsFixed(1)}g'),
                  ],
                ),
              ),
            ),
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
          onPressed: () async {
            await context.read<JournalProvider>().updateEntryAmount(
              widget.entry.id,
              _amount,
            );
            if (context.mounted) {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '${widget.entry.foodItem.name} auf ${_amount.round()} ${widget.entry.foodItem.servingUnit} aktualisiert.',
                  ),
                  backgroundColor: AppColors.primary,
                ),
              );
            }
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
    );
  }

  Widget _macroInfo(String title, String val) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          val,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
