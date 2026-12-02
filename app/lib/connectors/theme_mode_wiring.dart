import 'package:feature_theme_mode/feature_theme_mode.dart';
import 'package:material_ui/material_ui.dart';

import 'core_connector_base.dart';

/// Optional theme_mode feature: the host maps the choice onto the theme.
/// Mixed in only when theme_mode is composed.
base mixin ThemeModeWiring on PlainCoreConnector {
  @override
  void mountThemeModeEvents() {
    super.mountThemeModeEvents();
    eventBus.on<ThemeModeChanged>().listen((event) {
      onLightChanged(switch (event.mode) {
        AppearanceMode.light => true,
        AppearanceMode.dark => false,
        AppearanceMode.system =>
          WidgetsBinding.instance.platformDispatcher.platformBrightness ==
              Brightness.light,
      });
    });
  }
}
