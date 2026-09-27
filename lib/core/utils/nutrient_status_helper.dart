import 'package:flutter/material.dart';

enum NutrientGoalType {
  minimumTarget, // Want to reach or exceed (e.g., Protein, Fiber, Vitamins, Calcium, Water)
  maximumLimit,  // Want to stay under (e.g., Sugar, Saturated Fat, Sodium, Salt, Trans Fat, Alcohol)
  balancedRange, // Want to stay in a balanced range (e.g., Calories, Carbs, Fat)
}

enum NutrientStatusLevel {
  deficit,   // Too low for minimum target
  optimal,   // Target reached or within safe limits
  warning,   // Nearing upper limit
  exceeded,  // Over maximum limit
}

class NutrientEvaluation {
  final NutrientGoalType goalType;
  final NutrientStatusLevel statusLevel;
  final Color color;
  final Color backgroundColor;
  final String statusLabel;
  final String detailMessage;
  final double percentage; // 0.0 to 1.0 (or > 1.0)
  final IconData statusIcon;

  const NutrientEvaluation({
    required this.goalType,
    required this.statusLevel,
    required this.color,
    required this.backgroundColor,
    required this.statusLabel,
    required this.detailMessage,
    required this.percentage,
    required this.statusIcon,
  });
}

class NutrientStatusHelper {
  // Nutrient Key mapping to Goal Types
  static const Set<String> _maxLimitKeys = {
    'sugarGoal',
    'addedSugarGoal',
    'saturatedFatGoal',
    'transFatGoal',
    'sodiumGoal',
    'saltGoal',
    'cholesterolGoal',
    'alcoholGoal',
  };

  static const Set<String> _balancedKeys = {
    'calorieGoal',
    'carbsGoal',
    'fatGoal',
  };

  static NutrientGoalType getGoalType(String nutrientKey) {
    if (_maxLimitKeys.contains(nutrientKey)) {
      return NutrientGoalType.maximumLimit;
    } else if (_balancedKeys.contains(nutrientKey)) {
      return NutrientGoalType.balancedRange;
    }
    return NutrientGoalType.minimumTarget;
  }

