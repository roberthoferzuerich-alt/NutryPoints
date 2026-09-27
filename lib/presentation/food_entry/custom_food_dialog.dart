import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/widgets/custom_button.dart';
import '../../data/mock/swiss_food_database.dart';
import '../../data/models/models.dart';
import '../../state/journal_provider.dart';

class CustomFoodDialog extends StatefulWidget {
  final MealType targetMealType;

  const CustomFoodDialog({super.key, required this.targetMealType});

  @override
  State<CustomFoodDialog> createState() => _CustomFoodDialogState();
}

class _CustomFoodDialogState extends State<CustomFoodDialog> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController(text: '');
  final _caloriesController = TextEditingController(text: '200');
  final _proteinController = TextEditingController(text: '10');
  final _carbsController = TextEditingController(text: '20');
  final _fatController = TextEditingController(text: '5');
  final _sugarController = TextEditingController(text: '0');
  final _saltController = TextEditingController(text: '0');
  final _saturatedFatController = TextEditingController(text: '0');

  // Optionale / erweiterte Nährwerte
  final _fiberController = TextEditingController(text: '0');
  final _cholesterolController = TextEditingController(text: '0');
  final _sodiumController = TextEditingController(text: '0');
  final _potassiumController = TextEditingController(text: '0');
  final _calciumController = TextEditingController(text: '0');
  final _ironController = TextEditingController(text: '0');
  final _magnesiumController = TextEditingController(text: '0');
  final _vitaminCController = TextEditingController(text: '0');
  final _vitaminDController = TextEditingController(text: '0');
  final _vitaminB12Controller = TextEditingController(text: '0');

  FoodItem? _selectedSwissTemplate;

  bool _showAllFullNames = false;
  final Set<String> _visibleHelpFields = {};

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _sugarController.dispose();
    _saltController.dispose();
    _saturatedFatController.dispose();
    _fiberController.dispose();
    _cholesterolController.dispose();
    _sodiumController.dispose();
    _potassiumController.dispose();
    _calciumController.dispose();
    _ironController.dispose();
    _magnesiumController.dispose();
    _vitaminCController.dispose();
    _vitaminDController.dispose();
    _vitaminB12Controller.dispose();
    super.dispose();
  }

  void _applySwissTemplate(FoodItem item) {
    setState(() {
      _selectedSwissTemplate = item;
      _nameController.text = item.name;
      _caloriesController.text = _formatNum(item.calories);
      _proteinController.text = _formatNum(item.protein);
      _carbsController.text = _formatNum(item.carbs);
      _fatController.text = _formatNum(item.fat);
      _sugarController.text = _formatNum(item.sugar);
      _saltController.text = _formatNum(item.salt);
      _saturatedFatController.text = _formatNum(item.saturatedFat);
      _fiberController.text = _formatNum(item.fiber);
      _cholesterolController.text = _formatNum(item.cholesterol);
      _sodiumController.text = _formatNum(item.sodium);
      _potassiumController.text = _formatNum(item.potassium);
      _calciumController.text = _formatNum(item.calcium);
      _ironController.text = _formatNum(item.iron);
      _magnesiumController.text = _formatNum(item.magnesium);
      _vitaminCController.text = _formatNum(item.vitaminC);
      _vitaminDController.text = _formatNum(item.vitaminD);
      _vitaminB12Controller.text = _formatNum(item.vitaminB12);
    });
  }

  String _formatNum(double val) {
    return val == val.roundToDouble() ? val.toInt().toString() : val.toStringAsFixed(1);
  }

  void _toggleHelp(String key) {
    setState(() {
      if (_visibleHelpFields.contains(key)) {
        _visibleHelpFields.remove(key);
      } else {
        _visibleHelpFields.add(key);
      }
    });
  }

  Widget _buildNutrientField({
    required String labelKey,
    required String labelText,
    required String fullName,
    required TextEditingController controller,
  }) {
    final isVisible = _showAllFullNames || _visibleHelpFields.contains(labelKey);
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: labelText,
        helperText: isVisible ? fullName : null,
        helperMaxLines: 2,
        helperStyle: const TextStyle(
          color: AppColors.primary,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
        suffixIconConstraints: const BoxConstraints(
          minWidth: 28,
          minHeight: 28,
          maxWidth: 28,
          maxHeight: 28,
        ),
        suffixIcon: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _toggleHelp(labelKey),
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: Icon(
              isVisible ? Icons.info : Icons.info_outline,
              size: 16,
              color: isVisible ? AppColors.primary : AppColors.textSecondary.withValues(alpha: 0.6),
            ),
          ),
        ),
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: AppColors.surface,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Eigenes Lebensmittel',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          IconButton(
            icon: Icon(
              _showAllFullNames ? Icons.info : Icons.info_outline,
              color: _showAllFullNames ? AppColors.primary : AppColors.textSecondary,
              size: 22,
            ),
            tooltip: 'Namen aus/einblenden',
            onPressed: () {
              setState(() {
                _showAllFullNames = !_showAllFullNames;
              });
            },
          ),
        ],
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Swiss BLV Reference Dropdown Template Picker
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<FoodItem>(
                    isExpanded: true,
                    hint: const Row(
                      children: [
                        Text('🇨🇭 ', style: TextStyle(fontSize: 16)),
                        Expanded(
                          child: Text(
                            'Schweizer BLV Referenz-Vorlage wählen...',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    value: _selectedSwissTemplate,
                    onChanged: (item) {
                      if (item != null) {
                        _applySwissTemplate(item);
                      }
                    },
                    items: SwissFoodDatabase.items.map((item) {
                      return DropdownMenuItem<FoodItem>(
                        value: item,
                        child: Text(
                          '🇨🇭 ${item.name}',
                          style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Name (z.B. Selbstgebackenes Brot)',
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Bitte Namen eingeben' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _caloriesController,
                decoration: const InputDecoration(labelText: 'Kalorien (kcal) per 100g'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildNutrientField(
                      labelKey: 'protein',
                      labelText: 'Eiweiß (g)',
                      fullName: 'Eiweiß (Gramm)',
                      controller: _proteinController,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildNutrientField(
                      labelKey: 'carbs',
                      labelText: 'Kohlenh. (g)',
                      fullName: 'Kohlenhydrate (Gramm)',
                      controller: _carbsController,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildNutrientField(
                      labelKey: 'fat',
                      labelText: 'Fett (g)',
                      fullName: 'Fett (Gramm)',
                      controller: _fatController,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildNutrientField(
                      labelKey: 'sugar',
                      labelText: 'Zucker (g)',
                      fullName: 'Zucker (Gramm)',
                      controller: _sugarController,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildNutrientField(
                      labelKey: 'salt',
                      labelText: 'Salz (g)',
                      fullName: 'Salz (Gramm)',
                      controller: _saltController,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildNutrientField(
                      labelKey: 'satFat',
                      labelText: 'Gesätt. Fett (g)',
                      fullName: 'Gesättigte Fettsäuren (Gramm)',
                      controller: _saturatedFatController,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(top: 8),
                  title: const Text(
                    'Weitere Nährwerte & Vitamine (BLV)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildNutrientField(
                            labelKey: 'fiber',
                            labelText: 'Ballastst. (g)',
                            fullName: 'Ballaststoffe (Gramm)',
                            controller: _fiberController,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildNutrientField(
                            labelKey: 'sodium',
                            labelText: 'Natrium (mg)',
                            fullName: 'Natrium (Milligramm)',
                            controller: _sodiumController,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildNutrientField(
                            labelKey: 'cholesterol',
                            labelText: 'Cholest. (mg)',
                            fullName: 'Cholesterin (Milligramm)',
                            controller: _cholesterolController,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildNutrientField(
                            labelKey: 'potassium',
                            labelText: 'Kalium (mg)',
                            fullName: 'Kalium (Milligramm)',
                            controller: _potassiumController,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildNutrientField(
                            labelKey: 'calcium',
                            labelText: 'Calcium (mg)',
                            fullName: 'Calcium (Milligramm)',
                            controller: _calciumController,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildNutrientField(
                            labelKey: 'iron',
                            labelText: 'Eisen (mg)',
                            fullName: 'Eisen (Milligramm)',
                            controller: _ironController,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildNutrientField(
                            labelKey: 'magnesium',
                            labelText: 'Magnesium (mg)',
                            fullName: 'Magnesium (Milligramm)',
                            controller: _magnesiumController,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildNutrientField(
                            labelKey: 'vitC',
                            labelText: 'Vitamin C (mg)',
                            fullName: 'Vitamin C (Milligramm)',
                            controller: _vitaminCController,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildNutrientField(
                            labelKey: 'vitD',
                            labelText: 'Vitamin D (mcg)',
                            fullName: 'Vitamin D (Mikrogramm)',
                            controller: _vitaminDController,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildNutrientField(
                            labelKey: 'vitB12',
                            labelText: 'Vit. B12 (mcg)',
                            fullName: 'Vitamin B12 (Mikrogramm)',
                            controller: _vitaminB12Controller,
                          ),
                        ),
                      ],
                    ),
                  ],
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
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              final name = _nameController.text.trim();
              final calories = double.tryParse(_caloriesController.text.replaceAll(',', '.')) ?? 0;
              final protein = double.tryParse(_proteinController.text.replaceAll(',', '.')) ?? 0;
              final carbs = double.tryParse(_carbsController.text.replaceAll(',', '.')) ?? 0;
              final fat = double.tryParse(_fatController.text.replaceAll(',', '.')) ?? 0;
              final sugar = double.tryParse(_sugarController.text.replaceAll(',', '.')) ?? 0;
              final salt = double.tryParse(_saltController.text.replaceAll(',', '.')) ?? 0;
              final saturatedFat = double.tryParse(_saturatedFatController.text.replaceAll(',', '.')) ?? 0;
              final fiber = double.tryParse(_fiberController.text.replaceAll(',', '.')) ?? 0;
              final cholesterol = double.tryParse(_cholesterolController.text.replaceAll(',', '.')) ?? 0;
              final sodium = double.tryParse(_sodiumController.text.replaceAll(',', '.')) ?? 0;
              final potassium = double.tryParse(_potassiumController.text.replaceAll(',', '.')) ?? 0;
              final calcium = double.tryParse(_calciumController.text.replaceAll(',', '.')) ?? 0;
              final iron = double.tryParse(_ironController.text.replaceAll(',', '.')) ?? 0;
              final magnesium = double.tryParse(_magnesiumController.text.replaceAll(',', '.')) ?? 0;
              final vitaminC = double.tryParse(_vitaminCController.text.replaceAll(',', '.')) ?? 0;
              final vitaminD = double.tryParse(_vitaminDController.text.replaceAll(',', '.')) ?? 0;
              final vitaminB12 = double.tryParse(_vitaminB12Controller.text.replaceAll(',', '.')) ?? 0;

              final customItem = FoodItem(
                id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                name: name,
                servingSize: 100,
                servingUnit: 'g',
                calories: calories,
                protein: protein,
                carbs: carbs,
                fat: fat,
                sugar: sugar,
                salt: salt,
                saturatedFat: saturatedFat,
                fiber: fiber,
                cholesterol: cholesterol,
                sodium: sodium,
                potassium: potassium,
                calcium: calcium,
                iron: iron,
                magnesium: magnesium,
                vitaminC: vitaminC,
                vitaminD: vitaminD,
                vitaminB12: vitaminB12,
                isCustom: true,
              );

              await context.read<JournalProvider>().addFoodEntry(
                    foodItem: customItem,
                    amount: 100,
                    mealType: widget.targetMealType,
                  );

              if (context.mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$name zum Tagebuch hinzugefügt.'),
                    backgroundColor: AppColors.primary,
                  ),
                );
              }
            }
          },
        ),
      ],
    );
  }
}
