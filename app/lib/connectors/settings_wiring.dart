import 'package:feature_settings/feature_settings.dart';
import 'package:material_ui/material_ui.dart';

import 'core_connector_base.dart';

/// The settings feature emits; the host applies theme and locale. Mixed into
/// the core connector only when settings is composed, so an app without it
/// imports no settings code (feature composition).
base mixin SettingsWiring on PlainCoreConnector {
  @override
  void mountSettingsEvents() {
    super.mountSettingsEvents();
    eventBus.on<SettingsUpdated>().listen((event) {
      onSettingsApplied(switch (event.settings.themeMode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      }, Locale(event.settings.language));
    });
  }
}
