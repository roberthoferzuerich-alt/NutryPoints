import '../models/models.dart';
import '../mock/mock_data.dart';
import '../services/open_food_facts_service.dart';
import '../services/swiss_food_api_service.dart';
import '../services/local_storage_service.dart';

abstract class FoodRepository {
  Future<List<FoodItem>> searchFoods(String query);
  Future<List<FoodItem>> getRecentFoods();
  Future<List<FoodItem>> getFavoriteFoods();
  Future<FoodItem?> findByBarcode(String barcode);
  Future<FoodItem?> findLocalFood({String? barcode, String? name});
  Future<FoodItem> addCustomFood(FoodItem food);
  Future<void> toggleFavorite(String foodId);
}

abstract class JournalRepository {
  Future<List<FoodEntry>> getEntriesForDate(DateTime date);
  Future<FoodEntry> addEntry(FoodEntry entry);
  Future<void> removeEntry(String entryId);
  Future<FoodEntry> updateEntryAmount(String entryId, double newAmount);
  Future<FoodEntry> updateEntry(FoodEntry updatedEntry);
}

abstract class WaterRepository {
  Future<double> getWaterForDate(DateTime date);
  Future<double> updateWater(DateTime date, double newLiters);
}

abstract class WeightRepository {
  Future<List<WeightEntry>> getWeightHistory();
  Future<WeightEntry> addWeightEntry(DateTime date, double weightKg);
}

abstract class RecipeRepository {
  Future<List<Recipe>> getRecipes({String? category});
  Future<Recipe?> getRecipeById(String id);
}

abstract class UserRepository {
  Future<UserProfile> getUserProfile();
  Future<UserProfile> updateGoals(NutritionGoals goals);
  Future<UserProfile> updateProfile(UserProfile profile);
}

// -------------------------------------------------------------
// LOCAL MOCK IMPLEMENTATIONS (Ready for Laravel REST API Swap)
// -------------------------------------------------------------

class MockFoodRepository implements FoodRepository {
  final List<FoodItem> _items = List.from(MockData.foodDatabase);

  @override
  Future<List<FoodItem>> searchFoods(String query) async {
    if (query.trim().isEmpty) return _items;
    final q = query.toLowerCase();
    return _items
        .where(
          (f) =>
              f.name.toLowerCase().contains(q) ||
              (f.brand?.toLowerCase().contains(q) ?? false),
        )
        .toList();
  }

  @override
  Future<List<FoodItem>> getRecentFoods() async => _items.take(6).toList();

  @override
  Future<List<FoodItem>> getFavoriteFoods() async =>
      _items.where((f) => f.isFavorite).toList();

