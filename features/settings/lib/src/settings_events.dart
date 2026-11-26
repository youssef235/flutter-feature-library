import 'package:app_core/app_core.dart';

import 'domain/entities/user_settings.dart';

/// Emitted when the user changes any preference. The host applies theme
/// and locale changes; other features may react to notification or
/// language changes without importing this feature.
final class SettingsUpdated extends AppEvent {
  const SettingsUpdated(this.settings);
  final UserSettings settings;
}
