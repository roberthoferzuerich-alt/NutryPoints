import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

/// Local Storage Service using SharedPreferences for permanent data persistence.
class LocalStorageService {
  static const String _prefixWater = 'np_water_';
  static const String _prefixJournal = 'np_journal_';
  static const String _keyWeightHistory = 'np_weight_history';
  static const String _keyUserProfile = 'np_user_profile';
  static const String _prefixSteps = 'np_steps_';
  static const String _keyStepsConnected = 'np_steps_connected';
  static const String _keyStepGoal = 'np_step_goal';

  // WATER PERSISTENCE
  Future<double> getWater(String dateKey) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble('$_prefixWater$dateKey') ?? 0.0;
  }

  Future<void> saveWater(String dateKey, double liters) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('$_prefixWater$dateKey', liters);
  }

  // JOURNAL PERSISTENCE
  Future<bool> hasJournalKey(String dateKey) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('$_prefixJournal$dateKey');
  }

  Future<List<FoodEntry>> getJournalEntries(String dateKey) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString('$_prefixJournal$dateKey');
    if (jsonStr == null || jsonStr.isEmpty) return [];

    try {
      final List<dynamic> list = jsonDecode(jsonStr);
      final List<FoodEntry> result = [];
      for (final item in list) {
        if (item is Map<String, dynamic>) {
          try {
            result.add(FoodEntry.fromJson(item));
          } catch (_) {
            // Ignore unparseable item
          }
        }
      }
      return result;
    } catch (_) {
      return [];
    }
  }

  Future<void> saveJournalEntries(
    String dateKey,
    List<FoodEntry> entries,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(entries.map((e) => e.toJson()).toList());
    await prefs.setString('$_prefixJournal$dateKey', jsonStr);
  }

  // WEIGHT HISTORY PERSISTENCE
  Future<List<WeightEntry>?> getWeightHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_keyWeightHistory);
    if (jsonStr == null || jsonStr.isEmpty) return null;

    try {
      final List<dynamic> list = jsonDecode(jsonStr);
      return list
          .map((e) => WeightEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveWeightHistory(List<WeightEntry> history) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(history.map((e) => e.toJson()).toList());
    await prefs.setString(_keyWeightHistory, jsonStr);
  }

  // USER PROFILE & GOALS PERSISTENCE
  Future<UserProfile?> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_keyUserProfile);
    if (jsonStr == null || jsonStr.isEmpty) return null;

    try {
      final Map<String, dynamic> map = jsonDecode(jsonStr);
      return UserProfile.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(profile.toJson());
    await prefs.setString(_keyUserProfile, jsonStr);
  }

  // STEPS PERSISTENCE
  Future<int> getSteps(String dateKey) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('$_prefixSteps$dateKey') ?? 0;
  }

  Future<void> saveSteps(String dateKey, int steps) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('$_prefixSteps$dateKey', steps);
  }

  Future<bool> getStepsConnected() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyStepsConnected) ?? false;
  }

  Future<void> saveStepsConnected(bool connected) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyStepsConnected, connected);
  }

  Future<int> getStepGoal() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyStepGoal) ?? 10000;
  }

  Future<void> saveStepGoal(int goal) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyStepGoal, goal);
  }

  static const String _prefixActivities = 'np_activities_';

  Future<List<LoggedActivity>> getActivities(String dateKey) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString('$_prefixActivities$dateKey');
    if (jsonStr == null || jsonStr.isEmpty) return [];

    try {
      final List<dynamic> list = jsonDecode(jsonStr);
      return list
          .map((e) => LoggedActivity.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveActivities(
    String dateKey,
    List<LoggedActivity> activities,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(activities.map((a) => a.toJson()).toList());
    await prefs.setString('$_prefixActivities$dateKey', jsonStr);
  }

  static const String _prefixNoteText = 'np_note_text_';
  static const String _prefixNoteTags = 'np_note_tags_';

  Future<String> getNoteText(String dateKey) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('$_prefixNoteText$dateKey') ?? '';
  }

  Future<void> saveNoteText(String dateKey, String text) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_prefixNoteText$dateKey', text);
  }

  Future<List<String>> getNoteTags(String dateKey) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('$_prefixNoteTags$dateKey') ?? [];
  }

  Future<void> saveNoteTags(String dateKey, List<String> tags) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('$_prefixNoteTags$dateKey', tags);
  }

  static const String _keyNutriPoints = 'np_nutri_points';
  static const String _keyUnlockedBadges = 'np_unlocked_badges';

  Future<int> getNutriPoints() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyNutriPoints) ??
        85; // Default initial points for smooth UX
  }

  Future<void> saveNutriPoints(int points) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyNutriPoints, points);
  }

  Future<List<String>> getUnlockedBadges() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyUnlockedBadges) ??
        ['b_first_log', 'b_water_master'];
  }

  Future<void> saveUnlockedBadges(List<String> badgeIds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyUnlockedBadges, badgeIds);
  }

  static const String _keyCustomFoods = 'np_custom_foods';

  Future<List<FoodItem>> getCustomFoods() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_keyCustomFoods);
    if (jsonStr == null || jsonStr.isEmpty) return [];

    try {
      final List<dynamic> list = jsonDecode(jsonStr);
      return list
          .map((e) => FoodItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCustomFoods(List<FoodItem> foods) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(foods.map((e) => e.toJson()).toList());
    await prefs.setString(_keyCustomFoods, jsonStr);
  }

  // MEAL COLORS PERSISTENCE
  static const String _keyMealColors = 'np_meal_colors';

  Future<Map<String, int>> getMealColors() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_keyMealColors);
    if (jsonStr == null || jsonStr.isEmpty) return {};

    try {
      final Map<String, dynamic> map = jsonDecode(jsonStr);
      return map.map((key, value) => MapEntry(key, value as int));
    } catch (_) {
      return {};
    }
  }

  Future<void> saveMealColors(Map<String, int> colors) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(colors);
    await prefs.setString(_keyMealColors, jsonStr);
  }

  // THEME MODE PERSISTENCE
  static const String _keyThemeMode = 'np_theme_mode';

  Future<String> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyThemeMode) ?? 'system';
  }

  Future<void> saveThemeMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyThemeMode, mode);
  }
}
