import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static DateFormat get _dayOfWeekFormat => DateFormat('EEEE', 'de_DE');
  static DateFormat get _shortDateFormat => DateFormat('dd.MM.', 'de_DE');

  static String formatCalories(num value) {
    try {
      return NumberFormat('#,##0', 'de_CH').format(value.round());
    } catch (_) {
      return value.round().toString();
    }
  }

  static String formatNumber(num value) {
    try {
      return NumberFormat('#,##0', 'de_CH').format(value.round());
    } catch (_) {
      return value.round().toString();
    }
  }

  static String formatGram(num value) {
    return '${value.toStringAsFixed(value % 1 == 0 ? 0 : 1)} g';
  }

  static String formatLiters(double liters) {
    return '${liters.toStringAsFixed(2)} l';
  }

  static String formatWeight(double kg) {
    return '${kg.toStringAsFixed(1)} kg';
  }

  static String formatDateFull(DateTime date) {
    final now = DateTime.now();
    final dayStr = '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.';

    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return 'Heute, $dayStr';
    }
    final yesterday = now.subtract(const Duration(days: 1));
    if (date.year == yesterday.year && date.month == yesterday.month && date.day == yesterday.day) {
      return 'Gestern, $dayStr';
    }

    try {
      return '${_dayOfWeekFormat.format(date)}, ${_shortDateFormat.format(date)}';
    } catch (_) {
      const days = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
      final dayName = days[date.weekday - 1];
      return '$dayName, $dayStr';
    }
  }
}
