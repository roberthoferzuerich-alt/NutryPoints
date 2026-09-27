import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/nutrient_status_helper.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_card.dart';
import '../../data/models/models.dart';
import '../../state/profile_provider.dart';
import 'swiss_auto_calculator_dialog.dart';

class NutritionTargetsScreen extends StatefulWidget {
  const NutritionTargetsScreen({super.key});

  @override
  State<NutritionTargetsScreen> createState() => _NutritionTargetsScreenState();
}

class _NutrientFieldDef {
  final String key;
  final String title;
  final String unit;
  final String category;
  final IconData icon;
  final String description;
  final double defaultValue;
  final bool isInt;

  const _NutrientFieldDef({
    required this.key,
    required this.title,
    required this.unit,
    required this.category,
    required this.icon,
    required this.description,
    required this.defaultValue,
    this.isInt = false,
  });
}

class _NutritionTargetsScreenState extends State<NutritionTargetsScreen> {
  final Map<String, TextEditingController> _controllers = {};
  String _selectedCategory = 'Alle';
  String _searchQuery = '';

  static const List<String> _categories = [
    'Alle',
    'Makronährstoffe',
    'Fette & Zucker',
    'Vitamine',
    'Mineralstoffe',
    'Sonstiges',
  ];

  static const List<_NutrientFieldDef> _fieldDefs = [
    // Makronährstoffe
    _NutrientFieldDef(
      key: 'calorieGoal',
      title: 'Tageskalorien',
      unit: 'kcal',
      category: 'Makronährstoffe',
      icon: Icons.local_fire_department_rounded,
      description: 'Empfohlene Kalorienzufuhr pro Tag',
      defaultValue: 2029,
      isInt: true,
    ),
    _NutrientFieldDef(
      key: 'proteinGoal',
      title: 'Eiweiß (Protein)',
      unit: 'g',
      category: 'Makronährstoffe',
      icon: Icons.fitness_center_rounded,
      description: 'Bausteine für Muskeln und Gewebe',
      defaultValue: 99.0,
    ),
    _NutrientFieldDef(
      key: 'carbsGoal',
      title: 'Kohlenhydrate',
      unit: 'g',
      category: 'Makronährstoffe',
      icon: Icons.grain_rounded,
      description: 'Hauptenergieträger des Körpers',
      defaultValue: 247.0,
    ),
    _NutrientFieldDef(
      key: 'fatGoal',
      title: 'Fett (Gesamt)',
      unit: 'g',
      category: 'Makronährstoffe',
      icon: Icons.water_drop_rounded,
      description: 'Essentieller Nährstoff & Energielieferant',
      defaultValue: 65.0,
    ),
    _NutrientFieldDef(
      key: 'fiberGoal',
      title: 'Ballaststoffe',
      unit: 'g',
      category: 'Makronährstoffe',
      icon: Icons.grass_rounded,
      description: 'Fördert die Verdauung und Sättigung',
      defaultValue: 30.0,
    ),

    // Fette & Zucker
    _NutrientFieldDef(
      key: 'sugarGoal',
      title: 'Gesamtzucker',
      unit: 'g',
      category: 'Fette & Zucker',
      icon: Icons.cookie_rounded,
      description: 'Empfohlene Höchstmenge an Zucker',
      defaultValue: 50.0,
    ),
    _NutrientFieldDef(
      key: 'addedSugarGoal',
      title: 'Hinzugefügter Zucker',
      unit: 'g',
      category: 'Fette & Zucker',
      icon: Icons.cake_rounded,
      description: 'Maximaler freier/zugesetzter Zucker',
      defaultValue: 25.0,
    ),
    _NutrientFieldDef(
      key: 'saturatedFatGoal',
      title: 'Gesättigte Fettsäuren',
      unit: 'g',
      category: 'Fette & Zucker',
      icon: Icons.oil_barrel_rounded,
      description: 'Empfohlene Obergrenze',
      defaultValue: 20.0,
    ),
    _NutrientFieldDef(
      key: 'monounsaturatedFatGoal',
      title: 'Einfach ungesättigte Fette',
      unit: 'g',
      category: 'Fette & Zucker',
      icon: Icons.eco_rounded,
      description: 'Gesunde Fette (z. B. Olivenöl, Avocado)',
      defaultValue: 30.0,
    ),
    _NutrientFieldDef(
      key: 'polyunsaturatedFatGoal',
      title: 'Mehrfach ungesättigte Fette',
      unit: 'g',
      category: 'Fette & Zucker',
      icon: Icons.set_meal_rounded,
      description: 'Omega-3 & Omega-6 Fettsäuren',
      defaultValue: 15.0,
    ),
    _NutrientFieldDef(
      key: 'transFatGoal',
      title: 'Trans-Fettsäuren',
      unit: 'g',
      category: 'Fette & Zucker',
      icon: Icons.warning_amber_rounded,
      description: 'Strikte Obergrenze',
      defaultValue: 2.0,
    ),
    _NutrientFieldDef(
      key: 'cholesterolGoal',
      title: 'Cholesterin',
      unit: 'mg',
      category: 'Fette & Zucker',
      icon: Icons.favorite_rounded,
      description: 'Empfohlener Höchstwert',
      defaultValue: 300.0,
    ),
    _NutrientFieldDef(
      key: 'sodiumGoal',
      title: 'Natrium',
      unit: 'mg',
      category: 'Fette & Zucker',
      icon: Icons.restaurant_rounded,
      description: 'Maximaler Natriumgehalt',
      defaultValue: 2300.0,
    ),
    _NutrientFieldDef(
      key: 'saltGoal',
      title: 'Speisesalz',
      unit: 'g',
      category: 'Fette & Zucker',
      icon: Icons.rice_bowl_rounded,
      description: 'Maximale Tagesmenge an Salz',
      defaultValue: 6.0,
    ),

    // Vitamine
    _NutrientFieldDef(
      key: 'vitaminAGoal',
      title: 'Vitamin A',
      unit: 'µg',
      category: 'Vitamine',
      icon: Icons.remove_red_eye_rounded,
      description: 'Für Sehkraft und Immunsystem',
      defaultValue: 800.0,
    ),
    _NutrientFieldDef(
      key: 'vitaminB1Goal',
      title: 'Vitamin B1 (Thiamin)',
      unit: 'mg',
      category: 'Vitamine',
      icon: Icons.bolt_rounded,
      description: 'Unterstützt das Nervensystem',
      defaultValue: 1.2,
    ),
    _NutrientFieldDef(
      key: 'vitaminB2Goal',
      title: 'Vitamin B2 (Riboflavin)',
      unit: 'mg',
      category: 'Vitamine',
      icon: Icons.lightbulb_rounded,
      description: 'Wichtig für den Energiestoffwechsel',
      defaultValue: 1.4,
    ),
    _NutrientFieldDef(
      key: 'vitaminB3Goal',
      title: 'Vitamin B3 (Niacin)',
      unit: 'mg',
      category: 'Vitamine',
      icon: Icons.electric_bolt_rounded,
      description: 'Für Haut und Nerven',
      defaultValue: 16.0,
    ),
    _NutrientFieldDef(
      key: 'vitaminB5Goal',
      title: 'Vitamin B5 (Pantothensäure)',
      unit: 'mg',
      category: 'Vitamine',
      icon: Icons.shield_rounded,
      description: 'Hormonsynthese & Energie',
      defaultValue: 6.0,
    ),
    _NutrientFieldDef(
      key: 'vitaminB6Goal',
      title: 'Vitamin B6',
      unit: 'mg',
      category: 'Vitamine',
      icon: Icons.psychology_rounded,
      description: 'Proteinstoffwechsel & Gehirn',
      defaultValue: 1.4,
    ),
    _NutrientFieldDef(
      key: 'vitaminB7Goal',
      title: 'Vitamin B7 (Biotin)',
      unit: 'µg',
      category: 'Vitamine',
      icon: Icons.face_rounded,
      description: 'Für Haare, Haut & Nägel',
      defaultValue: 50.0,
    ),
    _NutrientFieldDef(
      key: 'vitaminB9Goal',
      title: 'Vitamin B9 (Folsäure)',
      unit: 'µg',
      category: 'Vitamine',
      icon: Icons.child_care_rounded,
      description: 'Zellteilung & Blutbildung',
      defaultValue: 300.0,
    ),
    _NutrientFieldDef(
      key: 'vitaminB12Goal',
      title: 'Vitamin B12',
      unit: 'µg',
      category: 'Vitamine',
      icon: Icons.bloodtype_rounded,
      description: 'Nervenfunktion & Rote Blutkörperchen',
      defaultValue: 4.0,
    ),
    _NutrientFieldDef(
      key: 'vitaminCGoal',
      title: 'Vitamin C',
      unit: 'mg',
      category: 'Vitamine',
      icon: Icons.health_and_safety_rounded,
      description: 'Immunabwehr & Immunsystem',
      defaultValue: 100.0,
    ),
    _NutrientFieldDef(
      key: 'vitaminDGoal',
      title: 'Vitamin D',
      unit: 'µg',
      category: 'Vitamine',
      icon: Icons.wb_sunny_rounded,
      description: 'Knochen & Abwehrkräfte',
      defaultValue: 20.0,
    ),
    _NutrientFieldDef(
      key: 'vitaminEGoal',
      title: 'Vitamin E',
      unit: 'mg',
      category: 'Vitamine',
      icon: Icons.verified_user_rounded,
      description: 'Antioxidativer Zellschutz',
      defaultValue: 12.0,
    ),
    _NutrientFieldDef(
      key: 'vitaminKGoal',
      title: 'Vitamin K',
      unit: 'µg',
      category: 'Vitamine',
      icon: Icons.healing_rounded,
      description: 'Blutgerinnung & Knochengesundheit',
      defaultValue: 70.0,
    ),

    // Mineralstoffe
    _NutrientFieldDef(
      key: 'potassiumGoal',
      title: 'Kalium',
      unit: 'mg',
      category: 'Mineralstoffe',
      icon: Icons.monitor_heart_rounded,
      description: 'Blutdruck & Muskelfunktion',
      defaultValue: 3500.0,
    ),
    _NutrientFieldDef(
      key: 'calciumGoal',
      title: 'Calcium',
      unit: 'mg',
      category: 'Mineralstoffe',
      icon: Icons.sports_gymnastics_rounded,
      description: 'Knochen & Zähne',
      defaultValue: 1000.0,
    ),
    _NutrientFieldDef(
      key: 'ironGoal',
      title: 'Eisen',
      unit: 'mg',
      category: 'Mineralstoffe',
      icon: Icons.invert_colors_rounded,
      description: 'Sauerstofftransport im Blut',
      defaultValue: 14.0,
    ),
    _NutrientFieldDef(
      key: 'magnesiumGoal',
      title: 'Magnesium',
      unit: 'mg',
      category: 'Mineralstoffe',
      icon: Icons.directions_run_rounded,
      description: 'Muskelentspannung & Energie',
      defaultValue: 350.0,
    ),
    _NutrientFieldDef(
      key: 'zincGoal',
      title: 'Zink',
      unit: 'mg',
      category: 'Mineralstoffe',
      icon: Icons.biotech_rounded,
      description: 'Wundheilung & Immunsystem',
      defaultValue: 10.0,
    ),
    _NutrientFieldDef(
      key: 'copperGoal',
      title: 'Kupfer',
      unit: 'mg',
      category: 'Mineralstoffe',
      icon: Icons.blur_on_rounded,
      description: 'Bindegewebe & Eisenaufnahme',
      defaultValue: 1.2,
    ),
    _NutrientFieldDef(
      key: 'manganeseGoal',
      title: 'Mangan',
      unit: 'mg',
      category: 'Mineralstoffe',
      icon: Icons.auto_awesome_rounded,
      description: 'Knorpelaufbau & Enzymbildung',
      defaultValue: 3.0,
    ),
    _NutrientFieldDef(
      key: 'iodineGoal',
      title: 'Jod',
      unit: 'µg',
      category: 'Mineralstoffe',
      icon: Icons.medical_services_rounded,
      description: 'Schilddrüsenhormone',
      defaultValue: 150.0,
    ),
    _NutrientFieldDef(
      key: 'seleniumGoal',
      title: 'Selen',
      unit: 'µg',
      category: 'Mineralstoffe',
      icon: Icons.shield_moon_rounded,
      description: 'Zellschutz vor freier Radikalen',
      defaultValue: 60.0,
    ),
    _NutrientFieldDef(
      key: 'phosphorusGoal',
      title: 'Phosphor',
      unit: 'mg',
      category: 'Mineralstoffe',
      icon: Icons.bubble_chart_rounded,
      description: 'Zellmembranen & Energiespeicher',
      defaultValue: 700.0,
    ),
    _NutrientFieldDef(
      key: 'chlorideGoal',
      title: 'Chlorid',
      unit: 'mg',
      category: 'Mineralstoffe',
      icon: Icons.opacity_rounded,
      description: 'Magensäure & Elektrolythaushalt',
      defaultValue: 2300.0,
    ),

    // Sonstiges
    _NutrientFieldDef(
      key: 'waterGoalLiters',
      title: 'Wasserziel',
      unit: 'L',
      category: 'Sonstiges',
      icon: Icons.water_drop_outlined,
      description: 'Tägliche Flüssigkeitszufuhr',
      defaultValue: 2.0,
    ),
    _NutrientFieldDef(
      key: 'alcoholGoal',
      title: 'Alkohol (Maximal)',
      unit: 'g',
      category: 'Sonstiges',
      icon: Icons.local_bar_rounded,
      description: 'Empfohlene Obergrenze',
      defaultValue: 0.0,
    ),
  ];

