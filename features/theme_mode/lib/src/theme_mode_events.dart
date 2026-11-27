import 'package:app_core/app_core.dart';

import 'theme_mode_config.dart';

/// Emitted when the appearance choice changes (and once on load). The host
/// applies it to the app theme.
final class ThemeModeChanged extends AppEvent {
  const ThemeModeChanged(this.mode, {this.schemaVersion = 1});
  final AppearanceMode mode;
  final int schemaVersion;
}
