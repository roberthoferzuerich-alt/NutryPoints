import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../state/step_provider.dart';

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({super.key});

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  IconData _getIconData(int codePoint) {
    if (codePoint == Icons.pets_rounded.codePoint) return Icons.pets_rounded;
    if (codePoint == Icons.pets.codePoint) return Icons.pets;
    if (codePoint == Icons.directions_bike_rounded.codePoint) return Icons.directions_bike_rounded;
    if (codePoint == Icons.directions_run_rounded.codePoint) return Icons.directions_run_rounded;
    if (codePoint == Icons.directions_walk_rounded.codePoint) return Icons.directions_walk_rounded;
    if (codePoint == Icons.hiking_rounded.codePoint) return Icons.hiking_rounded;
    if (codePoint == Icons.bolt_rounded.codePoint) return Icons.bolt_rounded;
    if (codePoint == Icons.pedal_bike_rounded.codePoint) return Icons.pedal_bike_rounded;
    if (codePoint == Icons.pool_rounded.codePoint) return Icons.pool_rounded;
    if (codePoint == Icons.rowing_rounded.codePoint) return Icons.rowing_rounded;
    if (codePoint == Icons.fitness_center_rounded.codePoint) return Icons.fitness_center_rounded;
    if (codePoint == Icons.sports_gymnastics_rounded.codePoint) return Icons.sports_gymnastics_rounded;
    if (codePoint == Icons.local_fire_department_rounded.codePoint) return Icons.local_fire_department_rounded;
    if (codePoint == Icons.self_improvement_rounded.codePoint) return Icons.self_improvement_rounded;
    if (codePoint == Icons.sports_soccer_rounded.codePoint) return Icons.sports_soccer_rounded;
    if (codePoint == Icons.sports_basketball_rounded.codePoint) return Icons.sports_basketball_rounded;
    if (codePoint == Icons.sports_tennis_rounded.codePoint) return Icons.sports_tennis_rounded;
    if (codePoint == Icons.sports_handball_rounded.codePoint) return Icons.sports_handball_rounded;
    if (codePoint == Icons.sports_score_rounded.codePoint) return Icons.sports_score_rounded;
    if (codePoint == Icons.sports_volleyball_rounded.codePoint) return Icons.sports_volleyball_rounded;
    if (codePoint == Icons.sports_mma_rounded.codePoint) return Icons.sports_mma_rounded;
    if (codePoint == Icons.music_note_rounded.codePoint) return Icons.music_note_rounded;
    if (codePoint == Icons.roller_skating_rounded.codePoint) return Icons.roller_skating_rounded;
    if (codePoint == Icons.downhill_skiing_rounded.codePoint) return Icons.downhill_skiing_rounded;
    if (codePoint == Icons.grass_rounded.codePoint) return Icons.grass_rounded;
    if (codePoint == Icons.cleaning_services_rounded.codePoint) return Icons.cleaning_services_rounded;
    return Icons.directions_run_rounded;
  }

  void _showAddActivitySheet() {
    final List<Map<String, dynamic>> allActivityTypes = [
      // Ausdauer
      {'category': 'Ausdauer', 'name': 'Spaziergang', 'icon': Icons.directions_walk_rounded, 'kcalPerMin': 4.0},
      {'category': 'Ausdauer', 'name': 'Laufen/Hund', 'icon': Icons.pets_rounded, 'kcalPerMin': 3.3},
      {'category': 'Ausdauer', 'name': 'Nordic Walking', 'icon': Icons.hiking_rounded, 'kcalPerMin': 6.0},
      {'category': 'Ausdauer', 'name': 'Laufen / Joggen', 'icon': Icons.directions_run_rounded, 'kcalPerMin': 9.0},
      {'category': 'Ausdauer', 'name': 'Schnelles Laufen', 'icon': Icons.bolt_rounded, 'kcalPerMin': 11.5},
      {'category': 'Ausdauer', 'name': 'Radfahren', 'icon': Icons.directions_bike_rounded, 'kcalPerMin': 6.5},
      {'category': 'Ausdauer', 'name': 'Zügiges Radfahren', 'icon': Icons.directions_bike_rounded, 'kcalPerMin': 10.0},
      {'category': 'Ausdauer', 'name': 'Heimtrainer', 'icon': Icons.pedal_bike_rounded, 'kcalPerMin': 7.5},
      {'category': 'Ausdauer', 'name': 'Crosstrainer', 'icon': Icons.directions_run_rounded, 'kcalPerMin': 8.0},
      {'category': 'Ausdauer', 'name': 'Schwimmen', 'icon': Icons.pool_rounded, 'kcalPerMin': 8.5},
      {'category': 'Ausdauer', 'name': 'Rudern', 'icon': Icons.rowing_rounded, 'kcalPerMin': 8.0},
      {'category': 'Ausdauer', 'name': 'Seilspringen', 'icon': Icons.sports_gymnastics_rounded, 'kcalPerMin': 12.0},

      // Kraft & Fitness
      {'category': 'Kraft', 'name': 'Krafttraining', 'icon': Icons.fitness_center_rounded, 'kcalPerMin': 6.0},
      {'category': 'Kraft', 'name': 'Calisthenics', 'icon': Icons.sports_gymnastics_rounded, 'kcalPerMin': 7.0},
      {'category': 'Kraft', 'name': 'HIIT / Tabata', 'icon': Icons.local_fire_department_rounded, 'kcalPerMin': 11.0},
      {'category': 'Kraft', 'name': 'CrossFit', 'icon': Icons.fitness_center_rounded, 'kcalPerMin': 11.5},
      {'category': 'Kraft', 'name': 'Pilates', 'icon': Icons.self_improvement_rounded, 'kcalPerMin': 4.5},
      {'category': 'Kraft', 'name': 'Yoga / Stretching', 'icon': Icons.self_improvement_rounded, 'kcalPerMin': 3.5},

      // Ballsport
      {'category': 'Ballsport', 'name': 'Fußball', 'icon': Icons.sports_soccer_rounded, 'kcalPerMin': 9.0},
      {'category': 'Ballsport', 'name': 'Basketball', 'icon': Icons.sports_basketball_rounded, 'kcalPerMin': 8.5},
      {'category': 'Ballsport', 'name': 'Tennis', 'icon': Icons.sports_tennis_rounded, 'kcalPerMin': 8.0},
      {'category': 'Ballsport', 'name': 'Padel / Squash', 'icon': Icons.sports_tennis_rounded, 'kcalPerMin': 10.5},
      {'category': 'Ballsport', 'name': 'Badminton', 'icon': Icons.sports_handball_rounded, 'kcalPerMin': 6.0},
      {'category': 'Ballsport', 'name': 'Tischtennis', 'icon': Icons.sports_score_rounded, 'kcalPerMin': 4.0},
      {'category': 'Ballsport', 'name': 'Volleyball', 'icon': Icons.sports_volleyball_rounded, 'kcalPerMin': 6.0},

      // Kampfsport & Tanz
      {'category': 'Kampfsport', 'name': 'Boxen / Kickboxen', 'icon': Icons.sports_mma_rounded, 'kcalPerMin': 10.5},
      {'category': 'Kampfsport', 'name': 'Kampfsport (Judo/BJJ)', 'icon': Icons.sports_mma_rounded, 'kcalPerMin': 10.0},
      {'category': 'Kampfsport', 'name': 'Tanzen / Zumba', 'icon': Icons.music_note_rounded, 'kcalPerMin': 7.5},

      // Freizeit & Alltag
      {'category': 'Freizeit', 'name': 'Inlineskaten', 'icon': Icons.roller_skating_rounded, 'kcalPerMin': 7.5},
      {'category': 'Freizeit', 'name': 'Skifahren', 'icon': Icons.downhill_skiing_rounded, 'kcalPerMin': 8.0},
      {'category': 'Freizeit', 'name': 'Gartenarbeit', 'icon': Icons.grass_rounded, 'kcalPerMin': 4.5},
      {'category': 'Freizeit', 'name': 'Hausarbeit', 'icon': Icons.cleaning_services_rounded, 'kcalPerMin': 3.5},
    ];

    String selectedCategory = 'Alle';
    String searchQuery = '';
    Map<String, dynamic> selectedType = allActivityTypes.first;

    final durationController = TextEditingController(text: '30');
    final kcalController = TextEditingController(text: '195');

    void updateKcal(String minsStr) {
      final mins = int.tryParse(minsStr) ?? 0;
      final kcal = (mins * (selectedType['kcalPerMin'] as double)).round();
      kcalController.text = kcal.toString();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final bottomInset = MediaQuery.of(context).viewInsets.bottom;
            final bottomSystemPadding = MediaQuery.of(context).padding.bottom;
            final effectiveBottomPadding = (bottomInset > 0 ? bottomInset : bottomSystemPadding) + 20.0;

            final categories = ['Alle', 'Ausdauer', 'Kraft', 'Ballsport', 'Kampfsport', 'Freizeit'];

            final filteredTypes = allActivityTypes.where((item) {
              final matchCat = selectedCategory == 'Alle' || item['category'] == selectedCategory;
              final matchSearch = searchQuery.isEmpty ||
                  (item['name'] as String).toLowerCase().contains(searchQuery.toLowerCase());
              return matchCat && matchSearch;
            }).toList();

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: effectiveBottomPadding,
              ),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.85,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Training hinzufügen',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Search field
                    TextField(
                      onChanged: (val) {
                        setSheetState(() {
                          searchQuery = val.trim();
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Aktivität suchen...',
                        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary, size: 20),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: Color(0xFF13B5F2), width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Category chips
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        separatorBuilder: (context, index) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final cat = categories[index];
                          final isSelected = selectedCategory == cat;
                          return ChoiceChip(
                            label: Text(
                              cat,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                color: isSelected ? Colors.white : AppColors.textPrimary,
                              ),
                            ),
                            selected: isSelected,
                            selectedColor: const Color(0xFF13B5F2),
                            backgroundColor: const Color(0xFFF1F5F9),
                            onSelected: (_) {
                              setSheetState(() {
                                selectedCategory = cat;
                              });
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Activities Selector List
                    Flexible(
                      child: SizedBox(
                        height: 110,
                        child: filteredTypes.isEmpty
                            ? const Center(
                                child: Text('Keine Aktivität gefunden', style: TextStyle(color: AppColors.textSecondary)),
                              )
                            : ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: filteredTypes.length,
                                separatorBuilder: (context, index) => const SizedBox(width: 10),
                                itemBuilder: (context, index) {
                                  final type = filteredTypes[index];
                                  final isSelected = selectedType['name'] == type['name'];
                                  return GestureDetector(
                                    onTap: () {
                                      setSheetState(() {
                                        selectedType = type;
                                        updateKcal(durationController.text);
                                      });
                                    },
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 180),
                                      width: 95,
                                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                                      decoration: BoxDecoration(
                                        color: isSelected ? const Color(0xFFE0F7FA) : const Color(0xFFF8FAFC),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: isSelected ? const Color(0xFF13B5F2) : const Color(0xFFE2E8F0),
                                          width: isSelected ? 2 : 1,
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            type['icon'] as IconData,
                                            color: isSelected ? const Color(0xFF13B5F2) : const Color(0xFF546E7A),
                                            size: 26,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            type['name'] as String,
                                            textAlign: TextAlign.center,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                              color: isSelected ? const Color(0xFF13B5F2) : AppColors.textPrimary,
                                              height: 1.1,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '~${(type['kcalPerMin'] as double).toStringAsFixed(1)} kcal/m',
                                            style: TextStyle(
                                              fontSize: 9,
                                              color: isSelected ? const Color(0xFF0288D1) : AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Inputs: Dauer & Kalorien
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Dauer (Minuten)',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: durationController,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                onChanged: (val) => setSheetState(() => updateKcal(val)),
                                decoration: InputDecoration(
                                  suffixText: 'Min',
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(color: Color(0xFF13B5F2), width: 2),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Verbrannt (kcal)',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: kcalController,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                decoration: InputDecoration(
                                  suffixText: 'kcal',
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(color: Color(0xFF13B5F2), width: 2),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Speichern Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF13B5F2),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                          elevation: 0,
                        ),
                        onPressed: () {
                          final mins = int.tryParse(durationController.text.trim()) ?? 0;
                          final kcal = int.tryParse(kcalController.text.trim()) ?? 0;
                          if (mins > 0) {
                            final iconData = selectedType['icon'] as IconData;
                            final activity = LoggedActivity(
                              title: selectedType['name'] as String,
                              iconCodePoint: iconData.codePoint,
                              durationMinutes: mins,
                              burnedKcal: kcal,
                              timestamp: DateTime.now(),
                            );

                            context.read<StepProvider>().addActivity(activity);

                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${selectedType['name']} ($mins Min, $kcal kcal) gespeichert!'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                        child: const Text(
                          'Speichern',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showEditStepsDialog(BuildContext context, StepProvider stepProvider) {
    final controller = TextEditingController(text: stepProvider.stepCount.toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Schritte anpassen',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(
            labelText: 'Anzahl Schritte',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFF28D5F), width: 2),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Abbrechen', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF28D5F),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              final newSteps = int.tryParse(controller.text.trim());
              if (newSteps != null) {
                stepProvider.setManualSteps(newSteps);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Speichern', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stepProvider = context.watch<StepProvider>();
    final int steps = stepProvider.stepCount;
    final double distanceKm = steps * 0.0007; // ~0.7m per step
    final int burnedKcal = stepProvider.burnedCalories.round();
    final double progress = stepProvider.progressRatio;
    final activities = stepProvider.loggedActivities;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF2C3E50), size: 24),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Aktivitäten',
          style: TextStyle(
            color: Color(0xFF2C3E50),
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section Title: Schritte
                    const Text(
                      'Schritte',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Card: Schritte Banner matching screenshot
                    GestureDetector(
                      onTap: () => _showEditStepsDialog(context, stepProvider),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 22.0),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF28D5F),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x18F28D5F),
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${Formatters.formatNumber(steps)} Schritte',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${distanceKm.toStringAsFixed(1)} km, $burnedKcal kcal',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                            const SizedBox(height: 18),

                            // Capsule Slider Track matching screenshot
                            Container(
                              width: double.infinity,
                              height: 24,
                              decoration: BoxDecoration(
                                color: const Color(0xFFD97349),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  final double availableWidth = constraints.maxWidth - 32;
                                  final double pillPosition = (availableWidth * progress).clamp(0.0, availableWidth);

                                  return Stack(
                                    children: [
                                      Positioned(
                                        left: 4 + pillPosition,
                                        top: 3,
                                        child: Container(
                                          width: 28,
                                          height: 18,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(10),
                                            boxShadow: const [
                                              BoxShadow(
                                                color: Color(0x20000000),
                                                blurRadius: 4,
                                                offset: Offset(0, 1),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Section 2: Workouts / Exercises List or Empty State
                    if (activities.isEmpty) ...[
                      const SizedBox(height: 20),
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(
                              Icons.directions_bike_rounded,
                              size: 88,
                              color: Color(0xFF37474F),
                            ),
                            SizedBox(height: 20),
                            Text(
                              'Füge dein erstes Training\nhinzu und es wird hier\nerscheinen.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF546E7A),
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Absolvierte Trainings',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2C3E50),
                            ),
                          ),
                          Text(
                            '${activities.length} ${activities.length == 1 ? 'Eintrag' : 'Einträge'}',
                            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: activities.length,
                        itemBuilder: (context, index) {
                          final act = activities[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE0F7FA),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    _getIconData(act.iconCodePoint),
                                    color: const Color(0xFF13B5F2),
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        act.title,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${act.durationMinutes} Min • ${act.burnedKcal} kcal',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.grey, size: 20),
                                  onPressed: () {
                                    stepProvider.removeActivity(act.id);
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Fixed Bottom Cyan Button: MEHR HINZUFÜGEN (Protected against System Navigation bar)
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.only(left: 24.0, right: 24.0, top: 12.0, bottom: 16.0),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x0A000000),
                      blurRadius: 8,
                      offset: Offset(0, -3),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF13B5F2),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26),
                      ),
                    ),
                    onPressed: _showAddActivitySheet,
                    icon: const Icon(
                      Icons.add_circle_outline_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                    label: const Text(
                      'MEHR HINZUFÜGEN',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
