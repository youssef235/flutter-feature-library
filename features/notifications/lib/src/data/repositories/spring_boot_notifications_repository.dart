import 'package:app_core/app_core.dart';

import '../../domain/entities/app_notification.dart';
import '../../domain/entities/push_device.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../dto/app_notification_dto.dart';
import '../dto/push_device_dto.dart';

/// Production repository against the platform's Spring Boot backend.
///
/// Endpoints (relative to the host-configured `ApiClient` base URL):
///  * `GET  /api/v1/notifications/{userId}`
///  * `POST /api/v1/notifications/{userId}/read-all`
///  * `POST /api/v1/notifications/{userId}` (create an entry)
///  * `GET  /api/v1/notifications/{userId}/devices`
///  * `POST /api/v1/notifications/{userId}/devices` (register)
///  * `POST /api/v1/notifications/{userId}/devices/remove`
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
      final json = await _apiClient.getJson('/api/v1/notifications/$userId');
      return AppNotificationDto.listFromEnvelope(json);
    } on ApiException catch (e) {
      throw NotificationsException(e.message);
    }
  }

  @override
  Future<List<AppNotification>> markAllRead(String userId) async {
    try {
      final json = await _apiClient.postJson(
        '/api/v1/notifications/$userId/read-all',
      );
      return AppNotificationDto.listFromEnvelope(json);
    } on ApiException catch (e) {
      throw NotificationsException(e.message);
    }
  }

  @override
  Future<AppNotification> send(
    String userId, {
    required String title,
    required String body,
  }) async {
    try {
      final json = await _apiClient.postJson(
        '/api/v1/notifications/$userId',
        body: {'title': title, 'body': body},
      );
      return AppNotificationDto.fromJson(json).toDomain();
    } on ApiException catch (e) {
      throw NotificationsException(e.message);
    }
  }

  @override
  Future<PushDevices> devices(String userId) async {
    try {
      final json = await _apiClient.getJson(
        '/api/v1/notifications/$userId/devices',
      );
      return PushDeviceDto.devicesFromEnvelope(json);
    } on ApiException catch (e) {
      throw NotificationsException(e.message);
    }
  }

  @override
  Future<PushDevice> registerDevice(
    String userId, {
    required String token,
    required String platform,
  }) async {
    try {
      final json = await _apiClient.postJson(
        '/api/v1/notifications/$userId/devices',
        body: {'token': token, 'platform': platform},
      );
      return PushDeviceDto.fromJson(json).toDomain();
    } on ApiException catch (e) {
      throw NotificationsException(e.message);
    }
  }

  @override
  Future<PushDevices> removeDevice(
    String userId, {
    required String token,
    required String platform,
  }) async {
    try {
      final json = await _apiClient.postJson(
        '/api/v1/notifications/$userId/devices/remove',
        body: {'token': token, 'platform': platform},
      );
      return PushDeviceDto.devicesFromEnvelope(json);
    } on ApiException catch (e) {
      throw NotificationsException(e.message);
    }
  }
}
