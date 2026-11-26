import '../../domain/entities/app_notification.dart';

/// Wire format of the Spring Boot notifications endpoints. Kept separate
/// from the domain model so backend changes touch exactly one file.
///
/// Entry shape inside the `notifications` array of
/// `GET/POST /api/v1/notifications/{userId}[/read-all]` (camelCase, the
/// platform wire convention):
/// ```json
/// {"id": "n-1", "title": "...", "body": "...",
///  "createdAt": "2026-11-26T05:00:00Z", "read": false}
/// ```
final class AppNotificationDto {
  const AppNotificationDto({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.read,
  });

  factory AppNotificationDto.fromJson(Map<String, dynamic> json) {
    String require(String key) {
      final value = json[key];
      if (value is String && value.isNotEmpty) return value;
      throw FormatException(
          'Malformed notification: missing or empty `$key`.');
    }

    final createdAtRaw = require('createdAt');
    return AppNotificationDto(
      id: require('id'),
      title: require('title'),
      body: require('body'),
      createdAt: DateTime.tryParse(createdAtRaw) ??
          (throw FormatException(
              'Malformed notification: unparseable `createdAt` `$createdAtRaw`.')),
      read: json['read'] is bool
          ? json['read'] as bool
          : throw const FormatException(
              'Malformed notification: `read` must be a boolean.'),
    );
  }

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool read;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'read': read,
      };

  AppNotification toDomain() => AppNotification(
        id: id,
        title: title,
        body: body,
        createdAt: createdAt,
        isRead: read,
      );

  factory AppNotificationDto.fromDomain(AppNotification notification) =>
      AppNotificationDto(
        id: notification.id,
        title: notification.title,
        body: notification.body,
        createdAt: notification.createdAt,
        read: notification.isRead,
      );

  /// Parses the `{"notifications": [...]}` envelope both inbox endpoints
  /// return.
  static List<AppNotification> listFromEnvelope(Map<String, dynamic> json) {
    final items = json['notifications'];
    if (items is! List) {
      throw const FormatException(
          'Malformed notifications response: `notifications` must be an array.');
    }
    return items
        .map((item) =>
            AppNotificationDto.fromJson(item as Map<String, dynamic>)
                .toDomain())
        .toList();
  }
}
