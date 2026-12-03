import 'package:intl/intl.dart';
import '../models/models.dart';
import 'local_storage_service.dart';

class DailyTrendPoint {
  final DateTime date;
  final double calories;
  final double carbs;
  final double protein;
  final double fat;
  final double fiber;

  const DailyTrendPoint({
    required this.date,
    required this.calories,
    required this.carbs,
    required this.protein,
    required this.fat,
    required this.fiber,
  });

  bool get hasData => calories > 0 || carbs > 0 || protein > 0 || fat > 0;
}

class MicronutrientAverage {
  final String name;
  final String unit;
  final double average;
  final double goal;
  final bool isUpperLimit;

  const MicronutrientAverage({
    required this.name,
    required this.unit,
    required this.average,
    required this.goal,
    this.isUpperLimit = false,
  });

  double get ratio => goal > 0 ? (average / goal) : 0.0;
  int get percent => (ratio * 100).round();
}

class NutritionTrendReport {
  final int days;
  final int trackedDaysCount;
  final List<DailyTrendPoint> dailyPoints;
  final double avgCalories;
  final double avgCarbs;
  final double avgProtein;
  final double avgFat;
  final double avgFiber;
  final List<MicronutrientAverage> micronutrients;

  const NutritionTrendReport({
    required this.days,
    required this.trackedDaysCount,
    required this.dailyPoints,
    required this.avgCalories,
    required this.avgCarbs,
    required this.avgProtein,
    required this.avgFat,
    required this.avgFiber,
    required this.micronutrients,
  });
}

/// Aggregates multi-day journal data (7 or 30 days) for trend charts & averages.
class NutritionTrendsService {
  final LocalStorageService _storage;

  NutritionTrendsService({LocalStorageService? storage})
    : _storage = storage ?? LocalStorageService();

  Future<NutritionTrendReport> buildReport({
    required int days,
    required NutritionGoals goals,
    DateTime? endDate,
  }) async {
    final anchor = endDate ?? DateTime.now();
    final keyFormatter = DateFormat('yyyy-MM-dd');

    final List<DailyTrendPoint> points = [];
    double sumCal = 0, sumCarbs = 0, sumProt = 0, sumFat = 0, sumFiber = 0;
    double sumVitC = 0, sumVitD = 0, sumIron = 0, sumCalcium = 0;
    double sumMagnesium = 0, sumZinc = 0, sumPotassium = 0, sumSalt = 0;
    int trackedDays = 0;

    for (int i = days - 1; i >= 0; i--) {
      final day = DateTime(anchor.year, anchor.month, anchor.day)
          .subtract(Duration(days: i));
      final dateKey = keyFormatter.format(day);
      final entries = await _storage.getJournalEntries(dateKey);

      double dCal = 0, dCarbs = 0, dProt = 0, dFat = 0, dFiber = 0;
      for (final e in entries) {
        final f = e.foodItem;
        final factor = f.servingSize > 0 ? e.amount / f.servingSize : 1.0;
        dCal += f.calories * factor;
        dCarbs += f.carbs * factor;
        dProt += f.protein * factor;
        dFat += f.fat * factor;
        dFiber += f.fiber * factor;

        sumVitC += f.vitaminC * factor;
        sumVitD += f.vitaminD * factor;
        sumIron += f.iron * factor;
        sumCalcium += f.calcium * factor;
        sumMagnesium += f.magnesium * factor;
        sumZinc += f.zinc * factor;
        sumPotassium += f.potassium * factor;
        sumSalt += f.salt * factor;
      }

      final pt = DailyTrendPoint(
        date: day,
        calories: dCal,
        carbs: dCarbs,
        protein: dProt,
        fat: dFat,
        fiber: dFiber,
      );
      points.add(pt);

      if (pt.hasData) {
        trackedDays++;
        sumCal += dCal;
        sumCarbs += dCarbs;
        sumProt += dProt;
        sumFat += dFat;
        sumFiber += dFiber;
      }
    }

    final divisor = trackedDays > 0 ? trackedDays : 1;

    final micros = [
      MicronutrientAverage(
        name: 'Vitamin C',
        unit: 'mg',
        average: sumVitC / divisor,
        goal: goals.vitaminCGoal,
      ),
      MicronutrientAverage(
        name: 'Vitamin D',
        unit: 'µg',
        average: sumVitD / divisor,
        goal: goals.vitaminDGoal,
      ),
      MicronutrientAverage(
        name: 'Eisen',
        unit: 'mg',
        average: sumIron / divisor,
        goal: goals.ironGoal,
      ),
      MicronutrientAverage(
        name: 'Kalzium',
        unit: 'mg',
        average: sumCalcium / divisor,
        goal: goals.calciumGoal,
      ),
      MicronutrientAverage(
        name: 'Magnesium',
        unit: 'mg',
        average: sumMagnesium / divisor,
        goal: goals.magnesiumGoal,
      ),
      MicronutrientAverage(
        name: 'Zink',
        unit: 'mg',
        average: sumZinc / divisor,
        goal: goals.zincGoal,
      ),
      MicronutrientAverage(
        name: 'Kalium',
        unit: 'mg',
        average: sumPotassium / divisor,
        goal: goals.potassiumGoal,
      ),
      MicronutrientAverage(
        name: 'Salz',
        unit: 'g',
        average: sumSalt / divisor,
        goal: goals.saltGoal,
        isUpperLimit: true,
      ),
    ];

    return NutritionTrendReport(
      days: days,
      trackedDaysCount: trackedDays,
      dailyPoints: points,
      avgCalories: sumCal / divisor,
      avgCarbs: sumCarbs / divisor,
      avgProtein: sumProt / divisor,
      avgFat: sumFat / divisor,
      avgFiber: sumFiber / divisor,
      micronutrients: micros,
    );
  }
}
