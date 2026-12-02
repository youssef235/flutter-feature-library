import 'core_connector_base.dart';
import 'profile_wiring.dart';
import 'settings_wiring.dart';
import 'theme_mode_wiring.dart';

/// [PlainCoreConnector] plus the profile, settings and theme_mode wiring: the
/// full set (the builder app and the platform preview). A generated app
/// mounts the `AppCoreConnector` of core_choice.g.dart instead, which mixes
/// in only the wiring of the features it composed.
final class CoreConnector extends PlainCoreConnector
    with ProfileWiring, SettingsWiring, ThemeModeWiring {
  CoreConnector({
    required super.eventBus,
    required super.features,
    required super.apiClient,
    required super.navigator,
    required super.onSessionStarted,
    required super.onSessionEnding,
    required super.onSessionEnded,
    required super.onSettingsApplied,
    required super.onLightChanged,
    super.embedded,
  });
}
