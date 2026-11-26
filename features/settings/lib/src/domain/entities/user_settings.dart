/// App-wide appearance preference, mirrored by the Spring Boot settings
/// module's enum of the same wire values.
enum AppThemeMode { system, light, dark }

/// The signed-in user's app preferences.
final class UserSettings {
  const UserSettings({
    required this.userId,
    required this.themeMode,
    required this.language,
    required this.notificationsEnabled,
  });

  /// Defaults for a user who never saved settings: follow the OS theme,
  /// English, notifications on.
  factory UserSettings.defaults(String userId) => UserSettings(
        userId: userId,
        themeMode: AppThemeMode.system,
        language: 'en',
        notificationsEnabled: true,
      );

  final String userId;
  final AppThemeMode themeMode;

  /// ISO language code the app runs in: `en` or `ar`.
  final String language;

  final bool notificationsEnabled;

  UserSettings copyWith({
    AppThemeMode? themeMode,
    String? language,
    bool? notificationsEnabled,
  }) =>
      UserSettings(
        userId: userId,
        themeMode: themeMode ?? this.themeMode,
        language: language ?? this.language,
        notificationsEnabled:
            notificationsEnabled ?? this.notificationsEnabled,
      );

  @override
  bool operator ==(Object other) =>
      other is UserSettings &&
      other.userId == userId &&
      other.themeMode == themeMode &&
      other.language == language &&
      other.notificationsEnabled == notificationsEnabled;

  @override
  int get hashCode =>
      Object.hash(userId, themeMode, language, notificationsEnabled);
}
