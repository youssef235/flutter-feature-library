/// The orders list in an English app reads English, the server's labels too.
///
/// The platform writes its own date and count lines ("النهاردة — التوصيل
/// المتوقع ٢٨ نوفمبر", "أمبارح — ٢ منتج"). Those are platform text, so they
/// translate; a shop's own words would stay as written.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_store_orders/feature_store_orders.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(AppMoney.reset);

  testWidgets('no Arabic letters survive on the English orders list', (
    tester,
  ) async {
    AppMoney.apply(languageCode: 'en');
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

    final arabic = RegExp(r'[\u0600-\u06FF]');
    final drawn = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .where((s) => arabic.hasMatch(s))
        .toList();
    expect(drawn, isEmpty, reason: 'Arabic platform text on an English screen');

    // And the platform's own lines did translate, not disappear.
    expect(find.textContaining('Expected delivery'), findsWidgets);
    expect(find.textContaining('items'), findsWidgets);
  });
}