  static NutrientEvaluation evaluate({
    required String nutrientKey,
    required double consumed,
    required double goal,
    required String unit,
  }) {
    final goalType = getGoalType(nutrientKey);
    final safeGoal = goal <= 0 ? 1.0 : goal;
    final percentage = (consumed / safeGoal).clamp(0.0, 5.0);

    if (goalType == NutrientGoalType.minimumTarget) {
      if (percentage >= 1.0) {
        return NutrientEvaluation(
          goalType: goalType,
          statusLevel: NutrientStatusLevel.optimal,
          color: const Color(0xFF2E7D32), // Vibrant Dark Green
          backgroundColor: const Color(0xFFE8F5E9),
          statusLabel: 'Ziel erreicht',
          detailMessage: 'Mindestbedarf voll abgedeckt ✔️',
          percentage: percentage,
          statusIcon: Icons.check_circle_rounded,
        );
      } else if (percentage >= 0.70) {
        final diff = (goal - consumed);
        final formattedDiff = diff == diff.roundToDouble() ? diff.toInt() : diff.toStringAsFixed(1);
        return NutrientEvaluation(
          goalType: goalType,
          statusLevel: NutrientStatusLevel.warning,
          color: const Color(0xFFF57C00), // Soft Amber
          backgroundColor: const Color(0xFFFFF3E0),
          statusLabel: 'Geringes Defizit',
          detailMessage: 'Noch $formattedDiff $unit fehlen',
          percentage: percentage,
          statusIcon: Icons.hourglass_bottom_rounded,
        );
      } else {
        final diff = (goal - consumed);
        final formattedDiff = diff == diff.roundToDouble() ? diff.toInt() : diff.toStringAsFixed(1);
        return NutrientEvaluation(
          goalType: goalType,
          statusLevel: NutrientStatusLevel.deficit,
          color: const Color(0xFFE53935), // Warning Red/Coral
          backgroundColor: const Color(0xFFFFEBEE),
          statusLabel: 'Zu wenig (Defizit)',
          detailMessage: 'Starkes Defizit: Noch $formattedDiff $unit fehlen!',
          percentage: percentage,
          statusIcon: Icons.warning_amber_rounded,
        );
      }
    } else if (goalType == NutrientGoalType.maximumLimit) {
      if (percentage <= 0.85) {
        return NutrientEvaluation(
          goalType: goalType,
          statusLevel: NutrientStatusLevel.optimal,
          color: const Color(0xFF2E7D32), // Green
          backgroundColor: const Color(0xFFE8F5E9),
          statusLabel: 'Im grünen Bereich',
          detailMessage: 'Gut unter der Obergrenze 👍',
          percentage: percentage,
          statusIcon: Icons.shield_rounded,
        );
      } else if (percentage <= 1.0) {
        final diff = (goal - consumed);
        final formattedDiff = diff == diff.roundToDouble() ? diff.toInt() : diff.toStringAsFixed(1);
        return NutrientEvaluation(
          goalType: goalType,
          statusLevel: NutrientStatusLevel.warning,
          color: const Color(0xFFF57C00), // Amber
          backgroundColor: const Color(0xFFFFF3E0),
          statusLabel: 'Nahe Obergrenze',
          detailMessage: 'Nur noch $formattedDiff $unit Puffer',
          percentage: percentage,
          statusIcon: Icons.info_outline_rounded,
        );
      } else {
        final diff = (consumed - goal);
        final formattedDiff = diff == diff.roundToDouble() ? diff.toInt() : diff.toStringAsFixed(1);
        return NutrientEvaluation(
          goalType: goalType,
          statusLevel: NutrientStatusLevel.exceeded,
          color: const Color(0xFFE53935), // Red
          backgroundColor: const Color(0xFFFFEBEE),
          statusLabel: 'Obergrenze überschritten',
          detailMessage: 'Um $formattedDiff $unit über dem Limit! ⚠️',
          percentage: percentage,
          statusIcon: Icons.error_outline_rounded,
        );
      }
    } else {
      // Balanced range (Calories, Carbs, Fat)
      if (percentage >= 0.85 && percentage <= 1.10) {
        return NutrientEvaluation(
          goalType: goalType,
          statusLevel: NutrientStatusLevel.optimal,
          color: const Color(0xFF2E7D32),
          backgroundColor: const Color(0xFFE8F5E9),
          statusLabel: 'Perfekt im Ziel',
          detailMessage: 'Ausgewogener Bereich ✔️',
          percentage: percentage,
          statusIcon: Icons.task_alt_rounded,
        );
      } else if (percentage < 0.85) {
        return NutrientEvaluation(
          goalType: goalType,
          statusLevel: NutrientStatusLevel.deficit,
          color: const Color(0xFF1E88E5), // Blue / Soft Deficit
          backgroundColor: const Color(0xFFE3F2FD),
          statusLabel: 'Unter Zielwert',
          detailMessage: 'Noch etwas Spielraum vorhanden',
          percentage: percentage,
          statusIcon: Icons.trending_up_rounded,
        );
      } else {
        final diff = (consumed - goal);
        final formattedDiff = diff == diff.roundToDouble() ? diff.toInt() : diff.toStringAsFixed(1);
        return NutrientEvaluation(
          goalType: goalType,
          statusLevel: NutrientStatusLevel.exceeded,
          color: const Color(0xFFE53935),
          backgroundColor: const Color(0xFFFFEBEE),
          statusLabel: 'Ziel überschritten',
          detailMessage: 'Um $formattedDiff $unit über Ziel',
          percentage: percentage,
          statusIcon: Icons.trending_down_rounded,
        );
      }
    }
  }
}
