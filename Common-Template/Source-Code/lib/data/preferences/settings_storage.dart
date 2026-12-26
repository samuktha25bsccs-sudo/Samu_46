import 'package:shared_preferences/shared_preferences.dart';
import '../../core/utils/formatters.dart';
import '../models/app_settings.dart';

/// Key-value persistent storage for settings, star balance, and streak state.
class SettingsStorage {
  SettingsStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _kChildName = 'child_name';
  static const _kDarkMode = 'dark_mode';
  static const _kHighContrast = 'high_contrast';
  static const _kSound = 'sound_enabled';
  static const _kVoice = 'voice_enabled';
  static const _kReducedMotion = 'reduced_motion';
  static const _kShowTimes = 'show_times';
  static const _kCaregiverLock = 'caregiver_lock';
  static const _kWarningSeconds = 'warning_seconds';
  static const _kFocusMode = 'focus_mode';
  static const _kOnboardingComplete = 'onboarding_complete';

  static const _kStars = 'star_balance';
  static const _kTotalStars = 'total_stars_earned';
  static const _kStreakDays = 'streak_days';
  static const _kLastActiveDate = 'last_active_date';
  static const _kActiveRoutineId = 'active_routine_id';

  static Future<SettingsStorage> create() async {
    final prefs = await SharedPreferences.getInstance();
    return SettingsStorage(prefs);
  }

  AppSettings loadSettings() {
    return AppSettings(
      childName: _prefs.getString(_kChildName) ?? 'Sam',
      isDarkMode: _prefs.getBool(_kDarkMode) ?? false,
      highContrast: _prefs.getBool(_kHighContrast) ?? false,
      soundEnabled: _prefs.getBool(_kSound) ?? true,
      voiceEnabled: _prefs.getBool(_kVoice) ?? false,
      reducedMotion: _prefs.getBool(_kReducedMotion) ?? false,
      showTimes: _prefs.getBool(_kShowTimes) ?? true,
      caregiverLock: _prefs.getBool(_kCaregiverLock) ?? false,
      warningSeconds: _prefs.getInt(_kWarningSeconds) ?? 60,
      focusMode: _prefs.getBool(_kFocusMode) ?? true,
    );
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _prefs.setString(_kChildName, settings.childName);
    await _prefs.setBool(_kDarkMode, settings.isDarkMode);
    await _prefs.setBool(_kHighContrast, settings.highContrast);
    await _prefs.setBool(_kSound, settings.soundEnabled);
    await _prefs.setBool(_kVoice, settings.voiceEnabled);
    await _prefs.setBool(_kReducedMotion, settings.reducedMotion);
    await _prefs.setBool(_kShowTimes, settings.showTimes);
    await _prefs.setBool(_kCaregiverLock, settings.caregiverLock);
    await _prefs.setInt(_kWarningSeconds, settings.warningSeconds);
    await _prefs.setBool(_kFocusMode, settings.focusMode);
  }

  bool get onboardingComplete => _prefs.getBool(_kOnboardingComplete) ?? false;
  Future<void> setOnboardingComplete() =>
      _prefs.setBool(_kOnboardingComplete, true);

  int get stars => _prefs.getInt(_kStars) ?? 4;
  Future<void> setStars(int value) => _prefs.setInt(_kStars, value < 0 ? 0 : value);

  int get totalStarsEarned => _prefs.getInt(_kTotalStars) ?? 4;
  Future<void> setTotalStarsEarned(int value) => _prefs.setInt(_kTotalStars, value < 0 ? 0 : value);

  int get streakDays => _prefs.getInt(_kStreakDays) ?? 1;
  Future<void> setStreakDays(int value) => _prefs.setInt(_kStreakDays, value < 1 ? 1 : value);

  String get lastActiveDate =>
      _prefs.getString(_kLastActiveDate) ?? Formatters.isoDate(DateTime.now());
  Future<void> setLastActiveDate(String iso) => _prefs.setString(_kLastActiveDate, iso);

  String? get activeRoutineId => _prefs.getString(_kActiveRoutineId);
  Future<void> setActiveRoutineId(String id) => _prefs.setString(_kActiveRoutineId, id);

  Future<void> resetCounters() async {
    await _prefs.setInt(_kStars, 4);
    await _prefs.setInt(_kTotalStars, 4);
    await _prefs.setInt(_kStreakDays, 1);
    await _prefs.setString(_kLastActiveDate, Formatters.isoDate(DateTime.now()));
  }
}
