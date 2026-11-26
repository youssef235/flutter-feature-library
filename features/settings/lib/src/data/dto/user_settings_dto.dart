import '../../domain/entities/user_settings.dart';

/// Wire format of the Spring Boot settings endpoints. Kept separate from
/// the domain model so backend changes touch exactly one file.
///
/// Body of `GET/PUT /api/v1/settings/{userId}` (camelCase, the platform
/// wire convention):
/// ```json
/// {"userId": "u-1", "themeMode": "system",
///  "language": "en", "notificationsEnabled": true}
/// ```
final class UserSettingsDto {
  const UserSettingsDto({
    required this.userId,
    required this.themeMode,
    required this.language,
    required this.notificationsEnabled,
  });

  factory UserSettingsDto.fromJson(Map<String, dynamic> json) {
    String require(String key) {
      final value = json[key];
      if (value is String && value.isNotEmpty) return value;
      throw FormatException(
          'Malformed settings response: missing or empty `$key`.');
    }

    return UserSettingsDto(
      userId: require('userId'),
      themeMode: require('themeMode'),
      language: require('language'),
      notificationsEnabled: json['notificationsEnabled'] is bool
          ? json['notificationsEnabled'] as bool
          : throw const FormatException(
              'Malformed settings response: `notificationsEnabled` must be a boolean.'),
    );
  }

  final String userId;

  /// `system` | `light` | `dark`.
  final String themeMode;
  final String language;
  final bool notificationsEnabled;

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'themeMode': themeMode,
        'language': language,
        'notificationsEnabled': notificationsEnabled,
      };

  UserSettings toDomain() => UserSettings(
        userId: userId,
        themeMode: AppThemeMode.values.asNameMap()[themeMode] ??
            (throw FormatException(
                'Malformed settings response: unknown themeMode `$themeMode`.')),
        language: language,
        notificationsEnabled: notificationsEnabled,
      );

  factory UserSettingsDto.fromDomain(UserSettings settings) =>
      UserSettingsDto(
        userId: settings.userId,
        themeMode: settings.themeMode.name,
        language: settings.language,
        notificationsEnabled: settings.notificationsEnabled,
      );
}