  @override
  void initState() {
    super.initState();
    final goals = context.read<ProfileProvider>().goals;
    _initControllers(goals);
  }

  void _initControllers(NutritionGoals goals) {
    final Map<String, dynamic> json = goals.toJson();
    for (final def in _fieldDefs) {
      final val = json[def.key];
      String textVal = '';
      if (val != null) {
        if (def.isInt) {
          textVal = (val as num).toInt().toString();
        } else {
          final dVal = (val as num).toDouble();
          textVal = dVal == dVal.roundToDouble()
              ? dVal.toInt().toString()
              : dVal.toString();
        }
      } else {
        textVal = def.defaultValue.toString();
      }
      _controllers[def.key] = TextEditingController(text: textVal);
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _resetToDefaults() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Höchstwerte zurücksetzen?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Möchtest du alle Nährwert-Höchstwerte auf die Standard-Empfehlungen zurücksetzen?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Abbrechen', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              final defaultGoals = const NutritionGoals();
              setState(() {
                for (final def in _fieldDefs) {
                  final textVal = def.isInt
                      ? def.defaultValue.toInt().toString()
                      : (def.defaultValue == def.defaultValue.roundToDouble()
                          ? def.defaultValue.toInt().toString()
                          : def.defaultValue.toString());
                  _controllers[def.key]?.text = textVal;
                }
              });
              context.read<ProfileProvider>().updateGoals(defaultGoals);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Alle Nährwert-Höchstwerte auf Standard zurückgesetzt!'),
                  backgroundColor: AppColors.primary,
                ),
              );
            },
            child: const Text('Zurücksetzen', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _saveAllGoals() {
    final goals = context.read<ProfileProvider>().goals;
    final Map<String, dynamic> json = goals.toJson();

    for (final def in _fieldDefs) {
      final text = _controllers[def.key]?.text.trim() ?? '';
      final parsedNum = double.tryParse(text.replaceAll(',', '.'));
      if (parsedNum != null) {
        json[def.key] = def.isInt ? parsedNum.toInt() : parsedNum;
      }
    }

    final updated = NutritionGoals.fromJson(json);
    context.read<ProfileProvider>().updateGoals(updated);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white),
            SizedBox(width: 10),
            Text('Nährwert-Höchstwerte erfolgreich gespeichert!'),
          ],
        ),
        backgroundColor: AppColors.primary,
        duration: Duration(seconds: 2),
      ),
    );

    Navigator.of(context).pop();
  }

  List<_NutrientFieldDef> get _filteredFields {
    return _fieldDefs.where((def) {
      final matchesCategory = _selectedCategory == 'Alle' || def.category == _selectedCategory;
      final matchesQuery = _searchQuery.isEmpty ||
          def.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          def.description.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredFields;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Nährwert-Höchstwerte',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        actions: [
          IconButton(
            icon: const Text('🇨🇭', style: TextStyle(fontSize: 20)),
            tooltip: 'Automatisch berechnen (SGE / BLV)',
            onPressed: () async {
              final profileProvider = context.read<ProfileProvider>();
              await showDialog(
                context: context,
                builder: (_) => const SwissAutoCalculatorDialog(),
              );
              if (mounted) {
                setState(() => _initControllers(profileProvider.goals));
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.restart_alt_rounded, color: AppColors.textPrimary),
            tooltip: 'Auf Standards zurücksetzen',
            onPressed: _resetToDefaults,
          ),
        ],
      ),
      body: Column(
        children: [
          // Header description card with Auto-Calculate Button
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: CustomCard(
              padding: const EdgeInsets.all(14),
              backgroundColor: AppColors.primary.withValues(alpha: 0.08),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.tune_rounded, color: AppColors.primary, size: 22),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Lege die Höchst- und Zielwerte aller Makro- und Mikronährstoffe für deinen Tag fest.',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 40,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final profileProvider = context.read<ProfileProvider>();
                        await showDialog(
                          context: context,
                          builder: (_) => const SwissAutoCalculatorDialog(),
                        );
                        if (mounted) {
                          setState(() => _initControllers(profileProvider.goals));
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Text('🇨🇭 ', style: TextStyle(fontSize: 16)),
                      label: const Text(
                        'SGE / BLV Werte automatisch berechnen 🪄',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val.trim()),
              decoration: InputDecoration(
                hintText: 'Nährwert suchen (z. B. Vitamin C, Zink)...',
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () => setState(() => _searchQuery = ''),
                      )
                    : null,
                filled: true,
                fillColor: AppColors.surface,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Filter pills
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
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

          // Nutrient input fields list
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off_rounded, size: 48, color: AppColors.textSecondary.withValues(alpha: 0.5)),
                        const SizedBox(height: 12),
                        const Text(
                          'Keine Nährwerte gefunden',
                          style: TextStyle(fontSize: 16, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final def = filtered[index];
                      final controller = _controllers[def.key];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: CustomCard(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(def.icon, color: AppColors.primary, size: 22),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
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
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      def.description,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Builder(
                                      builder: (_) {
                                        final goalType = NutrientStatusHelper.getGoalType(def.key);
                                        final label = goalType == NutrientGoalType.minimumTarget
                                            ? 'Mindestziel'
                                            : (goalType == NutrientGoalType.maximumLimit ? 'Obergrenze' : 'Zielbereich');
                                        final color = goalType == NutrientGoalType.minimumTarget
                                            ? const Color(0xFF2E7D32)
                                            : (goalType == NutrientGoalType.maximumLimit ? const Color(0xFFE53935) : const Color(0xFF1E88E5));
                                        return Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: color.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            label,
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: color,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              SizedBox(
                                width: 100,
                                child: TextField(
                                  controller: controller,
                                  keyboardType: TextInputType.numberWithOptions(decimal: !def.isInt),
                                  textAlign: TextAlign.end,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: AppColors.primary,
                                  ),
                                  decoration: InputDecoration(
                                    suffixText: ' ${def.unit}',
                                    suffixStyle: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.normal,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    isDense: true,
                                    filled: true,
                                    fillColor: AppColors.background,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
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
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: DarkPillButton(
            label: 'Höchstwerte speichern',
            icon: Icons.check_circle_outline_rounded,
            onPressed: _saveAllGoals,
          ),
        ),
      ),
    );
  }
}
