import 'package:flutter/foundation.dart';
import '../data/repositories/repositories.dart';

class WaterProvider extends ChangeNotifier {
  final WaterRepository _waterRepository;

  double _currentLiters = 0.0;
  double _waterGoalLiters = 2.0;

  // ignore: prefer_initializing_formals
  WaterProvider({required WaterRepository waterRepository})
      : _waterRepository = waterRepository {
    loadWaterForDate(DateTime.now());
  }

  double get currentLiters => _currentLiters;
  double get waterGoalLiters => _waterGoalLiters;

  Future<void> loadWaterForDate(DateTime date) async {
    _currentLiters = await _waterRepository.getWaterForDate(date);
    notifyListeners();
  }

  Future<void> addGlass({double glassSizeLiters = 0.25}) async {
    _currentLiters += glassSizeLiters;
    await _waterRepository.updateWater(DateTime.now(), _currentLiters);
    notifyListeners();
  }

  Future<void> removeGlass({double glassSizeLiters = 0.25}) async {
    _currentLiters = (_currentLiters - glassSizeLiters).clamp(0.0, 10.0);
    await _waterRepository.updateWater(DateTime.now(), _currentLiters);
    notifyListeners();
  }

  void setGoal(double newGoal) {
    _waterGoalLiters = newGoal;
    notifyListeners();
  }
}
