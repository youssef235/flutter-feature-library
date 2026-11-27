import 'package:feature_notifications/feature_notifications.dart';
import 'package:feature_notifications/src/data/dto/app_notification_dto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppNotificationDto', () {
    test('round-trips through the camelCase wire shape', () {
      final notification = AppNotification(
        id: 'n-1',
        title: 'عنوان',
        body: 'نص',
        createdAt: DateTime.utc(2026, 11, 26, 5, 30),
        isRead: false,
      );

      final decoded = AppNotificationDto.fromJson(
        AppNotificationDto.fromDomain(notification).toJson(),
      );

      expect(decoded.toDomain(), notification);
      expect(decoded.createdAt.isUtc, isTrue);
    });

    test('listFromEnvelope parses the notifications array', () {
      final items = AppNotificationDto.listFromEnvelope({
        'notifications': [
          {
            'id': 'n-1',
            'title': 'T',
            'body': 'B',
            'createdAt': '2026-11-26T05:30:00Z',
            'read': false,
          },
        ],
      });

      expect(items.single.id, 'n-1');
      expect(items.single.isRead, isFalse);
    });

    test('malformed entries are rejected with a clear error', () {
      expect(
        () => AppNotificationDto.fromJson(const {'id': 'n-1'}),
        throwsFormatException,
      );
      expect(
        () => AppNotificationDto.listFromEnvelope(const {'items': []}),
        throwsFormatException,
      );
      expect(
        () => AppNotificationDto.fromJson(const {
          'id': 'n-1',
          'title': 'T',
          'body': 'B',
          'createdAt': 'not-a-date',
          'read': false,
        }),
        throwsFormatException,
      );
    });
  });
}
