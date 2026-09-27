import 'package:flutter/foundation.dart';
import '../data/models/models.dart';
import '../data/repositories/repositories.dart';

class ProfileProvider extends ChangeNotifier {
  final UserRepository _userRepository;

  UserProfile _profile = const UserProfile(
    id: 'u1',
    name: 'Nutzer',
    isGuest: true,
    goals: NutritionGoals(),
  );

  // ignore: prefer_initializing_formals
  ProfileProvider({required UserRepository userRepository})
      : _userRepository = userRepository {
    loadProfile();
  }

  UserProfile get profile => _profile;
  NutritionGoals get goals => _profile.goals;

  Future<void> loadProfile() async {
    _profile = await _userRepository.getUserProfile();
    notifyListeners();
  }

  Future<void> updateGoals(NutritionGoals newGoals) async {
    _profile = await _userRepository.updateGoals(newGoals);
    notifyListeners();
  }

  Future<void> setPrimaryGoal(String goalLabel) async {
    _profile = _profile.copyWith(primaryGoal: goalLabel);
    await _userRepository.updateProfile(_profile);
    notifyListeners();
  }

  Future<void> toggleUnitSystem() async {
    final nextUnit = _profile.unitSystem == 'metric' ? 'imperial' : 'metric';
    _profile = _profile.copyWith(unitSystem: nextUnit);
    await _userRepository.updateProfile(_profile);
    notifyListeners();
  }

  Future<void> registerAccount({required String name, required String email}) async {
    _profile = _profile.copyWith(
      name: name.trim().isEmpty ? 'Nutzer' : name.trim(),
      email: email.trim(),
      isGuest: false,
    );
    await _userRepository.updateProfile(_profile);
    notifyListeners();
  }

  Future<void> loginAccount({required String email, String? name}) async {
    final displayName = (name != null && name.trim().isNotEmpty)
        ? name.trim()
        : email.split('@').first;

    _profile = _profile.copyWith(
      name: displayName,
      email: email.trim(),
      isGuest: false,
    );
    await _userRepository.updateProfile(_profile);
    notifyListeners();
  }

  Future<void> updateAccount({required String name, required String email}) async {
    _profile = _profile.copyWith(
      name: name.trim(),
      email: email.trim(),
    );
    await _userRepository.updateProfile(_profile);
    notifyListeners();
  }

  Future<void> logout() async {
    _profile = _profile.copyWith(
      name: 'Nutzer',
      email: null,
      isGuest: true,
    );
    await _userRepository.updateProfile(_profile);
    notifyListeners();
  }
}
