import 'package:feature_notifications/feature_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NotificationConfig', () {
    test('defaults match the module.yaml configuration defaults', () {
      const config = NotificationConfig();
      expect(config.grouping, NotificationGrouping.byDay);
      expect(config.markAllButton, isTrue);
    });

    test('fromMap parses every declared module.yaml value', () {
      expect(
        NotificationConfig.fromMap(const {
          'grouping': 'flat',
          'mark_all_button': 'disabled',
        }),
        const NotificationConfig(
          grouping: NotificationGrouping.flat,
          markAllButton: false,
        ),
      );
      expect(
        NotificationConfig.fromMap(const {'grouping': 'by_day'}).grouping,
        NotificationGrouping.byDay,
      );
      expect(
        NotificationConfig.fromMap(const {
          'mark_all_button': 'enabled',
        }).markAllButton,
        isTrue,
      );
    });

    test('fromMap falls back to defaults for absent keys', () {
      expect(NotificationConfig.fromMap(const {}), const NotificationConfig());
    });

    test('fromMap rejects values outside the declared options', () {
      expect(
        () => NotificationConfig.fromMap(const {'grouping': 'weekly'}),
        throwsArgumentError,
      );
      expect(
        () =>
            NotificationConfig.fromMap(const {'mark_all_button': 'sometimes'}),
        throwsArgumentError,
      );
    });
  });
}
