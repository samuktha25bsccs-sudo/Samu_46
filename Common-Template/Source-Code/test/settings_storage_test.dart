import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:autiroutine/data/models/app_settings.dart';
import 'package:autiroutine/data/preferences/settings_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SettingsStorage preferences', () {
    test('defaults to incomplete and persists completion', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await SettingsStorage.create();

      expect(storage.onboardingComplete, isFalse);

      await storage.setOnboardingComplete();

      expect(storage.onboardingComplete, isTrue);
    });

    test('persists high contrast preference', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = await SettingsStorage.create();

      await storage.saveSettings(const AppSettings(highContrast: true));

      expect(storage.loadSettings().highContrast, isTrue);
    });
  });
}
