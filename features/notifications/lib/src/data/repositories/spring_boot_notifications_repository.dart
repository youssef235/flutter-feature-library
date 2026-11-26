import 'package:app_core/app_core.dart';

import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../dto/app_notification_dto.dart';

/// Production repository against the platform's Spring Boot backend.
///
/// Endpoints (relative to the host-configured `ApiClient` base URL):
///  * `GET  /api/v1/notifications/{userId}`
///  * `POST /api/v1/notifications/{userId}/read-all`
///
/// Both return the `{"notifications": [...]}` envelope of
/// [AppNotificationDto] entries on success and a Spring error body
/// `{"message": ...}` on failure, which the core `ApiClient` surfaces.
final class SpringBootNotificationsRepository
    implements NotificationsRepository {
  SpringBootNotificationsRepository({required ApiClient apiClient})
      : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<List<AppNotification>> fetchNotifications(String userId) async {
    try {
      final json =
          await _apiClient.getJson('/api/v1/notifications/$userId');
      return AppNotificationDto.listFromEnvelope(json);
    } on ApiException catch (e) {
      throw NotificationsException(e.message);
    }
  }

  @override
  Future<List<AppNotification>> markAllRead(String userId) async {
    try {
      final json = await _apiClient
          .postJson('/api/v1/notifications/$userId/read-all');
      return AppNotificationDto.listFromEnvelope(json);
    } on ApiException catch (e) {
      throw NotificationsException(e.message);
    }
  }
}
