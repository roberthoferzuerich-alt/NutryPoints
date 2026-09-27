import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/custom_button.dart';
import '../../data/models/models.dart';
import '../../data/services/cookmate_importer_service.dart';
import '../../state/journal_provider.dart';

class CookmateImportDialog extends StatefulWidget {
  final MealType targetMealType;

  const CookmateImportDialog({super.key, this.targetMealType = MealType.lunch});

  @override
  State<CookmateImportDialog> createState() => _CookmateImportDialogState();
}

class _CookmateImportDialogState extends State<CookmateImportDialog> {
  final _textController = TextEditingController();
  CookmateParsedRecipe? _parsedRecipe;
  late MealType _selectedMealType;
  int _portionsToLog = 1;

  @override
  void initState() {
    super.initState();
    _selectedMealType = widget.targetMealType;
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _importFromPdf() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result.isNotEmpty && result.first.path != null) {
        final file = File(result.first.path!);
        final bytes = await file.readAsBytes();

        final document = PdfDocument(inputBytes: bytes);
        final rawText = PdfTextExtractor(document).extractText();
        document.dispose();

        setState(() {
          _textController.text = rawText;
          _parseContent();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Fehler beim Einlesen des PDFs.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _loadSampleRecipe() {
    setState(() {
      _textController.text = CookmateImporterService.sampleCookmateJson;
      _parseContent();
    });
  }

  void _parseContent() {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      setState(() => _parsedRecipe = null);
      return;
    }

    final result = CookmateImporterService.parseCookmateExport(text);
    setState(() {
      _parsedRecipe = result;
      _portionsToLog = 1;
    });
  }

  Future<void> _logToJournal() async {
    await _saveAsCombinedCustomFood();
  }

  Future<void> _saveAsCombinedCustomFood() async {
    if (_parsedRecipe == null) return;
    final recipe = _parsedRecipe!;

    final combinedFood = FoodItem(
      id: 'cookmate_rec_${DateTime.now().millisecondsSinceEpoch}',
      name: '${recipe.title} (Cookmate Rezept)',
      brand: 'Cookmate Import',
      servingSize: 1.0,
      servingUnit: 'Portion',
      calories: recipe.caloriesPerServing,
      protein: recipe.proteinPerServing,
      carbs: recipe.carbsPerServing,
      fat: recipe.fatPerServing,
      isCustom: true,
      dataSourceNote: '👨‍🍳 Cookmate Rezept-Import (BLV Schweizer Nährwerte)',
    );

    await context.read<JournalProvider>().addFoodEntry(
      foodItem: combinedFood,
      amount: _portionsToLog.toDouble(),
      mealType: _selectedMealType,
    );

    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('👨‍🍳 ${combinedFood.name} im Tagebuch gespeichert!'),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: AppColors.surface,
      title: const Row(
        children: [
          Text('👨‍🍳 ', style: TextStyle(fontSize: 20)),
          Expanded(
            child: Text(
              'Cookmate Rezept-Import',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Füge den Cookmate-Export (JSON, XML oder Text) ein oder lade unser Schweizer Musterrezept:',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 10),

              // Sample button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _loadSampleRecipe,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Text('🇨🇭 ', style: TextStyle(fontSize: 16)),
                  label: const Text(
                    'Beispiel: Schweizer Älplermagronen laden',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // PDF Import Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _importFromPdf,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFEF5350)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    foregroundColor: const Color(0xFFEF5350),
                  ),
                  icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
                  label: const Text(
                    'Aus Cookmate PDF extrahieren',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Text input area
              TextField(
                controller: _textController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText:
                      'Cookmate Export-Code, Zutatenliste oder PDF-Text hier einfügen...',
                  hintStyle: const TextStyle(fontSize: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
                onChanged: (_) => _parseContent(),
              ),
              const SizedBox(height: 16),

              // Preview Section if parsed
              if (_parsedRecipe != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _parsedRecipe!.title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${_parsedRecipe!.servings} Portionen',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Per serving macro summary bar
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildNutrientChip(
                            'Kalorien',
                            '${_parsedRecipe!.caloriesPerServing.round()} kcal',
                            AppColors.primary,
                          ),
                          _buildNutrientChip(
                            'Eiweiß',
                            '${_parsedRecipe!.proteinPerServing.toStringAsFixed(1)}g',
                            Colors.blue,
                          ),
                          _buildNutrientChip(
                            'Kohlenh.',
                            '${_parsedRecipe!.carbsPerServing.toStringAsFixed(1)}g',
                            Colors.orange,
                          ),
                          _buildNutrientChip(
                            'Fett',
                            '${_parsedRecipe!.fatPerServing.toStringAsFixed(1)}g',
                            Colors.purple,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Meal type & servings selector for logging
                Row(
                  children: [
                    const Text(
                      'Mahlzeit:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 8),
                    DropdownButton<MealType>(
                      value: _selectedMealType,
                      isDense: true,
                      onChanged: (type) {
                        if (type != null)
                          setState(() => _selectedMealType = type);
                      },
                      items: const [
                        DropdownMenuItem(
                          value: MealType.breakfast,
                          child: Text('Frühstück'),
                        ),
                        DropdownMenuItem(
                          value: MealType.lunch,
                          child: Text('Mittagessen'),
                        ),
                        DropdownMenuItem(
                          value: MealType.dinner,
                          child: Text('Abendessen'),
                        ),
                        DropdownMenuItem(
                          value: MealType.snack,
                          child: Text('Snack'),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const Text(
                      'Portionen:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline, size: 20),
                      onPressed: () {
                        if (_portionsToLog > 1)
                          setState(() => _portionsToLog--);
                      },
                    ),
                    Text(
                      '$_portionsToLog',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline, size: 20),
                      onPressed: () => setState(() => _portionsToLog++),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Abbrechen',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        if (_parsedRecipe != null) ...[
          DarkPillButton(
            label: 'Ins Tagebuch 📖',
            height: 44,
            onPressed: _logToJournal,
          ),
        ],
      ],
    );
  }

  Widget _buildNutrientChip(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
