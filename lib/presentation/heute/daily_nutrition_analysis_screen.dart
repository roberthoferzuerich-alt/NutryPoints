import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/nutrient_status_helper.dart';
import '../../core/widgets/custom_card.dart';
import '../../data/models/models.dart';
import '../../state/journal_provider.dart';
import '../../state/profile_provider.dart';
import '../profil/nutrition_targets_screen.dart';

class DailyNutritionAnalysisScreen extends StatefulWidget {
  const DailyNutritionAnalysisScreen({super.key});

  @override
  State<DailyNutritionAnalysisScreen> createState() => _DailyNutritionAnalysisScreenState();
}

class _NutrientAnalysisDef {
  final String key;
  final String title;
  final String unit;
  final String category;
  final IconData icon;
  final double Function(JournalProvider journal) getConsumed;
  final double Function(NutritionGoals goals) getGoal;

  const _NutrientAnalysisDef({
    required this.key,
    required this.title,
    required this.unit,
    required this.category,
    required this.icon,
    required this.getConsumed,
    required this.getGoal,
  });
}

class _DailyNutritionAnalysisScreenState extends State<DailyNutritionAnalysisScreen> {
  String _selectedCategory = 'Alle';
  NutrientStatusLevel? _statusFilter; // null = Alle

  static final List<_NutrientAnalysisDef> _analysisDefs = [
    // Makros
    _NutrientAnalysisDef(
      key: 'calorieGoal',
      title: 'Kalorien',
      unit: 'kcal',
      category: 'Makronährstoffe',
      icon: Icons.local_fire_department_rounded,
      getConsumed: (j) => j.totalEatenCalories.toDouble(),
      getGoal: (g) => g.calorieGoal.toDouble(),
    ),
    _NutrientAnalysisDef(
      key: 'proteinGoal',
      title: 'Eiweiß (Protein)',
      unit: 'g',
      category: 'Makronährstoffe',
      icon: Icons.fitness_center_rounded,
      getConsumed: (j) => j.totalProtein,
      getGoal: (g) => g.proteinGoal,
    ),
    _NutrientAnalysisDef(
      key: 'carbsGoal',
      title: 'Kohlenhydrate',
      unit: 'g',
      category: 'Makronährstoffe',
      icon: Icons.grain_rounded,
      getConsumed: (j) => j.totalCarbs,
      getGoal: (g) => g.carbsGoal,
    ),
    _NutrientAnalysisDef(
      key: 'fatGoal',
      title: 'Fett (Gesamt)',
      unit: 'g',
      category: 'Makronährstoffe',
      icon: Icons.water_drop_rounded,
      getConsumed: (j) => j.totalFat,
      getGoal: (g) => g.fatGoal,
    ),
    _NutrientAnalysisDef(
      key: 'fiberGoal',
      title: 'Ballaststoffe',
      unit: 'g',
      category: 'Makronährstoffe',
      icon: Icons.grass_rounded,
      getConsumed: (j) => j.totalFiber,
      getGoal: (g) => g.fiberGoal,
    ),

    // Fette & Zucker
    _NutrientAnalysisDef(
      key: 'sugarGoal',
      title: 'Gesamtzucker',
      unit: 'g',
      category: 'Fette & Zucker',
      icon: Icons.cookie_rounded,
      getConsumed: (j) => j.totalSugar,
      getGoal: (g) => g.sugarGoal,
    ),
    _NutrientAnalysisDef(
      key: 'addedSugarGoal',
      title: 'Hinzugefügter Zucker',
      unit: 'g',
      category: 'Fette & Zucker',
      icon: Icons.cake_rounded,
      getConsumed: (j) => j.totalAddedSugar,
      getGoal: (g) => g.addedSugarGoal,
    ),
    _NutrientAnalysisDef(
      key: 'saturatedFatGoal',
      title: 'Gesättigte Fettsäuren',
      unit: 'g',
      category: 'Fette & Zucker',
      icon: Icons.oil_barrel_rounded,
      getConsumed: (j) => j.totalSaturatedFat,
      getGoal: (g) => g.saturatedFatGoal,
    ),
    _NutrientAnalysisDef(
      key: 'monounsaturatedFatGoal',
      title: 'Einfach ungesättigte Fette',
      unit: 'g',
      category: 'Fette & Zucker',
      icon: Icons.eco_rounded,
      getConsumed: (j) => j.totalMonounsaturatedFat,
      getGoal: (g) => g.monounsaturatedFatGoal,
    ),
    _NutrientAnalysisDef(
      key: 'polyunsaturatedFatGoal',
      title: 'Mehrfach ungesättigte Fette',
      unit: 'g',
      category: 'Fette & Zucker',
      icon: Icons.set_meal_rounded,
      getConsumed: (j) => j.totalPolyunsaturatedFat,
      getGoal: (g) => g.polyunsaturatedFatGoal,
    ),
    _NutrientAnalysisDef(
      key: 'transFatGoal',
      title: 'Trans-Fettsäuren',
      unit: 'g',
      category: 'Fette & Zucker',
      icon: Icons.warning_amber_rounded,
      getConsumed: (j) => j.totalTransFat,
      getGoal: (g) => g.transFatGoal,
    ),
    _NutrientAnalysisDef(
      key: 'sodiumGoal',
      title: 'Natrium',
      unit: 'mg',
      category: 'Fette & Zucker',
      icon: Icons.restaurant_rounded,
      getConsumed: (j) => j.totalSodium,
      getGoal: (g) => g.sodiumGoal,
    ),
    _NutrientAnalysisDef(
      key: 'saltGoal',
      title: 'Salz',
      unit: 'g',
      category: 'Fette & Zucker',
      icon: Icons.rice_bowl_rounded,
      getConsumed: (j) => j.totalSalt,
      getGoal: (g) => g.saltGoal,
    ),
    _NutrientAnalysisDef(
      key: 'cholesterolGoal',
      title: 'Cholesterin',
      unit: 'mg',
      category: 'Fette & Zucker',
      icon: Icons.favorite_rounded,
      getConsumed: (j) => j.totalCholesterol,
      getGoal: (g) => g.cholesterolGoal,
    ),

    // Vitamine
    _NutrientAnalysisDef(
      key: 'vitaminAGoal',
      title: 'Vitamin A',
      unit: 'µg',
      category: 'Vitamine',
      icon: Icons.remove_red_eye_rounded,
      getConsumed: (j) => j.totalVitaminA,
      getGoal: (g) => g.vitaminAGoal,
    ),
    _NutrientAnalysisDef(
      key: 'vitaminB1Goal',
      title: 'Vitamin B1 (Thiamin)',
      unit: 'mg',
      category: 'Vitamine',
      icon: Icons.bolt_rounded,
      getConsumed: (j) => j.totalVitaminB1,
      getGoal: (g) => g.vitaminB1Goal,
    ),
    _NutrientAnalysisDef(
      key: 'vitaminB2Goal',
      title: 'Vitamin B2 (Riboflavin)',
      unit: 'mg',
      category: 'Vitamine',
      icon: Icons.lightbulb_rounded,
      getConsumed: (j) => j.totalVitaminB2,
      getGoal: (g) => g.vitaminB2Goal,
    ),
    _NutrientAnalysisDef(
      key: 'vitaminB3Goal',
      title: 'Vitamin B3 (Niacin)',
      unit: 'mg',
      category: 'Vitamine',
      icon: Icons.electric_bolt_rounded,
      getConsumed: (j) => j.totalVitaminB3,
      getGoal: (g) => g.vitaminB3Goal,
    ),
    _NutrientAnalysisDef(
      key: 'vitaminB5Goal',
      title: 'Vitamin B5 (Pantothensäure)',
      unit: 'mg',
      category: 'Vitamine',
      icon: Icons.shield_rounded,
      getConsumed: (j) => j.totalVitaminB5,
      getGoal: (g) => g.vitaminB5Goal,
    ),
    _NutrientAnalysisDef(
      key: 'vitaminB6Goal',
      title: 'Vitamin B6',
      unit: 'mg',
      category: 'Vitamine',
      icon: Icons.psychology_rounded,
      getConsumed: (j) => j.totalVitaminB6,
      getGoal: (g) => g.vitaminB6Goal,
    ),
    _NutrientAnalysisDef(
      key: 'vitaminB7Goal',
      title: 'Vitamin B7 (Biotin)',
      unit: 'µg',
      category: 'Vitamine',
      icon: Icons.face_rounded,
      getConsumed: (j) => j.totalVitaminB7,
      getGoal: (g) => g.vitaminB7Goal,
    ),
    _NutrientAnalysisDef(
      key: 'vitaminB9Goal',
      title: 'Vitamin B9 (Folsäure)',
      unit: 'µg',
      category: 'Vitamine',
      icon: Icons.child_care_rounded,
      getConsumed: (j) => j.totalVitaminB9,
      getGoal: (g) => g.vitaminB9Goal,
    ),
    _NutrientAnalysisDef(
      key: 'vitaminB12Goal',
      title: 'Vitamin B12',
      unit: 'µg',
      category: 'Vitamine',
      icon: Icons.bloodtype_rounded,
      getConsumed: (j) => j.totalVitaminB12,
      getGoal: (g) => g.vitaminB12Goal,
    ),
    _NutrientAnalysisDef(
      key: 'vitaminCGoal',
      title: 'Vitamin C',
      unit: 'mg',
      category: 'Vitamine',
      icon: Icons.health_and_safety_rounded,
      getConsumed: (j) => j.totalVitaminC,
      getGoal: (g) => g.vitaminCGoal,
    ),
    _NutrientAnalysisDef(
      key: 'vitaminDGoal',
      title: 'Vitamin D',
      unit: 'µg',
      category: 'Vitamine',
      icon: Icons.wb_sunny_rounded,
      getConsumed: (j) => j.totalVitaminD,
      getGoal: (g) => g.vitaminDGoal,
    ),
    _NutrientAnalysisDef(
      key: 'vitaminEGoal',
      title: 'Vitamin E',
      unit: 'mg',
      category: 'Vitamine',
      icon: Icons.verified_user_rounded,
      getConsumed: (j) => j.totalVitaminE,
      getGoal: (g) => g.vitaminEGoal,
    ),
    _NutrientAnalysisDef(
      key: 'vitaminKGoal',
      title: 'Vitamin K',
      unit: 'µg',
      category: 'Vitamine',
      icon: Icons.healing_rounded,
      getConsumed: (j) => j.totalVitaminK,
      getGoal: (g) => g.vitaminKGoal,
    ),

    // Mineralstoffe
    _NutrientAnalysisDef(
      key: 'potassiumGoal',
      title: 'Kalium',
      unit: 'mg',
      category: 'Mineralstoffe',
      icon: Icons.monitor_heart_rounded,
      getConsumed: (j) => j.totalPotassium,
      getGoal: (g) => g.potassiumGoal,
    ),
    _NutrientAnalysisDef(
      key: 'calciumGoal',
      title: 'Calcium',
      unit: 'mg',
      category: 'Mineralstoffe',
      icon: Icons.sports_gymnastics_rounded,
      getConsumed: (j) => j.totalCalcium,
      getGoal: (g) => g.calciumGoal,
    ),
    _NutrientAnalysisDef(
      key: 'ironGoal',
      title: 'Eisen',
      unit: 'mg',
      category: 'Mineralstoffe',
      icon: Icons.invert_colors_rounded,
      getConsumed: (j) => j.totalIron,
      getGoal: (g) => g.ironGoal,
    ),
    _NutrientAnalysisDef(
      key: 'magnesiumGoal',
      title: 'Magnesium',
      unit: 'mg',
      category: 'Mineralstoffe',
      icon: Icons.directions_run_rounded,
      getConsumed: (j) => j.totalMagnesium,
      getGoal: (g) => g.magnesiumGoal,
    ),
    _NutrientAnalysisDef(
      key: 'zincGoal',
      title: 'Zink',
      unit: 'mg',
      category: 'Mineralstoffe',
      icon: Icons.biotech_rounded,
      getConsumed: (j) => j.totalZinc,
      getGoal: (g) => g.zincGoal,
    ),
    _NutrientAnalysisDef(
      key: 'copperGoal',
      title: 'Kupfer',
      unit: 'mg',
      category: 'Mineralstoffe',
      icon: Icons.blur_on_rounded,
      getConsumed: (j) => j.totalCopper,
      getGoal: (g) => g.copperGoal,
    ),
    _NutrientAnalysisDef(
      key: 'manganeseGoal',
      title: 'Mangan',
      unit: 'mg',
      category: 'Mineralstoffe',
      icon: Icons.auto_awesome_rounded,
      getConsumed: (j) => j.totalManganese,
      getGoal: (g) => g.manganeseGoal,
    ),
    _NutrientAnalysisDef(
      key: 'iodineGoal',
      title: 'Jod',
      unit: 'µg',
      category: 'Mineralstoffe',
      icon: Icons.medical_services_rounded,
      getConsumed: (j) => j.totalIodine,
      getGoal: (g) => g.iodineGoal,
    ),
    _NutrientAnalysisDef(
      key: 'seleniumGoal',
      title: 'Selen',
      unit: 'µg',
      category: 'Mineralstoffe',
      icon: Icons.shield_moon_rounded,
      getConsumed: (j) => j.totalSelenium,
      getGoal: (g) => g.seleniumGoal,
    ),
    _NutrientAnalysisDef(
      key: 'phosphorusGoal',
      title: 'Phosphor',
      unit: 'mg',
      category: 'Mineralstoffe',
      icon: Icons.bubble_chart_rounded,
      getConsumed: (j) => j.totalPhosphorus,
      getGoal: (g) => g.phosphorusGoal,
    ),
    _NutrientAnalysisDef(
      key: 'chlorideGoal',
      title: 'Chlorid',
      unit: 'mg',
      category: 'Mineralstoffe',
      icon: Icons.opacity_rounded,
      getConsumed: (j) => j.totalChloride,
      getGoal: (g) => g.chlorideGoal,
    ),

    // Sonstiges
    _NutrientAnalysisDef(
      key: 'waterGoalLiters',
      title: 'Wassergehalt aus Nahrung',
      unit: 'L',
      category: 'Sonstiges',
      icon: Icons.water_drop_outlined,
      getConsumed: (j) => j.totalWaterContent / 1000.0, // convert ml to Liters
      getGoal: (g) => g.waterGoalLiters,
    ),
    _NutrientAnalysisDef(
      key: 'alcoholGoal',
      title: 'Alkohol',
      unit: 'g',
      category: 'Sonstiges',
      icon: Icons.local_bar_rounded,
      getConsumed: (j) => j.totalAlcohol,
      getGoal: (g) => g.alcoholGoal,
    ),
  ];

