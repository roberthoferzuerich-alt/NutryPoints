import 'package:flutter/foundation.dart';
import '../data/models/models.dart';
import '../data/repositories/repositories.dart';

class JournalProvider extends ChangeNotifier {
  final JournalRepository _journalRepository;

  DateTime _selectedDate = DateTime.now();
  List<FoodEntry> _entries = [];
  bool _isLoading = false;

  // ignore: prefer_initializing_formals
  JournalProvider({required JournalRepository journalRepository})
    : _journalRepository = journalRepository {
    loadEntriesForDate(_selectedDate);
  }

  DateTime get selectedDate => _selectedDate;
  List<FoodEntry> get entries => _entries;
  bool get isLoading => _isLoading;

  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    loadEntriesForDate(_selectedDate);
  }

  Future<void> loadEntriesForDate(DateTime date) async {
    _isLoading = true;
    notifyListeners();
    _entries = await _journalRepository.getEntriesForDate(date);
    _isLoading = false;
    notifyListeners();
  }

  Meal getMeal(MealType type, {double maxCalories = 600}) {
    final mealEntries = _entries.where((e) => e.mealType == type).toList();
    return Meal(type: type, entries: mealEntries, maxCalories: maxCalories);
  }

  int get totalEatenCalories {
    return _entries.fold(
      0,
      (sum, item) => sum + item.calculatedCalories.round(),
    );
  }

  double get totalProtein {
    return _entries.fold(0.0, (sum, item) => sum + item.calculatedProtein);
  }

  double get totalCarbs {
    return _entries.fold(0.0, (sum, item) => sum + item.calculatedCarbs);
  }

  double get totalFat {
    return _entries.fold(0.0, (sum, item) => sum + item.calculatedFat);
  }

  double get totalFiber {
    return _entries.fold(0.0, (sum, item) => sum + item.calculatedFiber);
  }

  double get totalSugar {
    return _entries.fold(0.0, (sum, item) => sum + item.calculatedSugar);
  }

  double get totalAddedSugar {
    return _entries.fold(0.0, (sum, item) => sum + item.calculatedAddedSugar);
  }

  double get totalSaturatedFat {
    return _entries.fold(0.0, (sum, item) => sum + item.calculatedSaturatedFat);
  }

  double get totalSodium {
    return _entries.fold(0.0, (sum, item) => sum + item.calculatedSodium);
  }

  double get totalSalt {
    return _entries.fold(0.0, (sum, item) => sum + item.calculatedSalt);
  }

  double get totalCholesterol {
    return _entries.fold(0.0, (sum, item) => sum + item.calculatedCholesterol);
  }

  double get totalPotassium {
    return _entries.fold(0.0, (sum, item) => sum + item.calculatedPotassium);
  }

  double get totalCalcium {
    return _entries.fold(0.0, (sum, item) => sum + item.calculatedCalcium);
  }

  double get totalIron {
    return _entries.fold(0.0, (sum, item) => sum + item.calculatedIron);
  }

  double get totalMagnesium {
    return _entries.fold(0.0, (sum, item) => sum + item.calculatedMagnesium);
  }

  double get totalVitaminA {
    return _entries.fold(0.0, (sum, item) => sum + item.calculatedVitaminA);
  }

  double get totalVitaminC {
    return _entries.fold(0.0, (sum, item) => sum + item.calculatedVitaminC);
  }

  double get totalVitaminB1 =>
      _entries.fold(0.0, (sum, item) => sum + item.calculatedVitaminB1);
  double get totalVitaminB2 =>
      _entries.fold(0.0, (sum, item) => sum + item.calculatedVitaminB2);
  double get totalVitaminB3 =>
      _entries.fold(0.0, (sum, item) => sum + item.calculatedVitaminB3);
  double get totalVitaminB5 =>
      _entries.fold(0.0, (sum, item) => sum + item.calculatedVitaminB5);
  double get totalVitaminB6 =>
      _entries.fold(0.0, (sum, item) => sum + item.calculatedVitaminB6);
  double get totalVitaminB7 =>
      _entries.fold(0.0, (sum, item) => sum + item.calculatedVitaminB7);
  double get totalVitaminB9 =>
      _entries.fold(0.0, (sum, item) => sum + item.calculatedVitaminB9);
  double get totalVitaminB12 =>
      _entries.fold(0.0, (sum, item) => sum + item.calculatedVitaminB12);
  double get totalVitaminD =>
      _entries.fold(0.0, (sum, item) => sum + item.calculatedVitaminD);
  double get totalVitaminE =>
      _entries.fold(0.0, (sum, item) => sum + item.calculatedVitaminE);
  double get totalVitaminK =>
      _entries.fold(0.0, (sum, item) => sum + item.calculatedVitaminK);

  double get totalZinc =>
      _entries.fold(0.0, (sum, item) => sum + item.calculatedZinc);
  double get totalCopper =>
      _entries.fold(0.0, (sum, item) => sum + item.calculatedCopper);
  double get totalManganese =>
      _entries.fold(0.0, (sum, item) => sum + item.calculatedManganese);
  double get totalIodine =>
      _entries.fold(0.0, (sum, item) => sum + item.calculatedIodine);
  double get totalSelenium =>
      _entries.fold(0.0, (sum, item) => sum + item.calculatedSelenium);
  double get totalPhosphorus =>
      _entries.fold(0.0, (sum, item) => sum + item.calculatedPhosphorus);
  double get totalChloride =>
      _entries.fold(0.0, (sum, item) => sum + item.calculatedChloride);

  double get totalAlcohol =>
      _entries.fold(0.0, (sum, item) => sum + item.calculatedAlcohol);
  double get totalWaterContent =>
      _entries.fold(0.0, (sum, item) => sum + item.calculatedWater);

  double get totalMonounsaturatedFat => _entries.fold(
    0.0,
    (sum, item) => sum + item.calculatedMonounsaturatedFat,
  );
  double get totalPolyunsaturatedFat => _entries.fold(
    0.0,
    (sum, item) => sum + item.calculatedPolyunsaturatedFat,
  );
  double get totalTransFat =>
      _entries.fold(0.0, (sum, item) => sum + item.calculatedTransFat);

  Future<void> addFoodEntry({
    required FoodItem foodItem,
    required double amount,
    required MealType mealType,
  }) async {
    final newEntry = FoodEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      foodItem: foodItem,
      amount: amount,
      mealType: mealType,
      timestamp: _selectedDate,
    );

    await _journalRepository.addEntry(newEntry);
    await loadEntriesForDate(_selectedDate);
  }

  Future<void> removeEntry(String entryId) async {
    await _journalRepository.removeEntry(entryId);
    await loadEntriesForDate(_selectedDate);
  }

  Future<void> updateEntryAmount(String entryId, double newAmount) async {
    await _journalRepository.updateEntryAmount(entryId, newAmount);
    await loadEntriesForDate(_selectedDate);
  }

  Future<void> updateEntry(FoodEntry updatedEntry) async {
    await _journalRepository.updateEntry(updatedEntry);
    await loadEntriesForDate(_selectedDate);
  }

  Future<void> copyEntriesToToday(List<FoodEntry> entriesToCopy) async {
    final today = DateTime.now();
    for (var i = 0; i < entriesToCopy.length; i++) {
      final entry = entriesToCopy[i];
      final newEntry = FoodEntry(
        id: '${DateTime.now().millisecondsSinceEpoch}_${i}_${entry.id}',
        foodItem: entry.foodItem,
        amount: entry.amount,
        mealType: entry.mealType,
        timestamp: today,
      );
      await _journalRepository.addEntry(newEntry);
    }
  }
}
