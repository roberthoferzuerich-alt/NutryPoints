import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/swiss_nutrient_calculator.dart';
import '../../core/widgets/custom_button.dart';
import '../../state/profile_provider.dart';

class SwissAutoCalculatorDialog extends StatefulWidget {
  const SwissAutoCalculatorDialog({super.key});

  @override
  State<SwissAutoCalculatorDialog> createState() => _SwissAutoCalculatorDialogState();
}

class _SwissAutoCalculatorDialogState extends State<SwissAutoCalculatorDialog> {
  final int _age = 75;
  final double _weight = 83.0;
  bool _isMale = true;

  final _ageController = TextEditingController(text: '75');
  final _weightController = TextEditingController(text: '83.0');

  @override
  void dispose() {
    _ageController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _calculateAndSave() {
    final parsedAge = int.tryParse(_ageController.text.trim()) ?? _age;
    final parsedWeight = double.tryParse(_weightController.text.replaceAll(',', '.').trim()) ?? _weight;

    final calculatedGoals = SwissNutrientCalculator.calculateGoals(
      age: parsedAge,
      weightKg: parsedWeight,
      isMale: _isMale,
    );

    context.read<ProfileProvider>().updateGoals(calculatedGoals);

    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Text('🇨🇭 ', style: TextStyle(fontSize: 16)),
            Expanded(
              child: Text(
                'Schweizer SGE/BLV Nährwertziele für $parsedAge Jahre ($parsedWeight kg) erfolgreich berechnet & angewendet!',
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: AppColors.surface,
      title: const Row(
        children: [
          Text('🇨🇭 ', style: TextStyle(fontSize: 20)),
          Expanded(
            child: Text(
              'SGE / BLV Nährwertziele berechnen',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Berechnet automatisch alle 40+ Makro- und Mikronährstoff-Höchstwerte basierend auf den wissenschaftlichen Schweizer SGE/BLV-Empfehlungen.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.3),
            ),
            const SizedBox(height: 16),

            // Gender selector
            const Text('Geschlecht', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('♂️ Männlich')),
                    selected: _isMale,
                    onSelected: (val) => setState(() => _isMale = true),
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.background,
                    labelStyle: TextStyle(
                      color: _isMale ? Colors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('♀️ Weiblich')),
                    selected: !_isMale,
                    onSelected: (val) => setState(() => _isMale = false),
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.background,
                    labelStyle: TextStyle(
                      color: !_isMale ? Colors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Age & Weight inputs
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ageController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Alter (Jahre)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _weightController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Gewicht (kg)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Highlights preview
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Berechnete Richtwerte:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.primary),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '• Eiweiß: 1.15 g/kg (Sarkopenie-Schutz im Alter)\n'
                    '• Kalorien: Mifflin-St Jeor Formel (angepasst)\n'
                    '• Vitamin D: 20 µg (800 IE) Knochenschutz\n'
                    '• Salz: max. 5g (Blutdruckschutz)\n'
                    '• Alle 40+ Vitamine & Mineralstoffe inklusive',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.3),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Abbrechen', style: TextStyle(color: AppColors.textSecondary)),
        ),
        DarkPillButton(
          label: 'Automatisch anwenden 🪄',
          height: 44,
          onPressed: _calculateAndSave,
        ),
      ],
    );
  }
}
