enum MealType {
  breakfast('Frühstück'),
  lunch('Mittagessen'),
  dinner('Abendessen'),
  snack('Snacks');

  final String label;
  const MealType(this.label);
}

class NutritionGoals {
  final int calorieGoal;
  final double proteinGoal;
  final double carbsGoal;
  final double fatGoal;
  final double fiberGoal;
  final double waterGoalLiters;
  final double targetWeightKg;

  // Additional detail macros & fats
  final double sugarGoal;
  final double addedSugarGoal;
  final double saturatedFatGoal;
  final double monounsaturatedFatGoal;
  final double polyunsaturatedFatGoal;
  final double transFatGoal;
  final double sodiumGoal;
  final double saltGoal;
  final double cholesterolGoal;

  // Minerals & Trace elements
  final double potassiumGoal;
  final double calciumGoal;
  final double ironGoal;
  final double magnesiumGoal;
  final double zincGoal;
  final double copperGoal;
  final double manganeseGoal;
  final double iodineGoal;
  final double seleniumGoal;
  final double phosphorusGoal;
  final double chlorideGoal;

  // Vitamins
  final double vitaminAGoal;
  final double vitaminB1Goal;
  final double vitaminB2Goal;
  final double vitaminB3Goal;
  final double vitaminB5Goal;
  final double vitaminB6Goal;
  final double vitaminB7Goal;
  final double vitaminB9Goal;
  final double vitaminB12Goal;
  final double vitaminCGoal;
  final double vitaminDGoal;
  final double vitaminEGoal;
  final double vitaminKGoal;

  // Misc
  final double alcoholGoal;

  const NutritionGoals({
    this.calorieGoal = 1950,
    this.proteinGoal = 95.0,
    this.carbsGoal = 220.0,
    this.fatGoal = 65.0,
    this.fiberGoal = 30.0,
    this.waterGoalLiters = 2.2,
    this.targetWeightKg = 83.0,
    this.sugarGoal = 45.0,
    this.addedSugarGoal = 20.0,
    this.saturatedFatGoal = 20.0,
    this.monounsaturatedFatGoal = 30.0,
    this.polyunsaturatedFatGoal = 15.0,
    this.transFatGoal = 2.0,
    this.sodiumGoal = 2000.0,
    this.saltGoal = 5.0,
    this.cholesterolGoal = 300.0,
    this.potassiumGoal = 4000.0,
    this.calciumGoal = 1000.0,
    this.ironGoal = 12.0,
    this.magnesiumGoal = 350.0,
    this.zincGoal = 12.0,
    this.copperGoal = 1.2,
    this.manganeseGoal = 3.0,
    this.iodineGoal = 150.0,
    this.seleniumGoal = 70.0,
    this.phosphorusGoal = 700.0,
    this.chlorideGoal = 2300.0,
    this.vitaminAGoal = 850.0,
    this.vitaminB1Goal = 1.3,
    this.vitaminB2Goal = 1.5,
    this.vitaminB3Goal = 16.0,
    this.vitaminB5Goal = 6.0,
    this.vitaminB6Goal = 1.6,
    this.vitaminB7Goal = 50.0,
    this.vitaminB9Goal = 300.0,
    this.vitaminB12Goal = 4.0,
    this.vitaminCGoal = 110.0,
    this.vitaminDGoal = 20.0,
    this.vitaminEGoal = 14.0,
    this.vitaminKGoal = 80.0,
    this.alcoholGoal = 0.0,
  });

