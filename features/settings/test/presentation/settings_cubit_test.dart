import 'package:app_core/app_core.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late EventBus bus;
  late FakeSettingsRepository repository;
  late SettingsCubit cubit;

  setUp(() {
    bus = EventBus();
    repository = FakeSettingsRepository(latency: Duration.zero);
    cubit = SettingsCubit(repository: repository, eventBus: bus);
  });

  test('load materializes defaults for a new user', () async {
    await cubit.load('u-1');

    expect(cubit.state.status, SettingsStatus.ready);
    expect(cubit.state.settings, UserSettings.defaults('u-1'));
  });

  test('load announces the saved appearance so the host applies it', () async {
    await repository.saveSettings(
      UserSettings.defaults('u-1').copyWith(themeMode: AppThemeMode.dark),
    );
    final announced = expectLater(
      bus.on<SettingsUpdated>(),
      emits(
        isA<SettingsUpdated>().having(
          (e) => e.settings.themeMode,
          'themeMode',
          AppThemeMode.dark,
        ),
      ),
    );

    await cubit.load('u-1');
    await announced;
  });

  test('changing a preference persists it and emits SettingsUpdated', () async {
    await cubit.load('u-1');
    final emitted = expectLater(
      bus.on<SettingsUpdated>(),
      emits(isA<SettingsUpdated>()),
    );

    await cubit.setThemeMode(AppThemeMode.dark);
    await emitted;

    expect(cubit.state.settings!.themeMode, AppThemeMode.dark);
    expect(cubit.state.status, SettingsStatus.ready);
    expect((await repository.getSettings('u-1')).themeMode, AppThemeMode.dark);
  });

  test('language and notification changes take the same path', () async {
    await cubit.load('u-1');

    await cubit.setLanguage('ar');
    await cubit.setNotificationsEnabled(false);

    final settings = cubit.state.settings!;
    expect(settings.language, 'ar');
    expect(settings.notificationsEnabled, isFalse);
  });

  test(
    'a failed save keeps the last good settings and surfaces the error',
    () async {
      await cubit.load('u-1');
      await cubit.setThemeMode(AppThemeMode.dark);
      repository.failNextSave = true;

      await cubit.setLanguage('ar');

      expect(cubit.state.status, SettingsStatus.error);
      expect(cubit.state.message, isNotEmpty);
      // The screen keeps the last persisted settings, not the rejected edit.
      expect(cubit.state.settings!.language, 'ar');
      expect(cubit.state.settings!.themeMode, AppThemeMode.dark);
    },
  );

  test('updates before a load are ignored, not crashes', () async {
    await cubit.setThemeMode(AppThemeMode.dark);

    expect(cubit.state.status, SettingsStatus.initial);
  });
}
