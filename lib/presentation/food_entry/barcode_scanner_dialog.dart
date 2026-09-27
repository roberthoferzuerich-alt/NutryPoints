import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/models.dart';
import '../../state/food_search_provider.dart';
import '../../state/journal_provider.dart';
import 'custom_food_dialog.dart';
import 'food_detail_sheet.dart';

class BarcodeScannerDialog extends StatefulWidget {
  final MealType targetMealType;

  const BarcodeScannerDialog({super.key, required this.targetMealType});

  @override
  State<BarcodeScannerDialog> createState() => _BarcodeScannerDialogState();
}

class _BarcodeScannerDialogState extends State<BarcodeScannerDialog>
    with SingleTickerProviderStateMixin {
  final MobileScannerController _scannerController = MobileScannerController();
  late AnimationController _animController;
  late Animation<double> _scanAnimation;

  final TextEditingController _manualCodeController = TextEditingController();
  bool _isEvaluating = false;
  FoodItem? _scannedFoodItem;
  String? _scannedCode;
  String? _errorMessage;
  bool _isTorchOn = false;
  bool _showManualInput = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _scanAnimation = Tween<double>(begin: 0.1, end: 0.9).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    _scannerController.dispose();
    _manualCodeController.dispose();
    super.dispose();
  }

  Future<void> _evaluateBarcode(String rawCode) async {
    final code = rawCode.trim();
    if (code.isEmpty || _isEvaluating) return;

    setState(() {
      _isEvaluating = true;
      _scannedCode = code;
      _errorMessage = null;
      _scannedFoodItem = null;
    });

    try {
      final provider = context.read<FoodSearchProvider>();
      final item = await provider.scanBarcode(code);

      if (item != null && mounted) {
        final existingItem = await provider.checkLocalFoodExists(
          barcode: item.barcode,
          name: item.name,
        );

        if (existingItem != null && mounted) {
          setState(() {
            _isEvaluating = false;
          });

          final confirmImport = await _showDuplicateNoticeDialog(existingItem);
          if (confirmImport == true && mounted) {
            final importedFood = await provider.importFoodToDatabase(item);
            final journal = context.read<JournalProvider>();
            journal.addFoodEntry(
              mealType: widget.targetMealType,
              foodItem: importedFood,
              amount: importedFood.servingSize,
            );
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '${item.name} zu ${widget.targetMealType.label} hinzugefügt & importiert!',
                ),
                behavior: SnackBarBehavior.floating,
                duration: const Duration(seconds: 2),
              ),
            );
            Navigator.of(context).pop(true);
          } else {
            if (mounted) {
              setState(() {
                _scannedCode = null;
                _scannedFoodItem = null;
              });
            }
          }
          return;
        }
      }

      if (mounted) {
        setState(() {
          _isEvaluating = false;
          if (item != null) {
            _scannedFoodItem = item;
          } else {
            _errorMessage = 'Kein Lebensmittel für Barcode "$code" gefunden.';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isEvaluating = false;
          _errorMessage = 'Fehler beim Abrufen des Barcodes.';
        });
      }
    }
  }

  Future<void> _addScannedItemToMeal() async {
    if (_scannedFoodItem == null) return;
    final searchProvider = context.read<FoodSearchProvider>();

    if (!mounted) return;

    // Perform import into database and add entry to journal
    final importedFood = await searchProvider.importFoodToDatabase(
      _scannedFoodItem!,
    );

    final journal = context.read<JournalProvider>();
    journal.addFoodEntry(
      mealType: widget.targetMealType,
      foodItem: importedFood,
      amount: importedFood.servingSize,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${_scannedFoodItem!.name} zu ${widget.targetMealType.label} hinzugefügt & importiert!',
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );

    Navigator.of(context).pop(true);
  }

  Future<bool?> _showDuplicateNoticeDialog(FoodItem existingItem) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFF57C00),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'In Datenbank vorhanden',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dieses Lebensmittel wurde in deiner lokalen Datenbank gefunden:',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFFE082)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    existingItem.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (existingItem.brand != null &&
                      existingItem.brand!.isNotEmpty)
                    Text(
                      existingItem.brand!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (existingItem.barcode != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFFFD54F)),
                          ),
                          child: Text(
                            'Barcode: ${existingItem.barcode}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      const Spacer(),
                      Text(
                        '${existingItem.calories.round()} kcal',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Möchtest du die gescannten Daten trotzdem importieren und ins Tagebuch eintragen?',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
        actions: [
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              side: const BorderSide(color: AppColors.cardBorder),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Abbrechen'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            icon: const Icon(Icons.download_done_rounded, size: 18),
            label: const Text(
              'Importieren',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _openDetailSheet() async {
    if (_scannedFoodItem == null) return;
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FoodDetailSheet(
        foodItem: _scannedFoodItem!,
        initialMealType: widget.targetMealType,
      ),
    );

    if (result == true && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  void _openCustomFoodDialog() {
    Navigator.of(context).pop();
    showDialog(
      context: context,
      builder: (_) => CustomFoodDialog(targetMealType: widget.targetMealType),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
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
                      color: const Color(0xFFFFEBEE),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.qr_code_scanner_rounded,
                      color: Color(0xFFEF5350),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Barcode Scannen',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Kamera auf Produkt-Barcode richten',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Camera Viewfinder Box with MobileScanner & Laser animation
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  height: 220,
                  width: double.infinity,
                  color: Colors.black,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Camera Stream View
                      MobileScanner(
                        controller: _scannerController,
                        onDetect: (capture) {
                          final barcodes = capture.barcodes;
                          for (final barcode in barcodes) {
                            final val =
                                barcode.rawValue ?? barcode.displayValue;
                            if (val != null &&
                                val.isNotEmpty &&
                                val != _scannedCode) {
                              _evaluateBarcode(val);
                              break;
                            }
                          }
                        },
                        errorBuilder: (context, error) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(
                                    Icons.videocam_off_outlined,
                                    color: Colors.white54,
                                    size: 40,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Kamera nicht verfügbar oder Simulation aktiv',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      // Dark overlay mask with cutout aesthetic
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white12, width: 1),
                        ),
                      ),

                      // Viewfinder Frame Corners
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.all(28.0),
                          child: Stack(
                            children: [
                              Positioned(
                                top: 0,
                                left: 0,
                                child: _buildCornerMark(top: true, left: true),
                              ),
                              Positioned(
                                top: 0,
                                right: 0,
                                child: _buildCornerMark(top: true, left: false),
                              ),
                              Positioned(
                                bottom: 0,
                                left: 0,
                                child: _buildCornerMark(top: false, left: true),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: _buildCornerMark(
                                  top: false,
                                  left: false,
                                ),
                              ),

                              // Scanning Laser Line Animation
                              if (_scannedFoodItem == null && !_isEvaluating)
                                AnimatedBuilder(
                                  animation: _scanAnimation,
                                  builder: (context, child) {
                                    return Align(
                                      alignment: Alignment(
                                        0,
                                        _scanAnimation.value * 2 - 1,
                                      ),
                                      child: Container(
                                        height: 3,
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEF5350),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(
                                                0xFFEF5350,
                                              ).withValues(alpha: 0.8),
                                              blurRadius: 10,
                                              spreadRadius: 2,
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),

                      // Camera Action Overlay Bar (Torch, Switch Camera)
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: Colors.black54,
                              child: IconButton(
                                iconSize: 18,
                                icon: Icon(
                                  _isTorchOn
                                      ? Icons.flash_on_rounded
                                      : Icons.flash_off_rounded,
                                  color: _isTorchOn
                                      ? Colors.amber
                                      : Colors.white,
                                ),
                                onPressed: () {
                                  _scannerController.toggleTorch();
                                  setState(() {
                                    _isTorchOn = !_isTorchOn;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: Colors.black54,
                              child: IconButton(
                                iconSize: 18,
                                icon: const Icon(
                                  Icons.cameraswitch_rounded,
                                  color: Colors.white,
                                ),
                                onPressed: () =>
                                    _scannerController.switchCamera(),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Evaluating indicator overlay
                      if (_isEvaluating)
                        Container(
                          color: Colors.black.withValues(alpha: 0.7),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                CircularProgressIndicator(
                                  color: Color(0xFFEF5350),
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'Barcode wird ausgewertet...',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Barcode Preset Quick Test Chips & Manual Input Toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Beispiel-Barcodes:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _showManualInput = !_showManualInput;
                      });
                    },
                    child: Text(
                      _showManualInput
                          ? 'Eingabe ausblenden'
                          : 'Manuell eingeben',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildPresetChip('4000540001002', 'Nutella'),
                    const SizedBox(width: 6),
                    _buildPresetChip('4337256123456', 'Haferflocken'),
                    const SizedBox(width: 6),
                    _buildPresetChip('5449000000996', 'Coca-Cola (OFF)'),
                    const SizedBox(width: 6),
                    _buildPresetChip('3017620422003', 'Nutella OFF'),
                  ],
                ),
              ),

              // Manual Barcode Input TextField
              if (_showManualInput) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _manualCodeController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: 'Barcode z.B. 4000540001002',
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        if (_manualCodeController.text.isNotEmpty) {
                          _evaluateBarcode(_manualCodeController.text);
                        }
                      },
                      child: const Text('Prüfen'),
                    ),
                  ],
                ),
              ],

              // Scanned Barcode Evaluation Card Result
              if (_scannedFoodItem != null) ...[
                const Divider(height: 24, color: AppColors.cardBorder),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F8E9),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFC8E6C9)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF4CAF50),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _scannedFoodItem!.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                if (_scannedFoodItem!.brand != null)
                                  Text(
                                    _scannedFoodItem!.brand!,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Text(
                            '${_scannedFoodItem!.calories.round()} kcal',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Nutrient Pills Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildNutrientBadge(
                            'EW',
                            '${_scannedFoodItem!.protein.toStringAsFixed(1)}g',
                            Colors.blue,
                          ),
                          _buildNutrientBadge(
                            'KH',
                            '${_scannedFoodItem!.carbs.toStringAsFixed(1)}g',
                            Colors.amber.shade800,
                          ),
                          _buildNutrientBadge(
                            'Fett',
                            '${_scannedFoodItem!.fat.toStringAsFixed(1)}g',
                            Colors.red.shade400,
                          ),
                          _buildNutrientBadge(
                            'Menge',
                            '${_scannedFoodItem!.servingSize.toInt()}${_scannedFoodItem!.servingUnit}',
                            Colors.grey.shade700,
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // Actions Buttons Row
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.textPrimary,
                                side: const BorderSide(
                                  color: AppColors.cardBorder,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: _openDetailSheet,
                              child: const Text('Details'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF4CAF50),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: _addScannedItemToMeal,
                              icon: const Icon(Icons.add_rounded, size: 20),
                              label: const Text(
                                'Hinzufügen',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ] else if (_errorMessage != null) ...[
                const Divider(height: 24, color: AppColors.cardBorder),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFFFCDD2)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: Color(0xFFD32F2F),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFFD32F2F),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFD32F2F),
                            side: const BorderSide(color: Color(0xFFEF5350)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _openCustomFoodDialog,
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Als eigenes Lebensmittel anlegen'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCornerMark({required bool top, required bool left}) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        border: Border(
          top: top
              ? const BorderSide(color: Color(0xFFEF5350), width: 3.5)
              : BorderSide.none,
          bottom: !top
              ? const BorderSide(color: Color(0xFFEF5350), width: 3.5)
              : BorderSide.none,
          left: left
              ? const BorderSide(color: Color(0xFFEF5350), width: 3.5)
              : BorderSide.none,
          right: !left
              ? const BorderSide(color: Color(0xFFEF5350), width: 3.5)
              : BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildPresetChip(String code, String label) {
    final isSelected = _scannedCode == code;
    return ActionChip(
      avatar: isSelected
          ? const Icon(Icons.check, size: 16, color: Colors.white)
          : const Icon(Icons.qr_code, size: 16),
      label: Text(label),
      backgroundColor: isSelected
          ? const Color(0xFFEF5350)
          : const Color(0xFFF1F5F9),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      onPressed: () => _evaluateBarcode(code),
    );
  }

  Widget _buildNutrientBadge(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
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
