/// The inbox in an English app reads English, the platform's messages too.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_notifications/feature_notifications.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(AppMoney.reset);

  testWidgets('no Arabic letters survive in the English inbox', (tester) async {
    AppMoney.apply(languageCode: 'en');
    final cubit = NotificationsCubit(
      repository: FakeNotificationsRepository(latency: Duration.zero),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.load('u1'));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const NotificationsScreen(strings: NotificationsStrings.en),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final arabic = RegExp(r'[\u0600-\u06FF]');
    final drawn = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .where((s) => arabic.hasMatch(s))
        .toList();
    expect(drawn, isEmpty, reason: 'Arabic platform text in an English inbox');
    expect(find.text('Your order is being prepared'), findsOneWidget);
  });
}