  NutritionGoals copyWith({
    int? calorieGoal,
    double? proteinGoal,
    double? carbsGoal,
    double? fatGoal,
    double? fiberGoal,
    double? waterGoalLiters,
    double? targetWeightKg,
    double? sugarGoal,
    double? addedSugarGoal,
    double? saturatedFatGoal,
    double? monounsaturatedFatGoal,
    double? polyunsaturatedFatGoal,
    double? transFatGoal,
    double? sodiumGoal,
    double? saltGoal,
    double? cholesterolGoal,
    double? potassiumGoal,
    double? calciumGoal,
    double? ironGoal,
    double? magnesiumGoal,
    double? zincGoal,
    double? copperGoal,
    double? manganeseGoal,
    double? iodineGoal,
    double? seleniumGoal,
    double? phosphorusGoal,
    double? chlorideGoal,
    double? vitaminAGoal,
    double? vitaminB1Goal,
    double? vitaminB2Goal,
    double? vitaminB3Goal,
    double? vitaminB5Goal,
    double? vitaminB6Goal,
    double? vitaminB7Goal,
    double? vitaminB9Goal,
    double? vitaminB12Goal,
    double? vitaminCGoal,
    double? vitaminDGoal,
    double? vitaminEGoal,
    double? vitaminKGoal,
    double? alcoholGoal,
  }) {
    return NutritionGoals(
      calorieGoal: calorieGoal ?? this.calorieGoal,
      proteinGoal: proteinGoal ?? this.proteinGoal,
      carbsGoal: carbsGoal ?? this.carbsGoal,
      fatGoal: fatGoal ?? this.fatGoal,
      fiberGoal: fiberGoal ?? this.fiberGoal,
      waterGoalLiters: waterGoalLiters ?? this.waterGoalLiters,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      sugarGoal: sugarGoal ?? this.sugarGoal,
      addedSugarGoal: addedSugarGoal ?? this.addedSugarGoal,
      saturatedFatGoal: saturatedFatGoal ?? this.saturatedFatGoal,
      monounsaturatedFatGoal: monounsaturatedFatGoal ?? this.monounsaturatedFatGoal,
      polyunsaturatedFatGoal: polyunsaturatedFatGoal ?? this.polyunsaturatedFatGoal,
      transFatGoal: transFatGoal ?? this.transFatGoal,
      sodiumGoal: sodiumGoal ?? this.sodiumGoal,
      saltGoal: saltGoal ?? this.saltGoal,
      cholesterolGoal: cholesterolGoal ?? this.cholesterolGoal,
      potassiumGoal: potassiumGoal ?? this.potassiumGoal,
      calciumGoal: calciumGoal ?? this.calciumGoal,
      ironGoal: ironGoal ?? this.ironGoal,
      magnesiumGoal: magnesiumGoal ?? this.magnesiumGoal,
      zincGoal: zincGoal ?? this.zincGoal,
      copperGoal: copperGoal ?? this.copperGoal,
      manganeseGoal: manganeseGoal ?? this.manganeseGoal,
      iodineGoal: iodineGoal ?? this.iodineGoal,
      seleniumGoal: seleniumGoal ?? this.seleniumGoal,
      phosphorusGoal: phosphorusGoal ?? this.phosphorusGoal,
      chlorideGoal: chlorideGoal ?? this.chlorideGoal,
      vitaminAGoal: vitaminAGoal ?? this.vitaminAGoal,
      vitaminB1Goal: vitaminB1Goal ?? this.vitaminB1Goal,
      vitaminB2Goal: vitaminB2Goal ?? this.vitaminB2Goal,
      vitaminB3Goal: vitaminB3Goal ?? this.vitaminB3Goal,
      vitaminB5Goal: vitaminB5Goal ?? this.vitaminB5Goal,
      vitaminB6Goal: vitaminB6Goal ?? this.vitaminB6Goal,
      vitaminB7Goal: vitaminB7Goal ?? this.vitaminB7Goal,
      vitaminB9Goal: vitaminB9Goal ?? this.vitaminB9Goal,
      vitaminB12Goal: vitaminB12Goal ?? this.vitaminB12Goal,
      vitaminCGoal: vitaminCGoal ?? this.vitaminCGoal,
      vitaminDGoal: vitaminDGoal ?? this.vitaminDGoal,
      vitaminEGoal: vitaminEGoal ?? this.vitaminEGoal,
      vitaminKGoal: vitaminKGoal ?? this.vitaminKGoal,
      alcoholGoal: alcoholGoal ?? this.alcoholGoal,
    );
  }

