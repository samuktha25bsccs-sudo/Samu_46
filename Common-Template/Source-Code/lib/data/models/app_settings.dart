/// Persisted sensory, accessibility, and caregiver preferences.
class AppSettings {
  const AppSettings({
    this.childName = 'Sam',
    this.isDarkMode = false,
    this.highContrast = false,
    this.soundEnabled = true,
    this.voiceEnabled = false,
    this.reducedMotion = false,
    this.showTimes = true,
    this.caregiverLock = false,
    this.warningSeconds = 60,
    this.focusMode = true,
  });

  final String childName;
  final bool isDarkMode;
  final bool highContrast;
  final bool soundEnabled;
  final bool voiceEnabled;
  final bool reducedMotion;
  final bool showTimes;
  final bool caregiverLock;
  final int warningSeconds;
  final bool focusMode; // true = Now & Next, false = Full Strip

  AppSettings copyWith({
    String? childName,
    bool? isDarkMode,
    bool? highContrast,
    bool? soundEnabled,
    bool? voiceEnabled,
    bool? reducedMotion,
    bool? showTimes,
    bool? caregiverLock,
    int? warningSeconds,
    bool? focusMode,
  }) {
    return AppSettings(
      childName: childName ?? this.childName,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      highContrast: highContrast ?? this.highContrast,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      voiceEnabled: voiceEnabled ?? this.voiceEnabled,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      showTimes: showTimes ?? this.showTimes,
      caregiverLock: caregiverLock ?? this.caregiverLock,
      warningSeconds: warningSeconds ?? this.warningSeconds,
      focusMode: focusMode ?? this.focusMode,
    );
  }
}
