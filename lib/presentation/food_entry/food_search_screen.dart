import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/l10n/app_strings.dart';
import '../../data/models/models.dart';
import '../../data/services/ai_meal_parser_service.dart';
import '../../state/food_search_provider.dart';
import '../../state/journal_provider.dart';
import 'food_detail_sheet.dart';
import 'custom_food_dialog.dart';
import 'camera_meal_scanner_dialog.dart';
import 'barcode_scanner_dialog.dart';
import 'cookmate_import_dialog.dart';
import 'quick_add_dialog.dart';

class FoodSearchScreen extends StatefulWidget {
  final MealType targetMealType;

  const FoodSearchScreen({super.key, this.targetMealType = MealType.breakfast});

  @override
  State<FoodSearchScreen> createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends State<FoodSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _aiPromptController = TextEditingController();
  int _selectedQuickAction = 0; // 0: Suche, 1: Kamera, 2: Barcode, 3: Sprache/Text
  String _selectedCategory = AppStrings.foodCategory; // 'Lebensmittel'
  String _selectedFilter = AppStrings.frequent; // 'Häufig'
  int _addedCount = 0;
  bool _showAiInputBox = false;

  @override
  void dispose() {
    _searchController.dispose();
    _aiPromptController.dispose();
    super.dispose();
  }

