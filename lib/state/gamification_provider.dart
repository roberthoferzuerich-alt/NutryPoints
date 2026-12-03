import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/services/local_storage_service.dart';

class WeeklyChallenge {
  final String id;
  final String title;
  final String description;
  final String icon;
  final int targetCount;
  final int currentCount;
  final int rewardPoints;

  const WeeklyChallenge({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.targetCount,
    this.currentCount = 0,
    required this.rewardPoints,
  });

  bool get isCompleted => currentCount >= targetCount;
  double get progress =>
      targetCount > 0 ? (currentCount / targetCount).clamp(0.0, 1.0) : 1.0;

  WeeklyChallenge copyWith({int? currentCount}) {
    return WeeklyChallenge(
      id: id,
      title: title,
      description: description,
      icon: icon,
      targetCount: targetCount,
      currentCount: currentCount ?? this.currentCount,
      rewardPoints: rewardPoints,
    );
  }
}

class BadgeItem {
  final String id;
  final String title;
  final String icon;
  final String description;

  const BadgeItem({
    required this.id,
    required this.title,
    required this.icon,
    required this.description,
  });
}

class GamificationLevel {
  final int levelNumber;
  final String title;
  final int minPoints;
  final int maxPoints;

  const GamificationLevel({
    required this.levelNumber,
    required this.title,
    required this.minPoints,
    required this.maxPoints,
  });
}

class GamificationProvider extends ChangeNotifier {
  final LocalStorageService _storage = LocalStorageService();

  int _points = 85;
  Set<String> _unlockedBadgeIds = {'b_first_log', 'b_water_master'};
  int _streakDays = 3;
  bool _isStreakActiveToday = true;
  bool _isInitialized = false;

  static const List<BadgeItem> allBadges = [
    BadgeItem(
      id: 'b_first_log',
      title: 'Erster Eintrag',
      icon: '📝',
      description: 'Erste Mahlzeit im Tagebuch getrackt',
    ),
    BadgeItem(
      id: 'b_water_master',
      title: 'Wasser-Meister',
      icon: '💧',
      description: 'Tages-Wasserziel von 2,0 Liter erreicht',
    ),
    BadgeItem(
      id: 'b_streak_hero',
      title: 'Streak-Held',
      icon: '🔥',
      description: '3 Tage in Folge aktiv getrackt',
    ),
    BadgeItem(
      id: 'b_step_pioneer',
      title: 'Schritte-Pionier',
      icon: '🏃',
      description: '5.000 Schritte an einem Tag absolviert',
    ),
    BadgeItem(
      id: 'b_journal_king',
      title: 'Tagebuch-König',
      icon: '🏆',
      description: 'Alle Mahlzeiten eines Tages erfasst',
    ),
    BadgeItem(
      id: 'b_note_keeper',
      title: 'Reflektiert',
      icon: '✍️',
      description: 'Tagesnotiz & Stimmungen festgehalten',
    ),
    BadgeItem(
      id: 'b_fasting_pro',
      title: 'Fasten-Profi',
      icon: '⏳',
      description: 'Erste Intervallfasten-Session vollständig abgeschlossen',
    ),
    BadgeItem(
      id: 'b_template_chef',
      title: 'Vorlagen-Chef',
      icon: '🔖',
      description: 'Erste eigene Mahlzeiten-Vorlage gespeichert',
    ),
    BadgeItem(
      id: 'b_planner_master',
      title: 'Wochenplaner',
      icon: '🗓️',
      description: 'Einen Wochenplan mit Einkaufsliste erstellt',
    ),
    BadgeItem(
      id: 'b_protein_week',
      title: 'Protein-Woche',
      icon: '💪',
      description: '5 Tage in einer Woche das Proteinziel erreicht',
    ),
  ];

  static const String _keyWeeklyChallenges = 'np_weekly_challenges';

  List<WeeklyChallenge> _weeklyChallenges = const [
    WeeklyChallenge(
      id: 'ch_water_5',
      title: 'Wasser-Woche',
      description: 'Erreiche 5× dein tägliches Wasserziel',
      icon: '💧',
      targetCount: 5,
      rewardPoints: 50,
    ),
    WeeklyChallenge(
      id: 'ch_fasting_3',
      title: 'Fasten-Rhythmus',
      description: 'Schließe 3 Intervallfasten-Sessions ab',
      icon: '⏳',
      targetCount: 3,
      rewardPoints: 60,
    ),
    WeeklyChallenge(
      id: 'ch_protein_5',
      title: 'Protein-Fokus',
      description: 'Erreiche 5× dein tägliches Proteinziel',
      icon: '💪',
      targetCount: 5,
      rewardPoints: 75,
    ),
    WeeklyChallenge(
      id: 'ch_plan_5',
      title: 'Clever vorgeplant',
      description: 'Plane 5 Mahlzeiten im Wochenplaner ein',
      icon: '🗓️',
      targetCount: 5,
      rewardPoints: 40,
    ),
  ];

