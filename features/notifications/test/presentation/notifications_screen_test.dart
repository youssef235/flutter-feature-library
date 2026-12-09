import 'package:app_core/app_core.dart';
import 'package:feature_notifications/feature_notifications.dart';
import 'package:feature_notifications/src/presentation/widgets/notification_list.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Screen-level proof that the mounted [NotificationConfig] shapes the
/// inbox UI, per rule 9 (typed options at mount time).
void main() {
  Future<NotificationsFeature> pumpScreen(
    WidgetTester tester,
    NotificationConfig config,
  ) async {
    final feature =
        NotificationsFeature(
          config: config,
          repository: FakeNotificationsRepository(latency: Duration.zero),
        )..init(
          FeatureContext(
            eventBus: EventBus(),
            storage: InMemoryKeyValueStore(),
          ),
        );
    final builder = feature.routes[NotificationsFeature.notificationsRoute]!;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Builder(builder: builder),
      ),
    );
    await feature.loadFor('u-1');
    await tester.pumpAndSettle();
    return feature;
  }

  testWidgets('the back button names itself in Arabic', (tester) async {
    // Flutter's default is a tooltip that says «Back» inside an Arabic app.
    final feature =
        NotificationsFeature(
          repository: FakeNotificationsRepository(latency: Duration.zero),
        )..init(
          FeatureContext(
            eventBus: EventBus(),
            storage: InMemoryKeyValueStore(),
          ),
        );
    await feature.loadFor('u-1');
    final builder = feature.routes[NotificationsFeature.notificationsRoute]!;
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light(), home: const Scaffold()),
    );
    tester.state<NavigatorState>(find.byType(Navigator)).push(
      MaterialPageRoute<void>(builder: builder),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('رجوع'), findsOneWidget);
    expect(find.byTooltip('Back'), findsNothing);
  });

  testWidgets('default config groups by day and shows mark-all', (
    tester,
  ) async {
    await pumpScreen(tester, const NotificationConfig());

    expect(find.text('الإشعارات'), findsOneWidget);
    expect(
      find.byKey(const Key('notifications.section.اليوم')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('notifications.section.أمس')), findsOneWidget);
    expect(find.byKey(const Key('notifications.markAllRead')), findsOneWidget);
  });

  testWidgets('flat grouping shows entries without day headers', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const NotificationConfig(grouping: NotificationGrouping.flat),
    );

    expect(find.byKey(const Key('notifications.section.اليوم')), findsNothing);
    expect(find.byType(NotificationTile), findsWidgets);
  });

  testWidgets('mark-all hides once everything is read', (tester) async {
    await pumpScreen(tester, const NotificationConfig());

    await tester.tap(find.byKey(const Key('notifications.markAllRead')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('notifications.markAllRead')), findsNothing);
  });

  testWidgets('disabled mark_all_button never shows the action', (
    tester,
  ) async {
    await pumpScreen(tester, const NotificationConfig(markAllButton: false));

    expect(find.byKey(const Key('notifications.markAllRead')), findsNothing);
  });

  group('display helpers', () {
    final now = DateTime(2026, 11, 26, 14, 30);

    test('relativeTimeAr renders minutes, hours, yesterday and dates', () {
      expect(
        relativeTimeAr(now.subtract(const Duration(minutes: 5)), now),
        'قبل 5 د',
      );
      expect(
        relativeTimeAr(now.subtract(const Duration(hours: 3)), now),
        'قبل 3 س',
      );
      expect(relativeTimeAr(DateTime(2026, 11, 25, 21, 12), now), 'أمس');
      expect(relativeTimeAr(DateTime(2026, 11, 20, 9, 0), now), '2026/11/20');
    });

    test('dayLabelAr labels today, yesterday and older dates', () {
      expect(dayLabelAr(now, now), 'اليوم');
      expect(dayLabelAr(DateTime(2026, 11, 25), now), 'أمس');
      expect(dayLabelAr(DateTime(2026, 11, 20), now), '2026/11/20');
    });

    test('groupByDay keeps order inside stable day sections', () {
      final items = [
        AppNotification(
          id: '1',
          title: 'a',
          body: 'b',
          createdAt: now,
          isRead: false,
        ),
        AppNotification(
          id: '2',
          title: 'a',
          body: 'b',
          createdAt: now.subtract(const Duration(hours: 2)),
          isRead: false,
        ),
        AppNotification(
          id: '3',
          title: 'a',
          body: 'b',
          createdAt: DateTime(2026, 11, 25, 21, 0),
          isRead: false,
        ),
      ];

      final sections = groupByDay(items, now);

      expect(sections.length, 2);
      expect(sections[0].label, 'اليوم');
      expect(sections[0].items.map((i) => i.id), ['1', '2']);
      expect(sections[1].label, 'أمس');
      expect(sections[1].items.single.id, '3');
    });
  });
}