  void _openDetail(FoodItem item) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FoodDetailSheet(
        foodItem: item,
        initialMealType: widget.targetMealType,
      ),
    );

    if (result == true && mounted) {
      setState(() {
        _addedCount++;
      });
    }
  }

  void _quickAddFood(FoodItem item, {double? customAmount}) {
    final journal = context.read<JournalProvider>();
    final amountToAdd = customAmount ?? item.servingSize;

    journal.addFoodEntry(
      mealType: widget.targetMealType,
      foodItem: item,
      amount: amountToAdd,
    );

    setState(() {
      _addedCount++;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.name} (${amountToAdd.toInt()} ${item.servingUnit}) zu ${widget.targetMealType.label} hinzugefügt'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _addAllAiResults(List<AiParsedFoodResult> results) {
    final journal = context.read<JournalProvider>();
    for (final res in results) {
      journal.addFoodEntry(
        mealType: widget.targetMealType,
        foodItem: res.foodItem,
        amount: res.amount,
      );
    }

    setState(() {
      _addedCount += results.length;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${results.length} Zutaten zu ${widget.targetMealType.label} hinzugefügt!'),
        duration: const Duration(milliseconds: 2500),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openBarcodeScanner() async {
    final added = await showDialog<bool>(
      context: context,
      builder: (_) => BarcodeScannerDialog(targetMealType: widget.targetMealType),
    );
    if (added == true && mounted) {
      setState(() {
        _addedCount++;
      });
    }
  }

  void _showCategoryPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final categories = ['Lebensmittel', 'Rezepte', 'Mahlzeiten', 'Eigene'];
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: categories.map((cat) {
              return ListTile(
                title: Text(
                  cat,
                  style: TextStyle(
                    fontWeight: _selectedCategory == cat ? FontWeight.bold : FontWeight.normal,
                    color: _selectedCategory == cat ? AppColors.primary : AppColors.textPrimary,
                  ),
                ),
                trailing: _selectedCategory == cat ? const Icon(Icons.check, color: AppColors.primary) : null,
                onTap: () {
                  setState(() {
                    _selectedCategory = cat;
                  });
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void _showFilterPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final filters = ['Häufig', 'Zuletzt', 'Favoriten'];
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: filters.map((f) {
              return ListTile(
                title: Text(
                  f,
                  style: TextStyle(
                    fontWeight: _selectedFilter == f ? FontWeight.bold : FontWeight.normal,
                    color: _selectedFilter == f ? AppColors.primary : AppColors.textPrimary,
                  ),
                ),
                trailing: _selectedFilter == f ? const Icon(Icons.check, color: AppColors.primary) : null,
                onTap: () {
                  setState(() {
                    _selectedFilter = f;
                  });
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final searchProvider = context.watch<FoodSearchProvider>();

    // Filter results based on category / tab state
    List<FoodItem> displayedItems = searchProvider.searchResults;
    if (_selectedFilter == 'Favoriten') {
      displayedItems = searchProvider.favoriteFoods;
    } else if (_selectedCategory == 'Eigene') {
      displayedItems = searchProvider.searchResults.where((f) => f.isCustom).toList();
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Row
                Padding(
                  padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 12.0, bottom: 8.0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 22),
                        onPressed: () => Navigator.of(context).pop(),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.targetMealType.label,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      // Top Right Header Actions
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: _showAiInputBox ? const Color(0xFFF3E5F5) : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              icon: const Icon(Icons.auto_awesome, color: Color(0xFF7E57C2), size: 22),
                              tooltip: 'KI-Menü-Erkennung',
                              onPressed: () {
                                setState(() {
                                  _showAiInputBox = !_showAiInputBox;
                                  if (_showAiInputBox) {
                                    _selectedQuickAction = 3;
                                  }
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 2),
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                            icon: const Text('👨‍🍳', style: TextStyle(fontSize: 20)),
                            tooltip: 'Cookmate Rezept-Import',
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (_) => CookmateImportDialog(targetMealType: widget.targetMealType),
                              );
                            },
                          ),
                          const SizedBox(width: 2),
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                            icon: const Icon(Icons.bolt_rounded, color: AppColors.warning, size: 24),
                            tooltip: 'Quick-Add (Kalorien schnell buchen)',
                            onPressed: () async {
                              final added = await showDialog<bool>(
                                context: context,
                                builder: (_) => QuickAddDialog(targetMealType: widget.targetMealType),
                              );
                              if (added == true && mounted) {
                                setState(() {
                                  _addedCount++;
                                });
                              }
                            },
                          ),
                          const SizedBox(width: 2),
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                            icon: const Icon(Icons.add_rounded, color: AppColors.primary, size: 26),
                            tooltip: 'Eigenes Lebensmittel',
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (_) => CustomFoodDialog(targetMealType: widget.targetMealType),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Top KI Multiline Input Field Container (Header Right / Top Area)
                if (_showAiInputBox || _selectedQuickAction == 3)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: _buildAiMultilineInputBox(searchProvider),
                  ),

                const SizedBox(height: 8),

                // Top Quick Action Cards Row (Suche, Kamera, Barcode, Sprache/Text)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildQuickActionCard(
                        index: 0,
                        title: AppStrings.searchAction, // Suche
                        iconWidget: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.search_rounded, color: Color(0xFF7E57C2), size: 24),
                        ),
                        onTap: () {
                          setState(() {
                            _selectedQuickAction = 0;
                            _showAiInputBox = false;
                          });
                        },
                      ),
                      _buildQuickActionCard(
                        index: 1,
                        title: AppStrings.cameraAction, // Kamera
                        iconWidget: const Icon(Icons.photo_camera_rounded, color: Color(0xFFEC407A), size: 28),
                        onTap: () async {
                          setState(() {
                            _selectedQuickAction = 1;
                            _showAiInputBox = false;
                          });
                          final added = await showDialog<bool>(
                            context: context,
                            builder: (_) => CameraMealScannerDialog(targetMealType: widget.targetMealType),
                          );
                          if (added == true && mounted) {
                            setState(() {
                              _addedCount++;
                            });
                          }
                        },
                      ),
                      _buildQuickActionCard(
                        index: 2,
                        title: AppStrings.barcodeAction, // Barcode
                        iconWidget: const Icon(Icons.document_scanner_outlined, color: Color(0xFFEF5350), size: 28),
                        onTap: () {
                          setState(() {
                            _selectedQuickAction = 2;
                            _showAiInputBox = false;
                          });
                          _openBarcodeScanner();
                        },
                      ),
                      _buildQuickActionCard(
                        index: 3,
                        title: AppStrings.speechTextAction, // Sprache/Text (KI)
                        badgeText: AppStrings.newBadge, // Neu
                        iconWidget: const Icon(Icons.forum_outlined, color: Color(0xFF7E57C2), size: 26),
                        onTap: () {
                          setState(() {
                            _selectedQuickAction = 3;
                            _showAiInputBox = true;
                          });
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Search Input Field
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.primary, width: 2.0),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(fontSize: 16, color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Was hattest du zum ${widget.targetMealType.label}?',
                        hintStyle: TextStyle(fontSize: 15, color: Colors.grey.shade600),
                        prefixIcon: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12.0),
                          child: Icon(Icons.search_rounded, color: AppColors.textPrimary, size: 24),
                        ),
                        prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, color: AppColors.textSecondary),
                                onPressed: () {
                                  _searchController.clear();
                                  searchProvider.search('');
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onChanged: (val) => searchProvider.search(val),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // Filter / Dropdown Pills Row (Lebensmittel ▾ | Häufig ▾)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      _buildDropdownPill(
                        label: _selectedCategory,
                        onTap: _showCategoryPicker,
                      ),
                      const SizedBox(width: 10),
                      _buildDropdownPill(
                        label: _selectedFilter,
                        onTap: _showFilterPicker,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Food Items List or AI Results List
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 4.0, bottom: 90.0),
                    children: [
                      // AI Results Section if populated
                      if (searchProvider.aiParsedResults.isNotEmpty)
                        _buildAiResultsSection(searchProvider),

                      if (displayedItems.isEmpty && searchProvider.aiParsedResults.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(top: 40.0),
                          child: Center(
                            child: Text(
                              'Keine Lebensmittel gefunden.',
                              style: TextStyle(color: AppColors.textMuted, fontSize: 16),
                            ),
                          ),
                        )
                      else
                        ...displayedItems.map((item) => Column(
                              children: [
                                _buildFoodListItem(item),
                                const Divider(height: 1, color: Color(0xFFF1F5F9), indent: 4, endIndent: 4),
                              ],
                            )),
                    ],
                  ),
                ),
              ],
            ),

            // Bottom Floating Bar (Counter Circle + "Fertig" Button)
            Positioned(
              left: 16,
              right: 16,
              bottom: 20,
              child: Row(
                children: [
                  // Green circle item counter button
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary, width: 2.0),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x14000000),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        '$_addedCount',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Dark "Fertig" Button
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.darkButton,
                          foregroundColor: Colors.white,
                          elevation: 4,
                          shadowColor: const Color(0x26000000),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text(
                          AppStrings.done, // Fertig
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Header Multiline AI Prompt Box Widget
  Widget _buildAiMultilineInputBox(FoodSearchProvider searchProvider) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F5FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD1C4E9), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: Color(0xFF7E57C2), size: 20),
              const SizedBox(width: 8),
              const Text(
                'KI-Menü-Erkennung',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF512DA8),
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 20, color: Color(0xFF7E57C2)),
                onPressed: () {
                  setState(() {
                    _showAiInputBox = false;
                  });
                },
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Multiline Text Field for Natural Language Description
          TextField(
            controller: _aiPromptController,
            minLines: 2,
            maxLines: 4,
            style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: AppStrings.aiInputHint,
              hintStyle: TextStyle(fontSize: 13.5, color: Colors.grey.shade600),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFD1C4E9)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFD1C4E9)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF7E57C2), width: 1.8),
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),

          const SizedBox(height: 12),

          // Action Row with "KI Analysieren" button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () {
                  _aiPromptController.clear();
                  searchProvider.clearAiResults();
                },
                child: const Text(
                  'Zurücksetzen',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
              ),

              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7E57C2),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: searchProvider.isAiParsing
                    ? null
                    : () async {
                        if (_aiPromptController.text.trim().isEmpty) return;
                        final results = await searchProvider.parseAiMeal(_aiPromptController.text);
                        if (results.isEmpty && mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Keine Zutaten erkannt. Versuche es mit Beispielen wie "2 Eier und 1 Apfel".')),
                          );
                        }
                      },
                icon: searchProvider.isAiParsing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.auto_awesome, size: 18),
                label: Text(
                  searchProvider.isAiParsing ? 'Analysiert...' : AppStrings.aiAnalyzeButton,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // AI Parsed Results Section Builder
  Widget _buildAiResultsSection(FoodSearchProvider searchProvider) {
    final results = searchProvider.aiParsedResults;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E5F5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBA68C8), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${AppStrings.aiResultsTitle} (${results.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4A148C),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF4A148C)),
                onPressed: () => searchProvider.clearAiResults(),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Individual Extracted Item Cards
          ...results.map((res) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE1BEE7)),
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
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Portion: ${res.amount.toInt()} ${res.unit} · ${res.calculatedCalories.round()} kcal',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle, color: Color(0xFF7E57C2), size: 28),
                      onPressed: () => _quickAddFood(res.foodItem, customAmount: res.amount),
                    ),
                  ],
                ),
              )),

          const SizedBox(height: 6),

          // Add All Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7E57C2),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => _addAllAiResults(results),
              icon: const Icon(Icons.playlist_add_check_rounded, size: 20),
              label: Text(
                AppStrings.addAllToJournal, // Alle zum Tagebuch hinzufügen
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Quick Action Top Card Builder (Suche, Kamera, Barcode, Sprache/Text)
  Widget _buildQuickActionCard({
    required int index,
    required String title,
    required Widget iconWidget,
    String? badgeText,
    VoidCallback? onTap,
  }) {
    final isSelected = _selectedQuickAction == index;

    return InkWell(
      onTap: onTap ??
          () {
            setState(() {
              _selectedQuickAction = index;
            });
          },
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 76,
                height: 70,
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFE8F5E9) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : const Color(0xFFE2E8F0),
                    width: isSelected ? 2.0 : 1.2,
                  ),
                  boxShadow: [
                    if (!isSelected)
                      const BoxShadow(
                        color: Color(0x08000000),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                  ],
                ),
                child: Center(child: iconWidget),
              ),

              // "Neu" badge if present
              if (badgeText != null)
                Positioned(
                  top: -6,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF97316), // Vivid Orange
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      badgeText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // Filter Pill Builder (Lebensmittel ▾, Häufig ▾)
  Widget _buildDropdownPill({
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_drop_down_rounded, color: AppColors.textPrimary, size: 22),
          ],
        ),
      ),
    );
  }

  // Single Food List Item Builder (Matching YAZIO row design)
  Widget _buildFoodListItem(FoodItem item) {
    return InkWell(
      onTap: () => _openDetail(item),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 4.0),
        child: Row(
          children: [
            // Title & Serving description
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '1 ${item.servingUnit}, mittelgroß (${item.servingSize.toInt()} ${item.servingUnit == "Stück" || item.servingUnit == "Ei" || item.servingUnit == "Frucht" || item.servingUnit == "Aufstrich" || item.servingUnit == "Portion" || item.servingUnit == "Tasse" || item.servingUnit == "Glas" ? "g" : item.servingUnit})',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 12),

            // Calories amount
            Text(
              '${item.calories.round()} kcal',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(width: 10),

            // Plus Button Icon (Green circle with plus)
            IconButton(
              icon: const Icon(
                Icons.add_circle_outline_rounded,
                color: AppColors.primary,
                size: 30,
              ),
              onPressed: () => _quickAddFood(item),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }
}