  Map<String, dynamic> toJson() => {
    'calorieGoal': calorieGoal,
    'proteinGoal': proteinGoal,
    'carbsGoal': carbsGoal,
    'fatGoal': fatGoal,
    'fiberGoal': fiberGoal,
    'waterGoalLiters': waterGoalLiters,
    'targetWeightKg': targetWeightKg,
    'sugarGoal': sugarGoal,
    'addedSugarGoal': addedSugarGoal,
    'saturatedFatGoal': saturatedFatGoal,
    'monounsaturatedFatGoal': monounsaturatedFatGoal,
    'polyunsaturatedFatGoal': polyunsaturatedFatGoal,
    'transFatGoal': transFatGoal,
    'sodiumGoal': sodiumGoal,
    'saltGoal': saltGoal,
    'cholesterolGoal': cholesterolGoal,
    'potassiumGoal': potassiumGoal,
    'calciumGoal': calciumGoal,
    'ironGoal': ironGoal,
    'magnesiumGoal': magnesiumGoal,
    'zincGoal': zincGoal,
    'copperGoal': copperGoal,
    'manganeseGoal': manganeseGoal,
    'iodineGoal': iodineGoal,
    'seleniumGoal': seleniumGoal,
    'phosphorusGoal': phosphorusGoal,
    'chlorideGoal': chlorideGoal,
    'vitaminAGoal': vitaminAGoal,
    'vitaminB1Goal': vitaminB1Goal,
    'vitaminB2Goal': vitaminB2Goal,
    'vitaminB3Goal': vitaminB3Goal,
    'vitaminB5Goal': vitaminB5Goal,
    'vitaminB6Goal': vitaminB6Goal,
    'vitaminB7Goal': vitaminB7Goal,
    'vitaminB9Goal': vitaminB9Goal,
    'vitaminB12Goal': vitaminB12Goal,
    'vitaminCGoal': vitaminCGoal,
    'vitaminDGoal': vitaminDGoal,
    'vitaminEGoal': vitaminEGoal,
    'vitaminKGoal': vitaminKGoal,
    'alcoholGoal': alcoholGoal,
  };

  factory NutritionGoals.fromJson(Map<String, dynamic> json) => NutritionGoals(
    calorieGoal: (json['calorieGoal'] as num?)?.toInt() ?? 1950,
    proteinGoal: (json['proteinGoal'] as num?)?.toDouble() ?? 95.0,
    carbsGoal: (json['carbsGoal'] as num?)?.toDouble() ?? 220.0,
    fatGoal: (json['fatGoal'] as num?)?.toDouble() ?? 65.0,
    fiberGoal: (json['fiberGoal'] as num?)?.toDouble() ?? 30.0,
    waterGoalLiters: (json['waterGoalLiters'] as num?)?.toDouble() ?? 2.2,
    targetWeightKg: (json['targetWeightKg'] as num?)?.toDouble() ?? 83.0,
    sugarGoal: (json['sugarGoal'] as num?)?.toDouble() ?? 45.0,
    addedSugarGoal: (json['addedSugarGoal'] as num?)?.toDouble() ?? 20.0,
    saturatedFatGoal: (json['saturatedFatGoal'] as num?)?.toDouble() ?? 20.0,
    monounsaturatedFatGoal: (json['monounsaturatedFatGoal'] as num?)?.toDouble() ?? 30.0,
    polyunsaturatedFatGoal: (json['polyunsaturatedFatGoal'] as num?)?.toDouble() ?? 15.0,
    transFatGoal: (json['transFatGoal'] as num?)?.toDouble() ?? 2.0,
    sodiumGoal: (json['sodiumGoal'] as num?)?.toDouble() ?? 2000.0,
    saltGoal: (json['saltGoal'] as num?)?.toDouble() ?? 5.0,
    cholesterolGoal: (json['cholesterolGoal'] as num?)?.toDouble() ?? 300.0,
    potassiumGoal: (json['potassiumGoal'] as num?)?.toDouble() ?? 4000.0,
    calciumGoal: (json['calciumGoal'] as num?)?.toDouble() ?? 1000.0,
    ironGoal: (json['ironGoal'] as num?)?.toDouble() ?? 12.0,
    magnesiumGoal: (json['magnesiumGoal'] as num?)?.toDouble() ?? 350.0,
    zincGoal: (json['zincGoal'] as num?)?.toDouble() ?? 12.0,
    copperGoal: (json['copperGoal'] as num?)?.toDouble() ?? 1.2,
    manganeseGoal: (json['manganeseGoal'] as num?)?.toDouble() ?? 3.0,
    iodineGoal: (json['iodineGoal'] as num?)?.toDouble() ?? 150.0,
    seleniumGoal: (json['seleniumGoal'] as num?)?.toDouble() ?? 70.0,
    phosphorusGoal: (json['phosphorusGoal'] as num?)?.toDouble() ?? 700.0,
    chlorideGoal: (json['chlorideGoal'] as num?)?.toDouble() ?? 2300.0,
    vitaminAGoal: (json['vitaminAGoal'] as num?)?.toDouble() ?? 850.0,
    vitaminB1Goal: (json['vitaminB1Goal'] as num?)?.toDouble() ?? 1.3,
    vitaminB2Goal: (json['vitaminB2Goal'] as num?)?.toDouble() ?? 1.5,
    vitaminB3Goal: (json['vitaminB3Goal'] as num?)?.toDouble() ?? 16.0,
    vitaminB5Goal: (json['vitaminB5Goal'] as num?)?.toDouble() ?? 6.0,
    vitaminB6Goal: (json['vitaminB6Goal'] as num?)?.toDouble() ?? 1.6,
    vitaminB7Goal: (json['vitaminB7Goal'] as num?)?.toDouble() ?? 50.0,
    vitaminB9Goal: (json['vitaminB9Goal'] as num?)?.toDouble() ?? 300.0,
    vitaminB12Goal: (json['vitaminB12Goal'] as num?)?.toDouble() ?? 4.0,
    vitaminCGoal: (json['vitaminCGoal'] as num?)?.toDouble() ?? 110.0,
    vitaminDGoal: (json['vitaminDGoal'] as num?)?.toDouble() ?? 20.0,
    vitaminEGoal: (json['vitaminEGoal'] as num?)?.toDouble() ?? 14.0,
    vitaminKGoal: (json['vitaminKGoal'] as num?)?.toDouble() ?? 80.0,
    alcoholGoal: (json['alcoholGoal'] as num?)?.toDouble() ?? 0.0,
  );
}

