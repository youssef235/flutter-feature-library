/// Stored server text keeps its words and takes the app's digits.
///
/// Each tracking step's name, line and time is the server's words. In an
/// English app their digits are English too.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_store_orders/feature_store_orders.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _arabicIndic = ['\u0660', '\u0661', '\u0662', '\u0663', '\u0664', '\u0665', '\u0666', '\u0667', '\u0668', '\u0669'];

/// Every word on screen, checked for a digit the app's language would not use.
void expectNoArabicDigits(WidgetTester tester) {
  final texts = tester
      .widgetList<Text>(find.byType(Text))
      .map((t) => t.data ?? '')
      .where((d) => d.isNotEmpty)
      .toList();
  expect(texts, isNotEmpty);
  for (final text in texts) {
    for (final digit in _arabicIndic) {
      expect(
        text.contains(digit),
        isFalse,
        reason: '\u00ab$text\u00bb still shows the Arabic-Indic digit $digit',
      );
    }
  }
}

void main() {
  testWidgets('order tracking shows the app\'s digits', (tester) async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = StoreOrdersCubit(
      repository: FakeStoreOrdersRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.openTracking('u1', 'SO-2841'));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
        child: const StoreTrackingScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expectNoArabicDigits(tester);
  });

  testWidgets('the tracking number keeps Latin digits in the Arabic app', (
    tester,
  ) async {
    // An identifier the customer reads out and types into a courier's site:
    // it cannot change shape between the two languages.
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = StoreOrdersCubit(
      repository: FakeStoreOrdersRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.openTracking('u1', 'SO-2841'));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreTrackingScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('447821930'), findsOneWidget);
    expect(find.textContaining('٤٤٧٨٢١٩٣٠'), findsNothing);
  });

  testWidgets("the orders list shows the app's digits", (tester) async {
    // Each order's status word and expected-delivery line are the server's.
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = StoreOrdersCubit(
      repository: FakeStoreOrdersRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.loadFor('u1'));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreOrdersScreen(userId: 'u1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expectNoArabicDigits(tester);
  });
}
