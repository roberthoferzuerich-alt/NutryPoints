import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/fasting_session.dart';

/// State provider for Intermittent Fasting (timer, plan selection, history).
class FastingProvider extends ChangeNotifier {
  static const String _keyActive = 'np_fasting_active';
  static const String _keyHistory = 'np_fasting_history';
  static const String _keyPlan = 'np_fasting_plan';

  FastingPlan _selectedPlan = FastingPlan.f16_8;
  FastingSession? _activeSession;
  List<FastingSession> _history = [];
  Timer? _ticker;

  FastingPlan get selectedPlan => _selectedPlan;
  FastingSession? get activeSession => _activeSession;
  List<FastingSession> get history => List.unmodifiable(_history);
  bool get isFasting => _activeSession != null;

  int get completedSessionsCount =>
      _history.where((s) => s.goalReached).length;

  FastingProvider() {
    loadState();
  }

  Future<void> loadState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final planName = prefs.getString(_keyPlan);
      if (planName != null) {
        _selectedPlan = FastingPlan.values.firstWhere(
          (p) => p.name == planName,
          orElse: () => FastingPlan.f16_8,
        );
      }

      final activeJson = prefs.getString(_keyActive);
      if (activeJson != null && activeJson.isNotEmpty) {
        _activeSession = FastingSession.fromJson(
          jsonDecode(activeJson) as Map<String, dynamic>,
        );
        _startTicker();
      }

      final historyJson = prefs.getString(_keyHistory);
      if (historyJson != null && historyJson.isNotEmpty) {
        final decoded = jsonDecode(historyJson) as List<dynamic>;
        _history = decoded
            .whereType<Map<String, dynamic>>()
            .map(FastingSession.fromJson)
            .toList();
      }
      notifyListeners();
    } catch (_) {
      // Keep default state on error
    }
  }

  Future<void> selectPlan(FastingPlan plan) async {
    _selectedPlan = plan;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyPlan, plan.name);
    } catch (_) {}
  }

  Future<void> startFasting({DateTime? startTime}) async {
    final session = FastingSession(
      id: 'fast_${DateTime.now().millisecondsSinceEpoch}',
      plan: _selectedPlan,
      startTime: startTime ?? DateTime.now(),
      targetHours: _selectedPlan.fastingHours,
    );
    _activeSession = session;
    _startTicker();
    notifyListeners();
    await _persist();
  }

  Future<FastingSession?> stopFasting({bool saveToHistory = true}) async {
    final current = _activeSession;
    if (current == null) return null;

    final finished = current.copyWith(endTime: DateTime.now());
    _activeSession = null;
    _stopTicker();

    if (saveToHistory) {
      _history = [finished, ..._history].take(60).toList();
    }
    notifyListeners();
    await _persist();
    return finished;
  }

  Future<void> deleteHistoryEntry(String id) async {
    _history = _history.where((s) => s.id != id).toList();
    notifyListeners();
    await _persist();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_activeSession != null) {
        notifyListeners();
      }
    });
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyPlan, _selectedPlan.name);
      if (_activeSession != null) {
        await prefs.setString(_keyActive, jsonEncode(_activeSession!.toJson()));
      } else {
        await prefs.remove(_keyActive);
      }
      await prefs.setString(
        _keyHistory,
        jsonEncode(_history.map((s) => s.toJson()).toList()),
      );
    } catch (_) {}
  }

  @override
  void dispose() {
    _stopTicker();
    super.dispose();
  }
}