class UserProfile {
  final String id;
  final String name;
  final String? email;
  final bool isGuest;
  final String unitSystem; // 'metric' or 'imperial'
  final String? primaryGoal;
  final NutritionGoals goals;

  const UserProfile({
    required this.id,
    this.name = 'Nutzer',
    this.email,
    this.isGuest = true,
    this.unitSystem = 'metric',
    this.primaryGoal,
    this.goals = const NutritionGoals(),
  });

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    bool? isGuest,
    String? unitSystem,
    String? primaryGoal,
    NutritionGoals? goals,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      isGuest: isGuest ?? this.isGuest,
      unitSystem: unitSystem ?? this.unitSystem,
      primaryGoal: primaryGoal ?? this.primaryGoal,
      goals: goals ?? this.goals,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'isGuest': isGuest,
    'unitSystem': unitSystem,
    'primaryGoal': primaryGoal,
    'goals': goals.toJson(),
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id: json['id'] as String? ?? 'user_1',
    name: json['name'] as String? ?? 'Nutzer',
    email: json['email'] as String?,
    isGuest: json['isGuest'] as bool? ?? true,
    unitSystem: json['unitSystem'] as String? ?? 'metric',
    primaryGoal: json['primaryGoal'] as String?,
    goals: json['goals'] != null ? NutritionGoals.fromJson(json['goals'] as Map<String, dynamic>) : const NutritionGoals(),
  );
}

class FoodItem {
  final String id;
  final String name;
  final String? brand;
  final String? barcode;
  final double servingSize;
  final String servingUnit; // e.g. 'g', 'ml', 'Stück', 'Portion'
  final double calories; // per servingSize
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  final double sugar;
  final double addedSugar;
  final double saturatedFat;
  final double monounsaturatedFat;
  final double polyunsaturatedFat;
  final double transFat;
  final double sodium; // mg
  final double salt; // g
  final double cholesterol; // mg
  final double potassium; // mg
  final double calcium; // mg
  final double iron; // mg
  final double magnesium; // mg
  final double vitaminA; // mcg
  final double vitaminB1; // mg
  final double vitaminB2; // mg
  final double vitaminB3; // mg
  final double vitaminB5; // mg
  final double vitaminB6; // mg
  final double vitaminB7; // mcg
  final double vitaminB9; // mcg (Folsäure)
  final double vitaminB12; // mcg
  final double vitaminC; // mg
  final double vitaminD; // mcg
  final double vitaminE; // mg
  final double vitaminK; // mcg
  final double zinc; // mg
  final double copper; // mg
  final double manganese; // mg
  final double iodine; // mcg
  final double selenium; // mcg
  final double phosphorus; // mg
  final double chloride; // mg
  final double alcohol; // g
  final double water; // ml
  final String? imageUrl;
  final bool isFavorite;
  final bool isCustom;
  final String? dataSourceNote;

