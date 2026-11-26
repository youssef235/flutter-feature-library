import 'package:app_core/app_core.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_catalog/src/presentation/screens/dish_detail_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DishDetailScreen', () {
    testWidgets('customization updates the live total and adds to cart',
        (tester) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final eventBus = EventBus();
      final cubit = CatalogCubit(
          repository: const FakeCatalogRepository(), eventBus: eventBus);
      await cubit.load(FakeCatalogRepository.demoRestaurantId);
      cubit.openItem('item-classic-burger');
      final events = <DishAddedToCart>[];
      final sub = eventBus.on<DishAddedToCart>().listen(events.add);
      var added = false;

      await tester.pumpWidget(MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: DishDetailScreen(onAdded: () => added = true),
        ),
      ));

      expect(find.text('تفاصيل الطبق'), findsOneWidget);
      expect(find.text('إجباري'), findsOneWidget);
      expect(find.text('اختياري'), findsOneWidget);
      expect(find.text('إضافة للسلة — ٨٥ ج'), findsOneWidget);

      await tester.tap(find.byKey(const Key('catalog.size.size-l')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('catalog.extra.extra-bacon')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('catalog.quantity.plus')));
      await tester.pump();

      expect(find.text('إضافة للسلة — ٢٥٦ ج'), findsOneWidget);

      await tester.tap(find.byKey(const Key('catalog.addToCart')));
      await tester.pump();

      expect(added, isTrue);
      expect(events, hasLength(1));
      expect(events.single.totalPrice, 256);
      expect(events.single.quantity, 2);
      // No await on cancel: awaiting a broadcast subscription's cancel
      // hangs inside the widget-test fake zone.
      sub.cancel();
    });
  });
}
