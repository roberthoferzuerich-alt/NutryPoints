import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/custom_card.dart';
import '../../data/services/nutrition_trends_service.dart';
import '../../state/profile_provider.dart';

class NutritionTrendsScreen extends StatefulWidget {
  const NutritionTrendsScreen({super.key});

  @override
  State<NutritionTrendsScreen> createState() => _NutritionTrendsScreenState();
}

class _NutritionTrendsScreenState extends State<NutritionTrendsScreen> {
  final NutritionTrendsService _service = NutritionTrendsService();
  int _selectedDays = 7;
  Future<NutritionTrendReport>? _reportFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadReport();
  }

  void _loadReport() {
    final goals = context.read<ProfileProvider>().goals;
    _reportFuture = _service.buildReport(days: _selectedDays, goals: goals);
  }

  @override
  Widget build(BuildContext context) {
    final goals = context.watch<ProfileProvider>().goals;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Nährwert-Trends')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 7, label: Text('7 Tage')),
                ButtonSegment(value: 30, label: Text('30 Tage')),
              ],
              selected: {_selectedDays},
              onSelectionChanged: (selection) {
                setState(() {
                  _selectedDays = selection.first;
                  _loadReport();
                });
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<NutritionTrendReport>(
              future: _reportFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final report = snapshot.data;
                if (report == null) {
                  return const Center(child: Text('Keine Daten verfügbar.'));
                }

                final maxCal = [
                  goals.calorieGoal.toDouble() * 1.2,
                  ...report.dailyPoints.map((p) => p.calories),
                ].reduce((a, b) => a > b ? a : b);

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Summary Macros
                    CustomCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Durchschnitt (${report.trackedDaysCount} getrackte Tage)',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _MetricPill(
                                label: 'Kalorien',
                                value: '${report.avgCalories.round()}',
                                unit: 'kcal',
                                color: colorScheme.primary,
                              ),
                              _MetricPill(
                                label: 'KH',
                                value: '${report.avgCarbs.round()}',
                                unit: 'g',
                                color: AppColors.carbs,
                              ),
                              _MetricPill(
                                label: 'Protein',
                                value: '${report.avgProtein.round()}',
                                unit: 'g',
                                color: AppColors.protein,
                              ),
                              _MetricPill(
                                label: 'Fett',
                                value: '${report.avgFat.round()}',
                                unit: 'g',
                                color: AppColors.fat,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Calorie Bar Chart
                    CustomCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kalorienverlauf (Ziel: ${goals.calorieGoal} kcal)',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 190,
                            child: BarChart(
                              BarChartData(
                                maxY: maxCal > 0 ? maxCal : 2500,
                                gridData: const FlGridData(show: false),
                                borderData: FlBorderData(show: false),
                                titlesData: FlTitlesData(
                                  leftTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (val, meta) {
                                        final idx = val.toInt();
                                        if (idx < 0 ||
                                            idx >= report.dailyPoints.length) {
                                          return const SizedBox.shrink();
                                        }
                                        if (_selectedDays == 30 &&
                                            idx % 5 != 0) {
                                          return const SizedBox.shrink();
                                        }
                                        final d = report.dailyPoints[idx].date;
                                        return Padding(
                                          padding: const EdgeInsets.only(top: 6),
                                          child: Text(
                                            DateFormat('dd.MM').format(d),
                                            style: const TextStyle(fontSize: 10),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                barGroups: List.generate(
                                  report.dailyPoints.length,
                                  (i) {
                                    final pt = report.dailyPoints[i];
                                    final overGoal =
                                        pt.calories > goals.calorieGoal;
                                    return BarChartGroupData(
                                      x: i,
                                      barRods: [
                                        BarChartRodData(
                                          toY: pt.calories,
                                          width: _selectedDays == 7 ? 18 : 6,
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          color: overGoal
                                              ? AppColors.warning
                                              : colorScheme.primary,
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Micronutrient Ampel
                    CustomCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mikronährstoff-Durchschnitt (Ampel)',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...report.micronutrients.map((m) {
                            final Color statusColor;
                            if (m.isUpperLimit) {
                              statusColor = m.ratio <= 1.0
                                  ? AppColors.success
                                  : AppColors.error;
                            } else {
                              statusColor = m.ratio >= 0.8
                                  ? AppColors.success
                                  : (m.ratio >= 0.5
                                        ? AppColors.warning
                                        : AppColors.error);
                            }
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        m.name,
                                        style: textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        'ø ${m.average.toStringAsFixed(1)} / ${m.goal.toStringAsFixed(0)} ${m.unit} (${m.percent}%)',
                                        style: textTheme.bodySmall?.copyWith(
                                          color: statusColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: LinearProgressIndicator(
                                      value: m.ratio.clamp(0.0, 1.0),
                                      minHeight: 7,
                                      color: statusColor,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricPill extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color color;

  const _MetricPill({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall,
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(unit, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}
