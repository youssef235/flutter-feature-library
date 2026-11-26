import '../entities/app_notification.dart';

/// A rejected notifications call. [message] is safe to show to the user.
final class NotificationsException implements Exception {
  const NotificationsException(this.message);
  final String message;

  @override
  String toString() => 'NotificationsException: $message';
}

/// Where the inbox comes from.
///
/// The contract mirrors the platform's Spring Boot backend
/// (`GET /api/v1/notifications/{userId}` and
/// `POST /api/v1/notifications/{userId}/read-all`), so
/// [SpringBootNotificationsRepository] is the production implementation
/// and [FakeNotificationsRepository] keeps previews and tests backend-free.
abstract interface class NotificationsRepository {
  /// The user's inbox, newest first.
  Future<List<AppNotification>> fetchNotifications(String userId);

  /// Marks every entry read and returns the updated inbox.
  Future<List<AppNotification>> markAllRead(String userId);
}
