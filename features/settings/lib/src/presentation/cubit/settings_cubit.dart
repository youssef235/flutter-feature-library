import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/user_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../settings_events.dart';
import 'settings_state.dart';

/// Owns the settings feature's state: the loaded preferences and every
/// side effect (loading, saving, event emission). Widgets stay pure.
final class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({
    required SettingsRepository repository,
    required EventBus eventBus,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const SettingsState());

  final SettingsRepository _repository;
  final EventBus _eventBus;

  /// Loads the settings of the signed-in user. Defaults materialize for a
  /// user who never saved any, so the screen always has data to render.
  Future<void> load(String userId) async {
    emit(state.copyWith(status: SettingsStatus.loading));
    try {
      final settings = await _repository.getSettings(userId);
      emit(SettingsState(status: SettingsStatus.ready, settings: settings));
      // The saved appearance belongs to the user, not to this session: the
      // host has to apply it on load, the same way it applies a change. A
      // saved "داكن" used to open light until the picker was touched again.
      _eventBus.emit(SettingsUpdated(settings));
    } on Exception catch (error) {
      emit(
        SettingsState(status: SettingsStatus.error, message: _describe(error)),
      );
    }
  }

  Future<void> setThemeMode(AppThemeMode mode) =>
      _update((s) => s.copyWith(themeMode: mode));

  Future<void> setLanguage(String language) =>
      _update((s) => s.copyWith(language: language));

  Future<void> setNotificationsEnabled(bool enabled) =>
      _update((s) => s.copyWith(notificationsEnabled: enabled));

  /// Persists a change and emits [SettingsUpdated] on the shared bus so
  /// the host applies it (theme, locale) and other features can react.
  Future<void> _update(UserSettings Function(UserSettings) change) async {
    final current = state.settings;
    if (current == null) return;
    emit(state.copyWith(status: SettingsStatus.saving));
    try {
      final saved = await _repository.saveSettings(change(current));
      _eventBus.emit(SettingsUpdated(saved));
      emit(SettingsState(status: SettingsStatus.ready, settings: saved));
    } on SettingsException catch (error) {
      // Keep the last good settings on screen; surface the failure.
      emit(
        SettingsState(
          status: SettingsStatus.error,
          settings: current,
          message: error.message,
        ),
      );
    }
  }

  String _describe(Exception error) => error is SettingsException
      ? error.message
      : 'Settings are unavailable right now.';
}
