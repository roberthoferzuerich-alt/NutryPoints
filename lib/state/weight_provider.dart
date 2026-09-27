import 'package:flutter/foundation.dart';
import '../data/models/models.dart';
import '../data/repositories/repositories.dart';

class WeightProvider extends ChangeNotifier {
  final WeightRepository _weightRepository;

  List<WeightEntry> _history = [];
  double _currentWeightKg = 83.0;
  double _targetWeightKg = 75.0;

  // ignore: prefer_initializing_formals
  WeightProvider({required WeightRepository weightRepository})
      : _weightRepository = weightRepository {
    loadWeightHistory();
  }

  List<WeightEntry> get history => _history;
  double get currentWeightKg => _currentWeightKg;
  double get targetWeightKg => _targetWeightKg;

  Future<void> loadWeightHistory() async {
    _history = await _weightRepository.getWeightHistory();
    if (_history.isNotEmpty) {
      _currentWeightKg = _history.last.weightKg;
    }
    notifyListeners();
  }

  Future<void> incrementWeight({double step = 0.5}) async {
    _currentWeightKg += step;
    await _weightRepository.addWeightEntry(DateTime.now(), _currentWeightKg);
    await loadWeightHistory();
  }

  Future<void> decrementWeight({double step = 0.5}) async {
    _currentWeightKg = (_currentWeightKg - step).clamp(30.0, 300.0);
    await _weightRepository.addWeightEntry(DateTime.now(), _currentWeightKg);
    await loadWeightHistory();
  }

  void setTargetWeight(double target) {
    _targetWeightKg = target;
    notifyListeners();
  }
}
