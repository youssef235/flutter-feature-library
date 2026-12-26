import 'package:feature_prescription/src/presentation/widgets/prescription_entry_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpCard(
    WidgetTester tester, {
    String? orderNumber,
    VoidCallback? onUpload,
    VoidCallback? onOpenOrders,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PrescriptionEntryCard(
            orderNumber: orderNumber,
            onUpload: onUpload,
            onOpenOrders: onOpenOrders,
          ),
        ),
      ),
    );
  }

  testWidgets('with an order it opens the upload for it', (tester) async {
    var uploaded = 0;
    var orders = 0;
    await pumpCard(
      tester,
      orderNumber: 'SO-1043',
      onUpload: () => uploaded++,
      onOpenOrders: () => orders++,
    );

    expect(find.text('ارفع روشتة'), findsOneWidget);
    expect(find.byKey(const Key('prescription.entry.action')), findsOneWidget);
    expect(find.text('ارفع'), findsOneWidget);

    await tester.tap(find.byKey(const Key('prescription.entry')));
    expect(uploaded, 1);
    expect(orders, 0);
  });

  testWidgets('with no order it says so and points at the orders', (
    tester,
  ) async {
    var uploaded = 0;
    var orders = 0;
    await pumpCard(
      tester,
      onUpload: () => uploaded++,
      onOpenOrders: () => orders++,
    );

    expect(find.textContaining('لا يوجد طلب بعد'), findsOneWidget);
    expect(find.text('طلباتي'), findsOneWidget);

    await tester.tap(find.byKey(const Key('prescription.entry')));
    expect(orders, 1);
    expect(uploaded, 0);
  });
}
