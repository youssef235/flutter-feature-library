import 'package:app_core/app_core.dart';

import '../entities/app_notification.dart';
import '../entities/push_device.dart';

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
abstract interface class NotificationsRepository
    implements PushDeviceRegistrar {
  /// The user's inbox, newest first.
  Future<List<AppNotification>> fetchNotifications(String userId);

  /// Marks every entry read and returns the updated inbox.
  Future<List<AppNotification>> markAllRead(String userId);

  /// Creates an inbox entry for the user (owner or a product inside the
  /// platform). Returns the stored entry.
  Future<AppNotification> send(
    String userId, {
    required String title,
    required String body,
  });

  /// The push devices registered for the user, and who sends them.
  Future<PushDevices> devices(String userId);

  /// Registers a push token (`android`/`ios`) and returns the device the
  /// backend stored. The token itself never comes back.
  Future<PushDevice> registerDevice(
    String userId, {
    required String token,
    required String platform,
  });

  /// Removes a token at sign-out and returns the remaining devices.
  Future<PushDevices> removeDevice(
    String userId, {
    required String token,
    required String platform,
  });
}
