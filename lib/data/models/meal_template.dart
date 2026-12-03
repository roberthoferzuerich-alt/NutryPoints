import 'models.dart';

/// A single food item and amount inside a reusable meal template.
class MealTemplateItem {
  final FoodItem foodItem;
  final double amount;

  const MealTemplateItem({required this.foodItem, required this.amount});

  double get factor =>
      foodItem.servingSize > 0 ? amount / foodItem.servingSize : 1.0;

  double get calories => foodItem.calories * factor;
  double get protein => foodItem.protein * factor;
  double get carbs => foodItem.carbs * factor;
  double get fat => foodItem.fat * factor;

  Map<String, dynamic> toJson() => {
    'foodItem': foodItem.toJson(),
    'amount': amount,
  };

  factory MealTemplateItem.fromJson(Map<String, dynamic> json) {
    return MealTemplateItem(
      foodItem: FoodItem.fromJson(json['foodItem'] as Map<String, dynamic>),
      amount: (json['amount'] as num).toDouble(),
    );
  }
}

/// Reusable meal template combining multiple foods for 1-tap logging.
class MealTemplate {
  final String id;
  final String name;
  final MealType defaultMealType;
  final List<MealTemplateItem> items;
  final DateTime createdAt;

  const MealTemplate({
    required this.id,
    required this.name,
    required this.defaultMealType,
    required this.items,
    required this.createdAt,
  });

  double get totalCalories =>
      items.fold(0.0, (sum, item) => sum + item.calories);
  double get totalProtein => items.fold(0.0, (sum, item) => sum + item.protein);
  double get totalCarbs => items.fold(0.0, (sum, item) => sum + item.carbs);
  double get totalFat => items.fold(0.0, (sum, item) => sum + item.fat);

  MealTemplate copyWith({
    String? name,
    MealType? defaultMealType,
    List<MealTemplateItem>? items,
  }) {
    return MealTemplate(
      id: id,
      name: name ?? this.name,
      defaultMealType: defaultMealType ?? this.defaultMealType,
      items: items ?? this.items,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'defaultMealType': defaultMealType.name,
    'items': items.map((e) => e.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory MealTemplate.fromJson(Map<String, dynamic> json) {
    final mealTypeName = json['defaultMealType'] as String? ?? 'breakfast';
    final mealType = MealType.values.firstWhere(
      (m) => m.name == mealTypeName,
      orElse: () => MealType.breakfast,
    );
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return MealTemplate(
      id: json['id'] as String,
      name: json['name'] as String,
      defaultMealType: mealType,
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(MealTemplateItem.fromJson)
          .toList(),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