  const FoodItem({
    required this.id,
    required this.name,
    this.brand,
    this.barcode,
    this.servingSize = 100.0,
    this.servingUnit = 'g',
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.fiber = 0.0,
    this.sugar = 0.0,
    this.addedSugar = 0.0,
    this.saturatedFat = 0.0,
    this.monounsaturatedFat = 0.0,
    this.polyunsaturatedFat = 0.0,
    this.transFat = 0.0,
    this.sodium = 0.0,
    this.salt = 0.0,
    this.cholesterol = 0.0,
    this.potassium = 0.0,
    this.calcium = 0.0,
    this.iron = 0.0,
    this.magnesium = 0.0,
    this.vitaminA = 0.0,
    this.vitaminB1 = 0.0,
    this.vitaminB2 = 0.0,
    this.vitaminB3 = 0.0,
    this.vitaminB5 = 0.0,
    this.vitaminB6 = 0.0,
    this.vitaminB7 = 0.0,
    this.vitaminB9 = 0.0,
    this.vitaminB12 = 0.0,
    this.vitaminC = 0.0,
    this.vitaminD = 0.0,
    this.vitaminE = 0.0,
    this.vitaminK = 0.0,
    this.zinc = 0.0,
    this.copper = 0.0,
    this.manganese = 0.0,
    this.iodine = 0.0,
    this.selenium = 0.0,
    this.phosphorus = 0.0,
    this.chloride = 0.0,
    this.alcohol = 0.0,
    this.water = 0.0,
    this.imageUrl,
    this.isFavorite = false,
    this.isCustom = false,
    this.dataSourceNote,
  });

