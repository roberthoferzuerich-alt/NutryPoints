import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/models.dart';
import '../../state/journal_provider.dart';

class NutrientMealBreakdownScreen extends StatelessWidget {
  final String nutrientName;
  final String unit;
  final double goal;
  final double Function(Meal meal) getNutrient;
  final Color primaryColor;

  const NutrientMealBreakdownScreen({
    super.key,
    required this.nutrientName,
    required this.unit,
    required this.goal,
    required this.getNutrient,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    final journal = context.watch<JournalProvider>();

    final mealBreakfast = journal.getMeal(MealType.breakfast);
    final mealLunch = journal.getMeal(MealType.lunch);
    final mealDinner = journal.getMeal(MealType.dinner);
    final mealSnacks = journal.getMeal(MealType.snack);

    final valBreakfast = getNutrient(mealBreakfast);
    final valLunch = getNutrient(mealLunch);
    final valDinner = getNutrient(mealDinner);
    final valSnacks = getNutrient(mealSnacks);

    final total = valBreakfast + valLunch + valDinner + valSnacks;
    final remaining = (goal - total).clamp(0.0, double.infinity);

    // Colors matching the screenshot design style
    final colorBreakfast = const Color(0xFF0D25B9); // Dark blue
    final colorLunch = const Color(0xFF161E2E); // Dark navy/black
    final colorDinner = const Color(0xFF0369A1); // Medium blue
    final colorSnacks = const Color(0xFF38BDF8); // Light blue

    final List<PieChartSectionData> sections = [];

    if (total > 0) {
      if (valBreakfast > 0) {
        sections.add(_buildSection(valBreakfast, total, colorBreakfast));
      }
      if (valLunch > 0) {
        sections.add(_buildSection(valLunch, total, colorLunch));
      }
      if (valDinner > 0) {
        sections.add(_buildSection(valDinner, total, colorDinner));
      }
      if (valSnacks > 0) {
        sections.add(_buildSection(valSnacks, total, colorSnacks));
      }
    } else {
      // Empty state chart
      sections.add(
        PieChartSectionData(
          value: 1,
          color: const Color(0xFFE2E8F0),
          title: '',
          radius: 100,
        ),
      );
    }

    String fmt(double val) => val == val.roundToDouble()
        ? val.toInt().toString()
        : val.toStringAsFixed(1);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          children: [
            // Chart Area
            SizedBox(
              height: 220,
              child: PieChart(
                PieChartData(
                  sections: sections,
                  centerSpaceRadius: 0, // Solid pie chart
                  sectionsSpace: 0,
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
            const SizedBox(height: 40),

            // Legend Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 3,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _LegendItem(
                  color: colorBreakfast,
                  title: 'Frühstück',
                  pct: total > 0 ? (valBreakfast / total * 100).round() : 0,
                  val: fmt(valBreakfast),
                  unit: unit,
                ),
                _LegendItem(
                  color: colorLunch,
                  title: 'Mittagessen',
                  pct: total > 0 ? (valLunch / total * 100).round() : 0,
                  val: fmt(valLunch),
                  unit: unit,
                ),
                _LegendItem(
                  color: colorDinner,
                  title: 'Abendessen',
                  pct: total > 0 ? (valDinner / total * 100).round() : 0,
                  val: fmt(valDinner),
                  unit: unit,
                ),
                _LegendItem(
                  color: colorSnacks,
                  title: 'Snacks',
                  pct: total > 0 ? (valSnacks / total * 100).round() : 0,
                  val: fmt(valSnacks),
                  unit: unit,
                ),
              ],
            ),
            const SizedBox(height: 32),
            const Divider(color: AppColors.cardBorder, height: 1),

            // Summary List
            _SummaryRow(
              label: '$nutrientName gesamt ($unit)',
              value: fmt(total),
            ),
            const Divider(color: AppColors.cardBorder, height: 1),
            _SummaryRow(
              label: 'Ziel',
              value: fmt(goal),
              valueColor: const Color(0xFF0284C7),
            ),
            const Divider(color: AppColors.cardBorder, height: 1),
            _SummaryRow(label: 'Noch übrig', value: fmt(remaining)),
            const Divider(color: AppColors.cardBorder, height: 1),
          ],
        ),
      ),
    );
  }

  PieChartSectionData _buildSection(double value, double total, Color color) {
    final pct = (value / total * 100).round();
    return PieChartSectionData(
      value: value,
      color: color,
      title: '$pct%',
      radius: 100,
      titleStyle: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String title;
  final int pct;
  final String val;
  final String unit;

  const _LegendItem({
    required this.color,
    required this.title,
    required this.pct,
    required this.val,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 18,
          height: 18,
          margin: const EdgeInsets.only(top: 2),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$pct % ($val $unit)',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