  List<WeeklyChallenge> get weeklyChallenges =>
      List.unmodifiable(_weeklyChallenges);

  int get completedChallengesCount =>
      _weeklyChallenges.where((c) => c.isCompleted).length;

  static const List<GamificationLevel> levels = [
    GamificationLevel(levelNumber: 1, title: 'Einsteiger', minPoints: 0, maxPoints: 99),
    GamificationLevel(levelNumber: 2, title: 'Ernährungs-Entdecker', minPoints: 100, maxPoints: 249),
    GamificationLevel(levelNumber: 3, title: 'Gesundheits-Freund', minPoints: 250, maxPoints: 499),
    GamificationLevel(levelNumber: 4, title: 'Ernährungs-Profi', minPoints: 500, maxPoints: 999),
    GamificationLevel(levelNumber: 5, title: 'NutriPulse Champion', minPoints: 1000, maxPoints: 5000),
  ];

  Future<void>? _initFuture;

  GamificationProvider() {
    _initFuture = _doInit();
  }

  int get points => _points;
  Set<String> get unlockedBadgeIds => _unlockedBadgeIds;
  int get streakDays => _streakDays;
  bool get isStreakActiveToday => _isStreakActiveToday;
  bool get isInitialized => _isInitialized;

  GamificationLevel get currentLevel {
    for (final lvl in levels.reversed) {
      if (_points >= lvl.minPoints) return lvl;
    }
    return levels.first;
  }

  GamificationLevel get nextLevel {
    final current = currentLevel;
    final nextIdx = levels.indexOf(current) + 1;
    if (nextIdx < levels.length) {
      return levels[nextIdx];
    }
    return current;
  }

  double get progressToNextLevel {
    final current = currentLevel;
    final next = nextLevel;
    if (current == next) return 1.0;
    final range = next.minPoints - current.minPoints;
    if (range <= 0) return 1.0;
    final earnedInCurrent = _points - current.minPoints;
    return (earnedInCurrent / range).clamp(0.0, 1.0);
  }

  Future<void> init() async {
    await _initFuture;
  }

  Future<void> _doInit() async {
    if (_isInitialized) return;
    _points = await _storage.getNutriPoints();
    final badges = await _storage.getUnlockedBadges();
    _unlockedBadgeIds = Set.from(badges);
    await _loadChallengeProgress();
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> _loadChallengeProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_keyWeeklyChallenges);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _weeklyChallenges = _weeklyChallenges
          .map(
            (c) => c.copyWith(
              currentCount: (decoded[c.id] as num?)?.toInt() ?? c.currentCount,
            ),
          )
          .toList();
    } catch (_) {}
  }

  Future<void> incrementChallenge(String challengeId, {int by = 1}) async {
    if (!_isInitialized) await init();
    bool rewarded = false;
    int reward = 0;

    _weeklyChallenges = _weeklyChallenges.map((c) {
      if (c.id != challengeId) return c;
      final wasDone = c.isCompleted;
      final nextCount = (c.currentCount + by).clamp(0, c.targetCount);
      final updated = c.copyWith(currentCount: nextCount);
      if (!wasDone && updated.isCompleted) {
        rewarded = true;
        reward = updated.rewardPoints;
      }
      return updated;
    }).toList();

    try {
      final prefs = await SharedPreferences.getInstance();
      final map = {for (final c in _weeklyChallenges) c.id: c.currentCount};
      await prefs.setString(_keyWeeklyChallenges, jsonEncode(map));
    } catch (_) {}

    if (rewarded && reward > 0) {
      await addPoints(
        reward,
        badgeIdToUnlock: challengeId == 'ch_protein_5'
            ? 'b_protein_week'
            : null,
      );
    } else {
      notifyListeners();
    }
  }

  Future<void> addPoints(int amount, {String? badgeIdToUnlock}) async {
    if (!_isInitialized) await init();
    if (amount <= 0 && badgeIdToUnlock == null) return;
    _points += amount;
    await _storage.saveNutriPoints(_points);

    if (badgeIdToUnlock != null && !_unlockedBadgeIds.contains(badgeIdToUnlock)) {
      _unlockedBadgeIds.add(badgeIdToUnlock);
      await _storage.saveUnlockedBadges(_unlockedBadgeIds.toList());
    }

    notifyListeners();
  }

  Future<void> unlockBadge(String badgeId) async {
    if (!_isInitialized) await init();
    if (!_unlockedBadgeIds.contains(badgeId)) {
      _unlockedBadgeIds.add(badgeId);
      await _storage.saveUnlockedBadges(_unlockedBadgeIds.toList());
      notifyListeners();
    }
  }

  void updateStreak(int streakCount, bool activeToday) {
    _streakDays = streakCount;
    _isStreakActiveToday = activeToday;
    if (_streakDays >= 3) {
      unlockBadge('b_streak_hero');
    }
    notifyListeners();
  }
}