  FoodItem copyWith({
    String? id,
    String? name,
    String? brand,
    String? barcode,
    double? servingSize,
    String? servingUnit,
    double? calories,
    double? protein,
    double? carbs,
    double? fat,
    double? fiber,
    double? sugar,
    double? addedSugar,
    double? saturatedFat,
    double? monounsaturatedFat,
    double? polyunsaturatedFat,
    double? transFat,
    double? sodium,
    double? salt,
    double? cholesterol,
    double? potassium,
    double? calcium,
    double? iron,
    double? magnesium,
    double? vitaminA,
    double? vitaminC,
    double? vitaminD,
    double? vitaminB12,
    String? imageUrl,
    bool? isFavorite,
    bool? isCustom,
    String? dataSourceNote,
  }) {
    return FoodItem(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      barcode: barcode ?? this.barcode,
      servingSize: servingSize ?? this.servingSize,
      servingUnit: servingUnit ?? this.servingUnit,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      fiber: fiber ?? this.fiber,
      sugar: sugar ?? this.sugar,
      addedSugar: addedSugar ?? this.addedSugar,
      saturatedFat: saturatedFat ?? this.saturatedFat,
      monounsaturatedFat: monounsaturatedFat ?? this.monounsaturatedFat,
      polyunsaturatedFat: polyunsaturatedFat ?? this.polyunsaturatedFat,
      transFat: transFat ?? this.transFat,
      sodium: sodium ?? this.sodium,
      salt: salt ?? this.salt,
      cholesterol: cholesterol ?? this.cholesterol,
      potassium: potassium ?? this.potassium,
      calcium: calcium ?? this.calcium,
      iron: iron ?? this.iron,
      magnesium: magnesium ?? this.magnesium,
      vitaminA: vitaminA ?? this.vitaminA,
      vitaminC: vitaminC ?? this.vitaminC,
      vitaminD: vitaminD ?? this.vitaminD,
      vitaminB12: vitaminB12 ?? this.vitaminB12,
      imageUrl: imageUrl ?? this.imageUrl,
      isFavorite: isFavorite ?? this.isFavorite,
      isCustom: isCustom ?? this.isCustom,
      dataSourceNote: dataSourceNote ?? this.dataSourceNote,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'brand': brand,
    'barcode': barcode,
    'servingSize': servingSize,
    'servingUnit': servingUnit,
    'calories': calories,
    'protein': protein,
    'carbs': carbs,
    'fat': fat,
    'fiber': fiber,
    'sugar': sugar,
    'addedSugar': addedSugar,
    'saturatedFat': saturatedFat,
    'monounsaturatedFat': monounsaturatedFat,
    'polyunsaturatedFat': polyunsaturatedFat,
    'transFat': transFat,
    'sodium': sodium,
    'salt': salt,
    'cholesterol': cholesterol,
    'potassium': potassium,
    'calcium': calcium,
    'iron': iron,
    'magnesium': magnesium,
    'vitaminA': vitaminA,
    'vitaminB1': vitaminB1,
    'vitaminB2': vitaminB2,
    'vitaminB3': vitaminB3,
    'vitaminB5': vitaminB5,
    'vitaminB6': vitaminB6,
    'vitaminB7': vitaminB7,
    'vitaminB9': vitaminB9,
    'vitaminB12': vitaminB12,
    'vitaminC': vitaminC,
    'vitaminD': vitaminD,
    'vitaminE': vitaminE,
    'vitaminK': vitaminK,
    'zinc': zinc,
    'copper': copper,
    'manganese': manganese,
    'iodine': iodine,
    'selenium': selenium,
    'phosphorus': phosphorus,
    'chloride': chloride,
    'alcohol': alcohol,
    'water': water,
    'imageUrl': imageUrl,
    'isFavorite': isFavorite,
    'isCustom': isCustom,
    'dataSourceNote': dataSourceNote,
  };

  factory FoodItem.fromJson(Map<String, dynamic> json) => FoodItem(
    id: json['id'] as String? ?? 'f_unknown',
    name: json['name'] as String? ?? 'Lebensmittel',
    brand: json['brand'] as String?,
    barcode: json['barcode'] as String?,
    servingSize: (json['servingSize'] as num?)?.toDouble() ?? 100.0,
    servingUnit: json['servingUnit'] as String? ?? 'g',
    calories: (json['calories'] as num?)?.toDouble() ?? 0.0,
    protein: (json['protein'] as num?)?.toDouble() ?? 0.0,
    carbs: (json['carbs'] as num?)?.toDouble() ?? 0.0,
    fat: (json['fat'] as num?)?.toDouble() ?? 0.0,
    fiber: (json['fiber'] as num?)?.toDouble() ?? 0.0,
    sugar: (json['sugar'] as num?)?.toDouble() ?? 0.0,
    addedSugar: (json['addedSugar'] as num?)?.toDouble() ?? 0.0,
    saturatedFat: (json['saturatedFat'] as num?)?.toDouble() ?? 0.0,
    monounsaturatedFat: (json['monounsaturatedFat'] as num?)?.toDouble() ?? 0.0,
    polyunsaturatedFat: (json['polyunsaturatedFat'] as num?)?.toDouble() ?? 0.0,
    transFat: (json['transFat'] as num?)?.toDouble() ?? 0.0,
    sodium: (json['sodium'] as num?)?.toDouble() ?? 0.0,
    salt: (json['salt'] as num?)?.toDouble() ?? 0.0,
    cholesterol: (json['cholesterol'] as num?)?.toDouble() ?? 0.0,
    potassium: (json['potassium'] as num?)?.toDouble() ?? 0.0,
    calcium: (json['calcium'] as num?)?.toDouble() ?? 0.0,
    iron: (json['iron'] as num?)?.toDouble() ?? 0.0,
    magnesium: (json['magnesium'] as num?)?.toDouble() ?? 0.0,
    vitaminA: (json['vitaminA'] as num?)?.toDouble() ?? 0.0,
    vitaminB1: (json['vitaminB1'] as num?)?.toDouble() ?? 0.0,
    vitaminB2: (json['vitaminB2'] as num?)?.toDouble() ?? 0.0,
    vitaminB3: (json['vitaminB3'] as num?)?.toDouble() ?? 0.0,
    vitaminB5: (json['vitaminB5'] as num?)?.toDouble() ?? 0.0,
    vitaminB6: (json['vitaminB6'] as num?)?.toDouble() ?? 0.0,
    vitaminB7: (json['vitaminB7'] as num?)?.toDouble() ?? 0.0,
    vitaminB9: (json['vitaminB9'] as num?)?.toDouble() ?? 0.0,
    vitaminB12: (json['vitaminB12'] as num?)?.toDouble() ?? 0.0,
    vitaminC: (json['vitaminC'] as num?)?.toDouble() ?? 0.0,
    vitaminD: (json['vitaminD'] as num?)?.toDouble() ?? 0.0,
    vitaminE: (json['vitaminE'] as num?)?.toDouble() ?? 0.0,
    vitaminK: (json['vitaminK'] as num?)?.toDouble() ?? 0.0,
    zinc: (json['zinc'] as num?)?.toDouble() ?? 0.0,
    copper: (json['copper'] as num?)?.toDouble() ?? 0.0,
    manganese: (json['manganese'] as num?)?.toDouble() ?? 0.0,
    iodine: (json['iodine'] as num?)?.toDouble() ?? 0.0,
    selenium: (json['selenium'] as num?)?.toDouble() ?? 0.0,
    phosphorus: (json['phosphorus'] as num?)?.toDouble() ?? 0.0,
    chloride: (json['chloride'] as num?)?.toDouble() ?? 0.0,
    alcohol: (json['alcohol'] as num?)?.toDouble() ?? 0.0,
    water: (json['water'] as num?)?.toDouble() ?? 0.0,
    imageUrl: json['imageUrl'] as String?,
    isFavorite: json['isFavorite'] as bool? ?? false,
    isCustom: json['isCustom'] as bool? ?? false,
    dataSourceNote: json['dataSourceNote'] as String?,
  );
}

class FoodEntry {
  final String id;
  final FoodItem foodItem;
  final double amount; // e.g. 150g or 1.5 portions
  final MealType mealType;
  final DateTime timestamp;

