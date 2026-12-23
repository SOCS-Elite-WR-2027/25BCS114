import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight persisted app preferences.
class AppPreferences {
  AppPreferences(this._prefs);

  final SharedPreferences _prefs;

  static const _onboardingCompleteKey = 'onboarding_complete_v1';
  static const _selectedPetPrefix = 'selected_pet_v1_';

  static Future<AppPreferences> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppPreferences(prefs);
  }

  bool get onboardingComplete => _prefs.getBool(_onboardingCompleteKey) ?? false;

  Future<void> setOnboardingComplete(bool value) async {
    await _prefs.setBool(_onboardingCompleteKey, value);
  }

  int? selectedPetIdForUser(int userId) => _prefs.getInt('$_selectedPetPrefix$userId');

  Future<void> setSelectedPetIdForUser(int userId, int? petId) async {
    final key = '$_selectedPetPrefix$userId';
    if (petId == null) {
      await _prefs.remove(key);
    } else {
      await _prefs.setInt(key, petId);
    }
  }
}
