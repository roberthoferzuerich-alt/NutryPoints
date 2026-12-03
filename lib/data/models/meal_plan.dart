import 'models.dart';

/// A planned meal assigned to a weekday (1 = Monday .. 7 = Sunday) and meal type.
class PlannedMeal {
  final String id;
  final int weekday; // 1..7
  final MealType mealType;
  final String title;
  final double calories;
  final List<String> ingredients;

  const PlannedMeal({
    required this.id,
    required this.weekday,
    required this.mealType,
    required this.title,
    required this.calories,
    required this.ingredients,
  });

  static const List<String> weekdayLabels = [
    'Montag',
    'Dienstag',
    'Mittwoch',
    'Donnerstag',
    'Freitag',
    'Samstag',
    'Sonntag',
  ];

  String get weekdayLabel =>
      weekday >= 1 && weekday <= 7 ? weekdayLabels[weekday - 1] : 'Montag';

  Map<String, dynamic> toJson() => {
    'id': id,
    'weekday': weekday,
    'mealType': mealType.name,
    'title': title,
    'calories': calories,
    'ingredients': ingredients,
  };

  factory PlannedMeal.fromJson(Map<String, dynamic> json) {
    final typeName = json['mealType'] as String? ?? 'lunch';
    final mealType = MealType.values.firstWhere(
      (m) => m.name == typeName,
      orElse: () => MealType.lunch,
    );
    return PlannedMeal(
      id: json['id'] as String,
      weekday: (json['weekday'] as num?)?.toInt() ?? 1,
      mealType: mealType,
      title: json['title'] as String? ?? '',
      calories: (json['calories'] as num?)?.toDouble() ?? 0.0,
      ingredients: (json['ingredients'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

/// An item in the categorized shopping list.
class ShoppingItem {
  final String id;
  final String name;
  final String category;
  final bool isChecked;

  const ShoppingItem({
    required this.id,
    required this.name,
    required this.category,
    this.isChecked = false,
  });

  ShoppingItem copyWith({bool? isChecked, String? name, String? category}) {
    return ShoppingItem(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      isChecked: isChecked ?? this.isChecked,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'isChecked': isChecked,
  };

  factory ShoppingItem.fromJson(Map<String, dynamic> json) {
    return ShoppingItem(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? 'Sonstiges',
      isChecked: json['isChecked'] as bool? ?? false,
    );
  }
}
