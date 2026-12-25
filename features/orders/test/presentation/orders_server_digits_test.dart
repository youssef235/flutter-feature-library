/// Stored server text keeps its words and takes the app's digits.
///
/// An order's line names and its placed label are the server's words. In an
/// English app their digits are English too.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _arabicIndic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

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
        reason: '«$text» still shows the Arabic-Indic digit $digit',
      );
    }
  }
}

void main() {
  testWidgets("the order detail shows the app's digits", (tester) async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bus = EventBus();
    addTearDown(bus.dispose);
    final cubit = OrdersCubit(repository: FakeOrdersRepository(), eventBus: bus);
    addTearDown(cubit.close);
    await tester.runAsync(() => cubit.loadFor('u-1'));
    cubit.selectOrder(
      Order(
        id: 1043,
        restaurantName: 'مطعم الشرق',
        lines: const [
          OrderLine(itemName: 'بيتزا ٣٠ سم', quantity: 2),
          OrderLine(itemName: 'برجر كلاسيك', quantity: 1),
        ],
        status: OrderStatus.delivered,
        total: 250,
        paymentLabel: 'الدفع عند الاستلام',
        addressLabel: 'المنزل',
        placedAt: DateTime(2026, 11, 24, 21, 12),
        placedLabel: 'النهاردة، ٩:١٢ م',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: OrderDetailScreen(onTrack: () {}),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expectNoArabicDigits(tester);
  });

  test("a line's name takes the app's digits, its quantity the app's count", () {
    // Every surface that names a dish goes through this label: the detail,
    // the card's summary line and the checkout.
    addTearDown(AppMoney.reset);
    const line = OrderLine(itemName: 'بيتزا ٣٠ سم', quantity: 2);

    AppMoney.reset();
    expect(line.label, 'بيتزا ٣٠ سم ×٢');

    AppMoney.apply(languageCode: 'en');
    expect(line.label, 'بيتزا 30 سم ×2');
  });
}