  const FoodEntry({
    required this.id,
    required this.foodItem,
    required this.amount,
    required this.mealType,
    required this.timestamp,
  });

  // Calculated macros based on amount vs servingSize
  double get factor => amount / foodItem.servingSize;
  double get calculatedCalories => foodItem.calories * factor;
  double get calculatedProtein => foodItem.protein * factor;
  double get calculatedCarbs => foodItem.carbs * factor;
  double get calculatedFat => foodItem.fat * factor;
  double get calculatedFiber => foodItem.fiber * factor;
  double get calculatedSugar => foodItem.sugar * factor;
  double get calculatedAddedSugar => foodItem.addedSugar * factor;
  double get calculatedSaturatedFat => foodItem.saturatedFat * factor;
  double get calculatedMonounsaturatedFat => foodItem.monounsaturatedFat * factor;
  double get calculatedPolyunsaturatedFat => foodItem.polyunsaturatedFat * factor;
  double get calculatedTransFat => foodItem.transFat * factor;
  double get calculatedSodium => foodItem.sodium * factor;
  double get calculatedSalt => foodItem.salt * factor;
  double get calculatedCholesterol => foodItem.cholesterol * factor;
  double get calculatedPotassium => foodItem.potassium * factor;
  double get calculatedCalcium => foodItem.calcium * factor;
  double get calculatedIron => foodItem.iron * factor;
  double get calculatedMagnesium => foodItem.magnesium * factor;
  double get calculatedVitaminA => foodItem.vitaminA * factor;
  double get calculatedVitaminB1 => foodItem.vitaminB1 * factor;
  double get calculatedVitaminB2 => foodItem.vitaminB2 * factor;
  double get calculatedVitaminB3 => foodItem.vitaminB3 * factor;
  double get calculatedVitaminB5 => foodItem.vitaminB5 * factor;
  double get calculatedVitaminB6 => foodItem.vitaminB6 * factor;
  double get calculatedVitaminB7 => foodItem.vitaminB7 * factor;
  double get calculatedVitaminB9 => foodItem.vitaminB9 * factor;
  double get calculatedVitaminB12 => foodItem.vitaminB12 * factor;
  double get calculatedVitaminC => foodItem.vitaminC * factor;
  double get calculatedVitaminD => foodItem.vitaminD * factor;
  double get calculatedVitaminE => foodItem.vitaminE * factor;
  double get calculatedVitaminK => foodItem.vitaminK * factor;
  double get calculatedZinc => foodItem.zinc * factor;
  double get calculatedCopper => foodItem.copper * factor;
  double get calculatedManganese => foodItem.manganese * factor;
  double get calculatedIodine => foodItem.iodine * factor;
  double get calculatedSelenium => foodItem.selenium * factor;
  double get calculatedPhosphorus => foodItem.phosphorus * factor;
  double get calculatedChloride => foodItem.chloride * factor;
  double get calculatedAlcohol => foodItem.alcohol * factor;
  double get calculatedWater => foodItem.water * factor;

