import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/custom_button.dart';
import '../../data/models/models.dart';
import '../../state/journal_provider.dart';

class CopyMealScreen extends StatefulWidget {
  final MealType mealType;
  final List<FoodEntry> entries;

  const CopyMealScreen({
    super.key,
    required this.mealType,
    required this.entries,
  });

  @override
  State<CopyMealScreen> createState() => _CopyMealScreenState();
}

class _CopyMealScreenState extends State<CopyMealScreen> {
  final Set<String> _selectedEntryIds = {};

  @override
  void initState() {
    super.initState();
    // Alle standardmäßig auswählen
    for (var entry in widget.entries) {
      _selectedEntryIds.add(entry.id);
    }
  }

  void _setSelection(String id, bool isSelected) {
    setState(() {
      if (isSelected) {
        _selectedEntryIds.add(id);
      } else {
        _selectedEntryIds.remove(id);
      }
    });
  }

  void _copyToToday() async {
    final entriesToCopy = widget.entries
        .where((e) => _selectedEntryIds.contains(e.id))
        .toList();

    if (entriesToCopy.isNotEmpty) {
      await context.read<JournalProvider>().copyEntriesToToday(entriesToCopy);
      if (mounted) {
        final names = entriesToCopy.map((e) => e.foodItem.name).join(', ');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${entriesToCopy.length} Element(e) kopiert: $names'),
            backgroundColor: AppColors.primary,
            duration: const Duration(seconds: 4),
          ),
        );
        Navigator.of(context).pop();
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bitte wähle mindestens ein Element aus.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Kopieren nach Heute',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Wähle die Lebensmittel aus der Mahlzeit "${widget.mealType.label}", die du in den heutigen Tag kopieren möchtest:',
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: widget.entries.length,
              itemBuilder: (context, index) {
                final entry = widget.entries[index];
                final isSelected = _selectedEntryIds.contains(entry.id);
                return CheckboxListTile(
                  activeColor: AppColors.primary,
                  title: Text(
                    entry.foodItem.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${entry.amount.toStringAsFixed(0)} ${entry.foodItem.servingUnit} • ${entry.calculatedCalories.round()} kcal',
                  ),
                  value: isSelected,
                  onChanged: (bool? value) {
                    if (value != null) {
                      _setSelection(entry.id, value);
                    }
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 4,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                child: DarkPillButton(
                  label: 'Ausgewählte kopieren',
                  height: 52,
                  onPressed: _copyToToday,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
