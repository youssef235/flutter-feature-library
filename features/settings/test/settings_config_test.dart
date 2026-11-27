import 'package:feature_settings/feature_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SettingsConfig', () {
    test('defaults match the module.yaml configuration defaults', () {
      const config = SettingsConfig();
      expect(config.languages, LanguageOptions.enAr);
      expect(config.themePicker, isTrue);
      expect(config.notificationsToggle, isTrue);
    });

    test('fromMap parses every declared module.yaml value', () {
      expect(
        SettingsConfig.fromMap(const {
          'languages': 'en_only',
          'theme_picker': 'disabled',
          'notifications_toggle': 'disabled',
        }),
        const SettingsConfig(
          languages: LanguageOptions.enOnly,
          themePicker: false,
          notificationsToggle: false,
        ),
      );
      expect(
        SettingsConfig.fromMap(const {'languages': 'en_ar'}).languages,
        LanguageOptions.enAr,
      );
      expect(
        SettingsConfig.fromMap(const {'theme_picker': 'enabled'}).themePicker,
        isTrue,
      );
    });

    test('fromMap falls back to defaults for absent keys', () {
      expect(SettingsConfig.fromMap(const {}), const SettingsConfig());
    });

    test('fromMap rejects values outside the declared options', () {
      expect(
        () => SettingsConfig.fromMap(const {'languages': 'fr'}),
        throwsArgumentError,
      );
      expect(
        () => SettingsConfig.fromMap(const {'theme_picker': 'maybe'}),
        throwsArgumentError,
      );
      expect(
        () => SettingsConfig.fromMap(const {'notifications_toggle': 'loud'}),
        throwsArgumentError,
      );
    });
  });
}
