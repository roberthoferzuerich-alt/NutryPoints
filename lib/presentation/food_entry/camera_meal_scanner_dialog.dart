import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/models.dart';
import '../../data/services/ai_meal_parser_service.dart';
import '../../state/journal_provider.dart';

class CameraMealScannerDialog extends StatefulWidget {
  final MealType targetMealType;

  const CameraMealScannerDialog({super.key, required this.targetMealType});

  @override
  State<CameraMealScannerDialog> createState() => _CameraMealScannerDialogState();
}

class _CameraMealScannerDialogState extends State<CameraMealScannerDialog> {
  final AiMealParserService _aiParser = AiMealParserService();
  String _selectedPreset = 'breakfast';
  bool _isScanning = false;
  List<AiParsedFoodResult>? _scannedResults;

  void _scanPhoto() async {
    setState(() {
      _isScanning = true;
      _scannedResults = null;
    });

    final results = await _aiParser.analyzeMealImage(_selectedPreset);

    if (mounted) {
      setState(() {
        _isScanning = false;
        _scannedResults = results;
      });
    }
  }

  void _addAllToJournal() {
    if (_scannedResults == null) return;
    final journal = context.read<JournalProvider>();

    for (final res in _scannedResults!) {
      journal.addFoodEntry(
        mealType: widget.targetMealType,
        foodItem: res.foodItem,
        amount: res.amount,
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${_scannedResults!.length} Zutaten zu ${widget.targetMealType.label} hinzugefügt!'),
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.of(context).pop(true);
  }

  void _addSingleItem(AiParsedFoodResult res) {
    final journal = context.read<JournalProvider>();
    journal.addFoodEntry(
      mealType: widget.targetMealType,
      foodItem: res.foodItem,
      amount: res.amount,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${res.foodItem.name} zu ${widget.targetMealType.label} hinzugefügt'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: Colors.white,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCE4EC),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.photo_camera_rounded, color: Color(0xFFEC407A), size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'KI Kamera-Scanner',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Mahlzeit fotografieren & KI-Erkennung',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Camera Viewfinder Simulation Card
              Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E232A),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x22000000),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Corner Viewfinder Markers
                    Positioned(
                      top: 16,
                      left: 16,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          border: Border(
                            top: BorderSide(color: Color(0xFFEC407A), width: 3),
                            left: BorderSide(color: Color(0xFFEC407A), width: 3),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 16,
                      right: 16,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          border: Border(
                            top: BorderSide(color: Color(0xFFEC407A), width: 3),
                            right: BorderSide(color: Color(0xFFEC407A), width: 3),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 16,
                      left: 16,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Color(0xFFEC407A), width: 3),
                            left: BorderSide(color: Color(0xFFEC407A), width: 3),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 16,
                      right: 16,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Color(0xFFEC407A), width: 3),
                            right: BorderSide(color: Color(0xFFEC407A), width: 3),
                          ),
                        ),
                      ),
                    ),

                    // Content View
                    if (_isScanning)
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          CircularProgressIndicator(color: Color(0xFFEC407A), strokeWidth: 3),
                          SizedBox(height: 12),
                          Text(
                            '✨ KI Vision analysiert Teller & Zutaten...',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ],
                      )
                    else if (_scannedResults != null)
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle_rounded, color: Color(0xFF4CAF50), size: 44),
                          const SizedBox(height: 6),
                          Text(
                            '${_scannedResults!.length} Zutaten erkannt!',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ],
                      )
                    else
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.camera_alt_outlined, color: Colors.white70, size: 44),
                          SizedBox(height: 8),
                          Text(
                            'Richte die Kamera auf deine Mahlzeit',
                            style: TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                        ],
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Meal Photo Selector Pills
              const Text(
                'Foto-Vorlage wählen:',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildPresetPill('breakfast', '🍳 Frühstücks-Teller'),
                    const SizedBox(width: 8),
                    _buildPresetPill('lunch', '🥗 Hähnchen & Reis Bowl'),
                    const SizedBox(width: 8),
                    _buildPresetPill('dinner', '🌭 Rostbratwurst & Joghurt'),
                    const SizedBox(width: 8),
                    _buildPresetPill('snack', '🍏 Joghurt & Mandeln'),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Action Shutter Button
              if (_scannedResults == null && !_isScanning)
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEC407A),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _scanPhoto,
                    icon: const Icon(Icons.camera_rounded, size: 22),
                    label: const Text(
                      'Foto aufnehmen & KI scannen',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

              // Display AI Recognized Results
              if (_scannedResults != null) ...[
                const Divider(height: 24, color: AppColors.cardBorder),
                Text(
                  '✨ KI-Erkannte Zutaten aus Foto (${_scannedResults!.length}):',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),

                ..._scannedResults!.map((res) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCE4EC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFF8BBD0)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  res.foodItem.name,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  '${res.amount.round()} ${res.unit} · ${res.calculatedCalories.round()} kcal',
                                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle, color: Color(0xFFEC407A), size: 26),
                            onPressed: () => _addSingleItem(res),
                          ),
                        ],
                      ),
                    )),

                const SizedBox(height: 12),

                // Button to Add All
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEC407A),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _addAllToJournal,
                    icon: const Icon(Icons.playlist_add_check_rounded, size: 20),
                    label: const Text(
                      'Alle zum Tagebuch hinzufügen',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPresetPill(String key, String label) {
    final isSelected = _selectedPreset == key;

    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : AppColors.textPrimary,
          fontSize: 12.5,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      selectedColor: const Color(0xFFEC407A),
      backgroundColor: const Color(0xFFF1F5F9),
      onSelected: (val) {
        if (val) {
          setState(() {
            _selectedPreset = key;
            _scannedResults = null;
          });
        }
      },
    );
  }
}
