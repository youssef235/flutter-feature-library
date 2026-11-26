import '../../domain/entities/user_settings.dart';

/// Lifecycle of the settings screen's data.
enum SettingsStatus { initial, loading, ready, saving, error }

/// Everything the presentation layer renders. Widgets read this state and
/// forward user events back to the cubit - nothing else (standing rule 12).
final class SettingsState {
  const SettingsState({
    this.status = SettingsStatus.initial,
    this.settings,
    this.message,
  });

  final SettingsStatus status;
  final UserSettings? settings;

  /// User-safe error text when [status] is [SettingsStatus.error].
  final String? message;

  SettingsState copyWith({
    SettingsStatus? status,
    UserSettings? settings,
    String? message,
  }) =>
      SettingsState(
        status: status ?? this.status,
        settings: settings ?? this.settings,
        message: message,
      );
}