  static const List<String> _categories = [
    'Alle',
    'Makronährstoffe',
    'Fette & Zucker',
    'Vitamine',
    'Mineralstoffe',
    'Sonstiges',
  ];

  String _formatVal(double val) {
    return val == val.roundToDouble() ? val.toInt().toString() : val.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final journal = context.watch<JournalProvider>();
    final goals = context.watch<ProfileProvider>().goals;

    // Evaluate all items
    final List<Map<String, dynamic>> evaluatedList = _analysisDefs.map((def) {
      final consumed = def.getConsumed(journal);
      final goal = def.getGoal(goals);
      final eval = NutrientStatusHelper.evaluate(
        nutrientKey: def.key,
        consumed: consumed,
        goal: goal,
        unit: def.unit,
      );
      return {
        'def': def,
        'consumed': consumed,
        'goal': goal,
        'eval': eval,
      };
    }).toList();

    // Summary counts
    final optimalCount = evaluatedList.where((e) => (e['eval'] as NutrientEvaluation).statusLevel == NutrientStatusLevel.optimal).length;
    final deficitCount = evaluatedList.where((e) => (e['eval'] as NutrientEvaluation).statusLevel == NutrientStatusLevel.deficit).length;
    final warningCount = evaluatedList.where((e) => (e['eval'] as NutrientEvaluation).statusLevel == NutrientStatusLevel.warning).length;
    final exceededCount = evaluatedList.where((e) => (e['eval'] as NutrientEvaluation).statusLevel == NutrientStatusLevel.exceeded).length;

    // Filter items
    final filtered = evaluatedList.where((e) {
      final def = e['def'] as _NutrientAnalysisDef;
      final eval = e['eval'] as NutrientEvaluation;
      final matchesCat = _selectedCategory == 'Alle' || def.category == _selectedCategory;
      final matchesStatus = _statusFilter == null || eval.statusLevel == _statusFilter;
      return matchesCat && matchesStatus;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Tages-Nährwertanalyse',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded, color: AppColors.textPrimary),
            tooltip: 'Höchstwerte anpassen',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NutritionTargetsScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Overview Card
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: CustomCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.analytics_rounded, color: AppColors.primary, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$optimalCount von ${evaluatedList.length} Nährwerten im Ziel',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Basierend auf deinen geloggten Mahlzeiten für heute.',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(color: AppColors.cardBorder, height: 1),
                  const SizedBox(height: 12),
                  // Quick Filter Badges
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildSummaryStatTile(
                        count: deficitCount,
                        label: 'Defizit',
                        color: const Color(0xFFE53935),
                        isSelected: _statusFilter == NutrientStatusLevel.deficit,
                        onTap: () {
                          setState(() {
                            _statusFilter = _statusFilter == NutrientStatusLevel.deficit ? null : NutrientStatusLevel.deficit;
                          });
                        },
                      ),
                      _buildSummaryStatTile(
                        count: warningCount,
                        label: 'Gering',
                        color: const Color(0xFFF57C00),
                        isSelected: _statusFilter == NutrientStatusLevel.warning,
                        onTap: () {
                          setState(() {
                            _statusFilter = _statusFilter == NutrientStatusLevel.warning ? null : NutrientStatusLevel.warning;
                          });
                        },
                      ),
                      _buildSummaryStatTile(
                        count: optimalCount,
                        label: 'Optimal',
                        color: const Color(0xFF2E7D32),
                        isSelected: _statusFilter == NutrientStatusLevel.optimal,
                        onTap: () {
                          setState(() {
                            _statusFilter = _statusFilter == NutrientStatusLevel.optimal ? null : NutrientStatusLevel.optimal;
                          });
                        },
                      ),
                      _buildSummaryStatTile(
                        count: exceededCount,
                        label: 'Zu viel',
                        color: const Color(0xFFD32F2F),
                        isSelected: _statusFilter == NutrientStatusLevel.exceeded,
                        onTap: () {
                          setState(() {
                            _statusFilter = _statusFilter == NutrientStatusLevel.exceeded ? null : NutrientStatusLevel.exceeded;
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Category Chips
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = _categories[index];
                final isSelected = _selectedCategory == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedCategory = cat);
                    }
                  },
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.surface,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 13,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  showCheckmark: false,
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          // Nutrient list
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle_outline_rounded, size: 48, color: AppColors.textSecondary.withValues(alpha: 0.5)),
                        const SizedBox(height: 12),
                        const Text(
                          'Keine Nährwerte in dieser Kategorie',
                          style: TextStyle(fontSize: 15, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      final def = item['def'] as _NutrientAnalysisDef;
                      final consumed = item['consumed'] as double;
                      final goal = item['goal'] as double;
                      final eval = item['eval'] as NutrientEvaluation;

                      final progress = (eval.percentage).clamp(0.0, 1.0);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: CustomCard(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: eval.color.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(def.icon, color: eval.color, size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      def.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  // Status Badge
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: eval.backgroundColor,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: eval.color.withValues(alpha: 0.3)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(eval.statusIcon, color: eval.color, size: 14),
                                        const SizedBox(width: 4),
                                        Text(
                                          eval.statusLabel,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: eval.color,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),

                              // Value text row
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Aufgenommen: ${_formatVal(consumed)} ${def.unit}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: eval.color,
                                    ),
                                  ),
                                  Text(
                                    'Ziel / Limit: ${_formatVal(goal)} ${def.unit}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),

                              // Progress bar
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 8,
                                  backgroundColor: eval.color.withValues(alpha: 0.12),
                                  valueColor: AlwaysStoppedAnimation<Color>(eval.color),
                                ),
                              ),
                              const SizedBox(height: 8),

                              // Detail hint message
                              Text(
                                eval.detailMessage,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: eval.color,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStatTile({
    required int count,
    required String label,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? color : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
