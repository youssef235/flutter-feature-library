/// The "الإشعارات" row carries the unread count the notifications feature
/// emits, and drops the badge when the inbox is read.
library;

import 'package:banna_app/shell/more_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _entries = [
  MoreEntry('طلباتي', 'My orders', Icons.receipt_long_rounded, '/store-orders'),
  MoreEntry('الإشعارات', 'Notifications', Icons.notifications_rounded, '/notifications'),
];

void main() {
  tearDown(() => unreadNotificationsCount.value = 0);

  testWidgets('no unread means no badge', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: MoreRows(entries: _entries))),
    );
    expect(find.byKey(const Key('more_notifications.badge')), findsNothing);
  });

  testWidgets('the unread count is drawn on the notifications row only', (
    tester,
  ) async {
    unreadNotificationsCount.value = 3;
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: MoreRows(entries: _entries))),
    );
    final badge = find.byKey(const Key('more_notifications.badge'));
    expect(badge, findsOneWidget);
    // Arabic-Indic digits, like every other count in the app.
    expect(find.descendant(of: badge, matching: find.text('٣')), findsOneWidget);
    // The row that owns it is the inbox, not the orders row.
    expect(
      find.descendant(
        of: find.byKey(const Key('more_/notifications')),
        matching: badge,
      ),
      findsOneWidget,
    );
  });

  testWidgets('reading the inbox clears the badge', (tester) async {
    unreadNotificationsCount.value = 2;
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: MoreRows(entries: _entries))),
    );
    expect(find.byKey(const Key('more_notifications.badge')), findsOneWidget);

    unreadNotificationsCount.value = 0;
    await tester.pump();
    expect(find.byKey(const Key('more_notifications.badge')), findsNothing);
  });
}