  FoodEntry copyWith({
    String? id,
    FoodItem? foodItem,
    double? amount,
    MealType? mealType,
    DateTime? timestamp,
  }) {
    return FoodEntry(
      id: id ?? this.id,
      foodItem: foodItem ?? this.foodItem,
      amount: amount ?? this.amount,
      mealType: mealType ?? this.mealType,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'foodItem': foodItem.toJson(),
    'amount': amount,
    'mealType': mealType.name,
    'timestamp': timestamp.toIso8601String(),
  };

  factory FoodEntry.fromJson(Map<String, dynamic> json) => FoodEntry(
    id: json['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
    foodItem: FoodItem.fromJson(json['foodItem'] as Map<String, dynamic>? ?? {}),
    amount: (json['amount'] as num?)?.toDouble() ?? 100.0,
    mealType: MealType.values.firstWhere(
      (e) => e.name == json['mealType'],
      orElse: () => MealType.breakfast,
    ),
    timestamp: json['timestamp'] != null
        ? (DateTime.tryParse(json['timestamp'] as String) ?? DateTime.now())
        : DateTime.now(),
  );
}

class Meal {
  final MealType type;
  final List<FoodEntry> entries;
  final double maxCalories; // Recommended calorie budget for meal

  const Meal({
    required this.type,
    this.entries = const [],
    this.maxCalories = 600.0,
  });

  double get totalCalories => entries.fold(0.0, (sum, item) => sum + item.calculatedCalories);
  double get totalProtein => entries.fold(0.0, (sum, item) => sum + item.calculatedProtein);
  double get totalCarbs => entries.fold(0.0, (sum, item) => sum + item.calculatedCarbs);
  double get totalFat => entries.fold(0.0, (sum, item) => sum + item.calculatedFat);
  double get totalFiber => entries.fold(0.0, (sum, item) => sum + item.calculatedFiber);
  double get totalSugar => entries.fold(0.0, (sum, item) => sum + item.calculatedSugar);
  double get totalSaturatedFat => entries.fold(0.0, (sum, item) => sum + item.calculatedSaturatedFat);
  double get totalSodium => entries.fold(0.0, (sum, item) => sum + item.calculatedSodium);
  double get totalSalt => entries.fold(0.0, (sum, item) => sum + item.calculatedSalt);
}

class Recipe {
  final String id;
  final String title;
  final String category; // 'Frühstück', 'Schnell', 'Proteinreich', 'Vegetarisch'
  final int prepTimeMinutes;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final List<String> ingredients;
  final List<String> instructions;
  final String? imageUrl;

  const Recipe({
    required this.id,
    required this.title,
    required this.category,
    required this.prepTimeMinutes,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.ingredients,
    required this.instructions,
    this.imageUrl,
  });
}

class WaterEntry {
  final String id;
  final DateTime date;
  final double amountLiters;

  const WaterEntry({
    required this.id,
    required this.date,
    required this.amountLiters,
  });
}

class WeightEntry {
  final String id;
  final DateTime date;
  final double weightKg;

  const WeightEntry({
    required this.id,
    required this.date,
    required this.weightKg,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'weightKg': weightKg,
  };

  factory WeightEntry.fromJson(Map<String, dynamic> json) => WeightEntry(
    id: json['id'] as String,
    date: DateTime.parse(json['date'] as String),
    weightKg: (json['weightKg'] as num?)?.toDouble() ?? 75.0,
  );
}

class DailySummary {
  final DateTime date;
  final double eatenCalories;
  final double burnedCalories;
  final double proteinGrams;
  final double carbsGrams;
  final double fatGrams;
  final double waterLiters;
  final double currentWeightKg;

  const DailySummary({
    required this.date,
    required this.eatenCalories,
    this.burnedCalories = 0.0,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
    required this.waterLiters,
    required this.currentWeightKg,
  });
}

class LoggedActivity {
  final String id;
  final String title;
  final int iconCodePoint;
  final int durationMinutes;
  final int burnedKcal;
  final DateTime timestamp;

  LoggedActivity({
    String? id,
    required this.title,
    required this.iconCodePoint,
    required this.durationMinutes,
    required this.burnedKcal,
    required this.timestamp,
  }) : id = id ?? DateTime.now().millisecondsSinceEpoch.toString();

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'iconCodePoint': iconCodePoint,
        'durationMinutes': durationMinutes,
        'burnedKcal': burnedKcal,
        'timestamp': timestamp.toIso8601String(),
      };

  factory LoggedActivity.fromJson(Map<String, dynamic> json) => LoggedActivity(
        id: json['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: json['title'] as String? ?? '',
        iconCodePoint: json['iconCodePoint'] as int? ?? 0xe1a7,
        durationMinutes: json['durationMinutes'] as int? ?? 0,
        burnedKcal: json['burnedKcal'] as int? ?? 0,
        timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
      );
}
