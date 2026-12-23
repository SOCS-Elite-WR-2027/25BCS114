import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight persisted app preferences.
class AppPreferences {
  AppPreferences(this._prefs);

  final SharedPreferences _prefs;

  static const _onboardingCompleteKey = 'onboarding_complete_v1';
  static const _selectedPetPrefix = 'selected_pet_v1_';
  static const _remindersEnabledKey = 'reminders_enabled_v1';
  static const _reminderLeadMinutesKey = 'reminder_lead_minutes_v1';
  static const _themeModeKey = 'theme_mode_v1';

  static Future<AppPreferences> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppPreferences(prefs);
  }

  bool get onboardingComplete =>
      _prefs.getBool(_onboardingCompleteKey) ?? false;

  Future<void> setOnboardingComplete(bool value) async {
    await _prefs.setBool(_onboardingCompleteKey, value);
  }

  int? selectedPetIdForUser(int userId) =>
      _prefs.getInt('$_selectedPetPrefix$userId');

  Future<void> setSelectedPetIdForUser(int userId, int? petId) async {
    final key = '$_selectedPetPrefix$userId';
    if (petId == null) {
      await _prefs.remove(key);
    } else {
      await _prefs.setInt(key, petId);
    }
  }

  bool get remindersEnabled => _prefs.getBool(_remindersEnabledKey) ?? true;

  Future<void> setRemindersEnabled(bool value) async {
    await _prefs.setBool(_remindersEnabledKey, value);
  }

  /// Minutes before the scheduled dose time to notify. 0 means at dose time.
  int get reminderLeadMinutes => _prefs.getInt(_reminderLeadMinutesKey) ?? 0;

  Future<void> setReminderLeadMinutes(int value) async {
    await _prefs.setInt(_reminderLeadMinutesKey, value);
  }

  /// 'system' | 'light' | 'dark'
  String get themeMode => _prefs.getString(_themeModeKey) ?? 'system';

  Future<void> setThemeMode(String value) async {
    await _prefs.setString(_themeModeKey, value);
  }
}
