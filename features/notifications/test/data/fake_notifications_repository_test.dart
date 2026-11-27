import 'package:app_core/app_core.dart';
import 'package:feature_notifications/feature_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FakeNotificationsRepository', () {
    test('seeds a realistic inbox for previews', () async {
      final repo = FakeNotificationsRepository(latency: Duration.zero);

      final items = await repo.fetchNotifications('u-1');

      expect(items, isNotEmpty);
      expect(items.every((item) => item.title.isNotEmpty), isTrue);
    });

    test('markAllRead flips every entry and persists the read state', () async {
      final store = InMemoryKeyValueStore();
      final first = FakeNotificationsRepository(
        latency: Duration.zero,
        store: store,
      );

      final after = await first.markAllRead('u-1');

      expect(after.every((item) => item.isRead), isTrue);
      final second = FakeNotificationsRepository(
        latency: Duration.zero,
        store: store,
      );
      final reloaded = await second.fetchNotifications('u-1');
      expect(reloaded.every((item) => item.isRead), isTrue);
    });

    test('seeded entries land in today and yesterday buckets', () async {
      final now = DateTime(2026, 11, 26, 14, 0);
      final repo = FakeNotificationsRepository(
        latency: Duration.zero,
        clock: () => now,
      );

      final items = await repo.fetchNotifications('u-1');

      expect(
        items.any(
          (item) =>
              item.createdAt.day == now.day &&
              item.createdAt.month == now.month,
        ),
        isTrue,
      );
      expect(items.any((item) => item.createdAt.day == now.day - 1), isTrue);
    });
  });
}
