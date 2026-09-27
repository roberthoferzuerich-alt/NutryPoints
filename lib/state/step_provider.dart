import 'package:flutter/foundation.dart';
import '../data/models/models.dart';
import '../data/services/health_service.dart';
import '../data/services/local_storage_service.dart';

class StepProvider extends ChangeNotifier {
  final HealthService _healthService = HealthService();
  final LocalStorageService _storage = LocalStorageService();

  int _stepCount = 0;
  int _stepGoal = 10000;
  bool _isConnected = false;
  bool _isSyncing = false;
  DateTime? _lastSyncedAt;
  List<LoggedActivity> _loggedActivities = [];

  StepProvider() {
    _loadSavedState();
  }

  int get stepCount => _stepCount;
  int get stepGoal => _stepGoal;
  bool get isConnected => _isConnected;
  bool get isSyncing => _isSyncing;
  DateTime? get lastSyncedAt => _lastSyncedAt;
  List<LoggedActivity> get loggedActivities => List.unmodifiable(_loggedActivities);

  String _dateKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Burned calories estimation: ~0.04 kcal per step (40 kcal / 1,000 steps)
  double get burnedCalories => _stepCount * 0.04;

  /// Total burned calories from steps + logged extra activities
  double get totalActivityBurnedCalories => burnedCalories + _loggedActivities.fold(0, (sum, a) => sum + a.burnedKcal);

  /// Progress ratio towards daily step goal (0.0 to 1.0)
  double get progressRatio => _stepGoal > 0 ? (_stepCount / _stepGoal).clamp(0.0, 1.0) : 0.0;

  Future<void> _loadSavedState() async {
    final now = DateTime.now();
    _isConnected = await _storage.getStepsConnected();
    _stepGoal = await _storage.getStepGoal();
    _healthService.setConnected(_isConnected);

    final savedSteps = await _storage.getSteps(_dateKey(now));
    if (savedSteps > 0) {
      _stepCount = savedSteps;
      _healthService.updateSyncedSteps(savedSteps);
    } else if (_isConnected) {
      var count = await _healthService.getTodayStepCount();
      if (count == 0 && _healthService.syncedStepCount > 0) {
        count = _healthService.syncedStepCount;
      }
      _stepCount = count;
      await _storage.saveSteps(_dateKey(now), _stepCount);
    }

    _loggedActivities = await _storage.getActivities(_dateKey(now));
    notifyListeners();
  }

  /// Add logged activity and save to persistent storage
  Future<void> addActivity(LoggedActivity activity) async {
    _loggedActivities.add(activity);
    await _storage.saveActivities(_dateKey(DateTime.now()), _loggedActivities);
    notifyListeners();
  }

  /// Remove logged activity by ID and update storage
  Future<void> removeActivity(String id) async {
    _loggedActivities.removeWhere((a) => a.id == id);
    await _storage.saveActivities(_dateKey(DateTime.now()), _loggedActivities);
    notifyListeners();
  }

  /// Connect to Apple Health / Health Connect / Google Fit
  Future<bool> connectHealth() async {
    _isSyncing = true;
    notifyListeners();

    final success = await _healthService.requestPermissionsAndConnect();
    if (success) {
      _isConnected = true;
      await _storage.saveStepsConnected(true);
      await syncSteps();
    } else {
      _isSyncing = false;
      notifyListeners();
    }
    return success;
  }

  /// Sync latest steps from Health API
  Future<void> syncSteps() async {
    if (!_isConnected) return;
    _isSyncing = true;
    notifyListeners();

    _healthService.setConnected(true);
    var count = await _healthService.getTodayStepCount();
    if (count == 0 && _healthService.syncedStepCount > 0) {
      count = _healthService.syncedStepCount;
    }
    _stepCount = count;
    _lastSyncedAt = DateTime.now();
    await _storage.saveSteps(_dateKey(DateTime.now()), count);
    _isSyncing = false;
    notifyListeners();
  }

  /// Disconnect Health sync
  Future<void> disconnectHealth() async {
    await _healthService.disconnect();
    _isConnected = false;
    _stepCount = 0;
    _lastSyncedAt = null;
    await _storage.saveStepsConnected(false);
    await _storage.saveSteps(_dateKey(DateTime.now()), 0);
    notifyListeners();
  }

  /// Manually update or sync step count
  void setManualSteps(int count) {
    _stepCount = count.clamp(0, 100000);
    _healthService.updateSyncedSteps(_stepCount);
    _lastSyncedAt = DateTime.now();
    _storage.saveSteps(_dateKey(DateTime.now()), _stepCount);
    notifyListeners();
  }

  /// Update daily step target
  void setStepGoal(int goal) {
    if (goal > 0) {
      _stepGoal = goal;
      _storage.saveStepGoal(goal);
      notifyListeners();
    }
  }
}
