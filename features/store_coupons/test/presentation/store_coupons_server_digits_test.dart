/// A coupon's title and terms are the owner's words: in an English app
/// their digits are English too.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_store_coupons/feature_store_coupons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _arabicIndic = ['\u0660', '\u0661', '\u0662', '\u0663', '\u0664', '\u0665', '\u0666', '\u0667', '\u0668', '\u0669'];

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
  testWidgets("the coupons wallet shows the app's digits", (tester) async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = StoreCouponsCubit(
      repository: FakeStoreCouponsRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.loadFor('u1'));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreCouponsScreen(userId: 'u1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expectNoArabicDigits(tester);
  });
}