  @override
  Future<FoodItem?> findByBarcode(String barcode) async {
    try {
      return _items.firstWhere((f) => f.barcode == barcode);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<FoodItem?> findLocalFood({String? barcode, String? name}) async {
    if (barcode != null && barcode.trim().isNotEmpty) {
      final code = barcode.trim();
      for (final item in _items) {
        if (item.barcode == code) return item;
      }
    }
    if (name != null && name.trim().isNotEmpty) {
      final queryName = name.trim().toLowerCase();
      for (final item in _items) {
        if (item.name.trim().toLowerCase() == queryName) return item;
      }
    }
    return null;
  }

  @override
  Future<FoodItem> addCustomFood(FoodItem food) async {
    // Avoid duplicate insertions of identical items
    final existingIndex = _items.indexWhere(
      (f) =>
          f.id == food.id ||
          (food.barcode != null && f.barcode == food.barcode),
    );
    if (existingIndex != -1) {
      _items[existingIndex] = food;
      return food;
    }
    _items.add(food);
    return food;
  }

  @override
  Future<void> toggleFavorite(String foodId) async {
    final index = _items.indexWhere((f) => f.id == foodId);
    if (index != -1) {
      final current = _items[index];
      _items[index] = current.copyWith(isFavorite: !current.isFavorite);
    }
  }
}

class PersistentFoodRepository implements FoodRepository {
  final LocalStorageService _storage = LocalStorageService();
  List<FoodItem> _cache = [];
  bool _isLoaded = false;

  Future<void> _ensureLoaded() async {
    if (!_isLoaded) {
      final saved = await _storage.getCustomFoods();
      // Mische Mock-Daten und gespeicherte Daten
      final mock = List<FoodItem>.from(MockData.foodDatabase);
      _cache = [...mock];
      for (final s in saved) {
        final existingIndex = _cache.indexWhere(
          (e) => e.id == s.id || (e.barcode != null && e.barcode == s.barcode),
        );
        if (existingIndex != -1) {
          _cache[existingIndex] = s;
        } else {
          _cache.add(s);
        }
      }
      _isLoaded = true;
    }
  }

  Future<void> _saveCache() async {
    final mockIds = MockData.foodDatabase.map((e) => e.id).toSet();
    // Nur Custom/Modifizierte Foods speichern
    final toSave = _cache
        .where((e) => !mockIds.contains(e.id) || e.isFavorite)
        .toList();
    await _storage.saveCustomFoods(toSave);
  }

  @override
  Future<List<FoodItem>> searchFoods(String query) async {
    await _ensureLoaded();
    if (query.trim().isEmpty) return _cache;
    final q = query.toLowerCase();
    return _cache
        .where(
          (f) =>
              f.name.toLowerCase().contains(q) ||
              (f.brand?.toLowerCase().contains(q) ?? false),
        )
        .toList();
  }

  @override
  Future<List<FoodItem>> getRecentFoods() async {
    await _ensureLoaded();
    return _cache.reversed.take(6).toList(); // Neuste (custom) zuerst
  }

  @override
  Future<List<FoodItem>> getFavoriteFoods() async {
    await _ensureLoaded();
    return _cache.where((f) => f.isFavorite).toList();
  }

  @override
  Future<FoodItem?> findByBarcode(String barcode) async {
    await _ensureLoaded();
    try {
      return _cache.firstWhere((f) => f.barcode == barcode);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<FoodItem?> findLocalFood({String? barcode, String? name}) async {
    await _ensureLoaded();
    if (barcode != null && barcode.trim().isNotEmpty) {
      final code = barcode.trim();
      for (final item in _cache) {
        if (item.barcode == code) return item;
      }
    }
    if (name != null && name.trim().isNotEmpty) {
      final queryName = name.trim().toLowerCase();
      for (final item in _cache) {
        if (item.name.trim().toLowerCase() == queryName) return item;
      }
    }
    return null;
  }

  @override
  Future<FoodItem> addCustomFood(FoodItem food) async {
    await _ensureLoaded();
    final existingIndex = _cache.indexWhere(
      (f) =>
          f.id == food.id ||
          (food.barcode != null && f.barcode == food.barcode),
    );

    FoodItem itemToSave = food.copyWith(isCustom: true);
    if (existingIndex != -1) {
      _cache[existingIndex] = itemToSave;
    } else {
      _cache.add(itemToSave);
    }
    await _saveCache();
    return itemToSave;
  }

  @override
  Future<void> toggleFavorite(String foodId) async {
    await _ensureLoaded();
    final index = _cache.indexWhere((f) => f.id == foodId);
    if (index != -1) {
      final current = _cache[index];
      _cache[index] = current.copyWith(isFavorite: !current.isFavorite);
      await _saveCache();
    }
  }
}

class HybridFoodRepository implements FoodRepository {
  final PersistentFoodRepository _localRepo = PersistentFoodRepository();
  final OpenFoodFactsService _openFoodFacts = OpenFoodFactsService();
  final SwissFoodApiService _swissFoodApi = SwissFoodApiService();

  @override
  Future<List<FoodItem>> searchFoods(String query) async {
    final rawLocal = await _localRepo.searchFoods(query);
    final localResults = rawLocal.map((item) {
      if (item.dataSourceNote == null) {
        return item.copyWith(
          dataSourceNote: '🇨🇭 Schweizer BLV Referenzdaten (Offline-Fallback)',
        );
      }
      return item;
    }).toList();

    List<FoodItem> combinedResults = [...localResults];
    final existingIds = combinedResults.map((e) => e.id).toSet();

    if (query.trim().length >= 2) {
      // 1. Suche in offizieller Schweizer Datenbank (BLV)
      try {
        final swissApiResults = await _swissFoodApi.searchFoods(
          query,
          limit: 10,
        );
        for (var item in swissApiResults) {
          if (!existingIds.contains(item.id)) {
            combinedResults.add(item);
            existingIds.add(item.id);
          }
        }
      } catch (e) {
        print('Fehler bei Swiss API Suche: $e');
      }

      // 2. Suche in OpenFoodFacts als Fallback für Marken/Barcodes
      try {
        final apiResults = await _openFoodFacts.searchFoods(query);
        for (var item in apiResults) {
          if (!existingIds.contains(item.id)) {
            combinedResults.add(item);
            existingIds.add(item.id);
          }
        }
      } catch (_) {}
    }
    return combinedResults;
  }

  @override
  Future<List<FoodItem>> getRecentFoods() => _localRepo.getRecentFoods();

  @override
  Future<List<FoodItem>> getFavoriteFoods() => _localRepo.getFavoriteFoods();

  @override
  Future<FoodItem?> findByBarcode(String barcode) async {
    final local = await _localRepo.findByBarcode(barcode);
    if (local != null && local.barcode == barcode) return local;
    final remote = await _openFoodFacts.findByBarcode(barcode);
    return remote ?? local;
  }

  @override
  Future<FoodItem?> findLocalFood({String? barcode, String? name}) =>
      _localRepo.findLocalFood(barcode: barcode, name: name);

  @override
  Future<FoodItem> addCustomFood(FoodItem food) =>
      _localRepo.addCustomFood(food);

  @override
  Future<void> toggleFavorite(String foodId) =>
      _localRepo.toggleFavorite(foodId);
}

class MockJournalRepository implements JournalRepository {
  final Map<String, List<FoodEntry>> _journalByDate = {};

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Future<List<FoodEntry>> getEntriesForDate(DateTime date) async {
    return _journalByDate[_dateKey(date)] ?? [];
  }

  @override
  Future<FoodEntry> addEntry(FoodEntry entry) async {
    final key = _dateKey(entry.timestamp);
    _journalByDate.putIfAbsent(key, () => []);
    _journalByDate[key]!.add(entry);
    return entry;
  }

  @override
  Future<void> removeEntry(String entryId) async {
    for (final key in _journalByDate.keys) {
      _journalByDate[key]!.removeWhere((e) => e.id == entryId);
    }
  }

  @override
  Future<FoodEntry> updateEntryAmount(String entryId, double newAmount) async {
    for (final key in _journalByDate.keys) {
      final idx = _journalByDate[key]!.indexWhere((e) => e.id == entryId);
      if (idx != -1) {
        final old = _journalByDate[key]![idx];
        final updated = old.copyWith(amount: newAmount);
        _journalByDate[key]![idx] = updated;
        return updated;
      }
    }
    throw Exception('Entry not found');
  }

  @override
  Future<FoodEntry> updateEntry(FoodEntry updatedEntry) async {
    for (final key in _journalByDate.keys) {
      final idx = _journalByDate[key]!.indexWhere(
        (e) => e.id == updatedEntry.id,
      );
      if (idx != -1) {
        _journalByDate[key]![idx] = updatedEntry;
        return updatedEntry;
      }
    }
    throw Exception('Entry not found');
  }
}

class MockWaterRepository implements WaterRepository {
  final Map<String, double> _waterData = {};

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Future<double> getWaterForDate(DateTime date) async {
    return _waterData[_dateKey(date)] ?? 0.0;
  }

  @override
  Future<double> updateWater(DateTime date, double newLiters) async {
    _waterData[_dateKey(date)] = newLiters;
    return newLiters;
  }
}

class MockWeightRepository implements WeightRepository {
  final List<WeightEntry> _history = List.from(MockData.mockWeightHistory);

  @override
  Future<List<WeightEntry>> getWeightHistory() async => _history;

  @override
  Future<WeightEntry> addWeightEntry(DateTime date, double weightKg) async {
    final newEntry = WeightEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: date,
      weightKg: weightKg,
    );
    _history.add(newEntry);
    return newEntry;
  }
}

class MockRecipeRepository implements RecipeRepository {
  @override
  Future<List<Recipe>> getRecipes({String? category}) async {
    if (category == null || category.isEmpty || category == 'Alle') {
      return MockData.recipes;
    }
    return MockData.recipes.where((r) => r.category == category).toList();
  }

  @override
  Future<Recipe?> getRecipeById(String id) async {
    try {
      return MockData.recipes.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }
}

class MockUserRepository implements UserRepository {
  UserProfile _profile = const UserProfile(
    id: 'user_1',
    name: 'Nutzer',
    isGuest: true,
    goals: NutritionGoals(),
  );

  @override
  Future<UserProfile> getUserProfile() async => _profile;

  @override
  Future<UserProfile> updateGoals(NutritionGoals goals) async {
    _profile = _profile.copyWith(goals: goals);
    return _profile;
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    _profile = profile;
    return _profile;
  }
}

// -------------------------------------------------------------
// PERSISTENT REPOSITORIES (Permanent SharedPreferences Storage)
// -------------------------------------------------------------

class PersistentWaterRepository implements WaterRepository {
  final LocalStorageService _storage = LocalStorageService();

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Future<double> getWaterForDate(DateTime date) async {
    return await _storage.getWater(_dateKey(date));
  }

  @override
  Future<double> updateWater(DateTime date, double newLiters) async {
    await _storage.saveWater(_dateKey(date), newLiters);
    return newLiters;
  }
}

class PersistentJournalRepository implements JournalRepository {
  final LocalStorageService _storage = LocalStorageService();

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Future<List<FoodEntry>> getEntriesForDate(DateTime date) async {
    final key = _dateKey(date);
    final hasKey = await _storage.hasJournalKey(key);
    if (!hasKey) {
      final defaultEntries = <FoodEntry>[];
      await _storage.saveJournalEntries(key, defaultEntries);
      return defaultEntries;
    }
    final entries = await _storage.getJournalEntries(key);
    // Auto-clean legacy initial mock entries ('e1'...'e5') so new days start completely clean
    if (entries.length == 5 && entries.any((e) => e.id == 'e1')) {
      await _storage.saveJournalEntries(key, []);
      return [];
    }
    return entries;
  }

  @override
  Future<FoodEntry> addEntry(FoodEntry entry) async {
    final key = _dateKey(entry.timestamp);
    final entries = await _storage.getJournalEntries(key);
    entries.add(entry);
    await _storage.saveJournalEntries(key, entries);
    return entry;
  }

  @override
  Future<void> removeEntry(String entryId) async {
    final now = DateTime.now();
    for (int i = 0; i < 30; i++) {
      final date = now.subtract(Duration(days: i));
      final key = _dateKey(date);
      final entries = await _storage.getJournalEntries(key);
      if (entries.any((e) => e.id == entryId)) {
        entries.removeWhere((e) => e.id == entryId);
        await _storage.saveJournalEntries(key, entries);
        break;
      }
    }
  }

  @override
  Future<FoodEntry> updateEntryAmount(String entryId, double newAmount) async {
    final now = DateTime.now();
    for (int i = 0; i < 30; i++) {
      final date = now.subtract(Duration(days: i));
      final key = _dateKey(date);
      final entries = await _storage.getJournalEntries(key);
      final idx = entries.indexWhere((e) => e.id == entryId);
      if (idx != -1) {
        final updated = entries[idx].copyWith(amount: newAmount);
        entries[idx] = updated;
        await _storage.saveJournalEntries(key, entries);
        return updated;
      }
    }
    throw Exception('Entry not found');
  }

  @override
  Future<FoodEntry> updateEntry(FoodEntry updatedEntry) async {
    final key = _dateKey(updatedEntry.timestamp);
    final entries = await _storage.getJournalEntries(key);
    final idx = entries.indexWhere((e) => e.id == updatedEntry.id);
    if (idx != -1) {
      entries[idx] = updatedEntry;
      await _storage.saveJournalEntries(key, entries);
      return updatedEntry;
    }

    // Fallback if timestamp was changed or it's somewhere else
    final now = DateTime.now();
    for (int i = 0; i < 30; i++) {
      final date = now.subtract(Duration(days: i));
      final fallbackKey = _dateKey(date);
      final fallbackEntries = await _storage.getJournalEntries(fallbackKey);
      final fIdx = fallbackEntries.indexWhere((e) => e.id == updatedEntry.id);
      if (fIdx != -1) {
        fallbackEntries[fIdx] = updatedEntry;
        await _storage.saveJournalEntries(fallbackKey, fallbackEntries);
        return updatedEntry;
      }
    }
    throw Exception('Entry not found');
  }
}

class PersistentWeightRepository implements WeightRepository {
  final LocalStorageService _storage = LocalStorageService();

  @override
  Future<List<WeightEntry>> getWeightHistory() async {
    final saved = await _storage.getWeightHistory();
    if (saved != null && saved.isNotEmpty) return saved;
    return List.from(MockData.mockWeightHistory);
  }

  @override
  Future<WeightEntry> addWeightEntry(DateTime date, double weightKg) async {
    final history = await getWeightHistory();
    final newEntry = WeightEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: date,
      weightKg: weightKg,
    );
    history.add(newEntry);
    await _storage.saveWeightHistory(history);
    return newEntry;
  }
}

class PersistentUserRepository implements UserRepository {
  final LocalStorageService _storage = LocalStorageService();

  @override
  Future<UserProfile> getUserProfile() async {
    final saved = await _storage.getUserProfile();
    return saved ??
        const UserProfile(id: 'user_1', name: 'Nutzer', isGuest: true);
  }

  @override
  Future<UserProfile> updateGoals(NutritionGoals goals) async {
    final current = await getUserProfile();
    final updated = current.copyWith(goals: goals);
    await _storage.saveUserProfile(updated);
    return updated;
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    await _storage.saveUserProfile(profile);
    return profile;
  }
}
