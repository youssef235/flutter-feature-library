import 'package:app_core/app_core.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FakeSettingsRepository', () {
    test('a user who never saved gets the defaults', () async {
      final repo = FakeSettingsRepository(latency: Duration.zero);

      final settings = await repo.getSettings('u-1');

      expect(settings, UserSettings.defaults('u-1'));
      expect(settings.themeMode, AppThemeMode.system);
      expect(settings.language, 'en');
      expect(settings.notificationsEnabled, isTrue);
    });

    test('saved settings survive a reload through the shared store', () async {
      final store = InMemoryKeyValueStore();
      final first = FakeSettingsRepository(
        latency: Duration.zero,
        store: store,
      );
      await first.saveSettings(
        const UserSettings(
          userId: 'u-1',
          themeMode: AppThemeMode.dark,
          language: 'ar',
          notificationsEnabled: false,
        ),
      );

      final second = FakeSettingsRepository(
        latency: Duration.zero,
        store: store,
      );
      final restored = await second.getSettings('u-1');

      expect(restored.themeMode, AppThemeMode.dark);
      expect(restored.language, 'ar');
      expect(restored.notificationsEnabled, isFalse);
    });

    test('settings are per user', () async {
      final repo = FakeSettingsRepository(latency: Duration.zero);
      await repo.saveSettings(
        UserSettings.defaults('u-1').copyWith(themeMode: AppThemeMode.dark),
      );

      expect((await repo.getSettings('u-2')).themeMode, AppThemeMode.system);
      expect((await repo.getSettings('u-1')).themeMode, AppThemeMode.dark);
    });

    test('saving without a user id is rejected', () {
      final repo = FakeSettingsRepository(latency: Duration.zero);

      expect(
        () => repo.saveSettings(UserSettings.defaults(' ')),
        throwsA(isA<SettingsException>()),
      );
    });
  });
}
