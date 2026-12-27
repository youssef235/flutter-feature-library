import 'package:app_core/app_core.dart';
import 'package:feature_cart/feature_cart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CartScreen', () {
    testWidgets('renders entries, totals and coupon flow like design r5', (
      tester,
    ) async {
      final cubit = CartCubit(
        repository: FakeCartRepository(),
        eventBus: EventBus(),
        config: const CartConfig(deliveryFee: 15),
      );
      await cubit.loadFor('u-1');
      await cubit.addDish(
        itemId: 'i1',
        itemName: 'برجر كلاسيك',
        sizeLabel: 'وسط',
        extraLabels: const ['جبنة زيادة'],
        quantity: 2,
        unitPrice: 125,
      );
      await cubit.addDish(
        itemId: 'i3',
        itemName: 'ميلك شيك لوتس',
        quantity: 1,
        unitPrice: 60,
      );

      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: CartScreen(onAddMore: () {}, onCheckout: () {}),
          ),
        ),
      );

      expect(find.text('السلة'), findsOneWidget);
      expect(find.text('تفريغ'), findsOneWidget);
      expect(find.text('برجر كلاسيك'), findsOneWidget);
      expect(find.text('وسط + جبنة زيادة'), findsOneWidget);
      expect(find.text('المجموع الفرعي'), findsOneWidget);
      expect(find.text('٣١٠ ج.م'), findsWidgets);
      expect(find.text('إتمام الطلب — ٣٢٥ ج.م'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('cart.coupon.field')),
        'FAKE50',
      );
      await tester.tap(find.byKey(const Key('cart.coupon.apply')));
      await tester.pump();
      expect(find.text('كود الخصم هذا غير صحيح.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('cart.coupon.field')),
        'SHARQ25',
      );
      await tester.tap(find.byKey(const Key('cart.coupon.apply')));
      await tester.pump();
      expect(find.text('الخصم (SHARQ25)'), findsOneWidget);
      expect(find.text('إتمام الطلب — ٢٤٧ ج.م'), findsOneWidget);
    });

    testWidgets('empty cart shows the empty state', (tester) async {
      final cubit = CartCubit(
        repository: FakeCartRepository(),
        eventBus: EventBus(),
      );
      await cubit.loadFor('u-2');

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: CartScreen(onAddMore: () {}, onCheckout: () {}),
          ),
        ),
      );

      expect(find.byKey(const Key('cart.empty.title')), findsOneWidget);
      expect(find.text('سلتك فاضية'), findsOneWidget);
      expect(find.byKey(const Key('cart.empty.hint')), findsOneWidget);
      expect(find.text('تفريغ'), findsNothing);
    });
  });
}
