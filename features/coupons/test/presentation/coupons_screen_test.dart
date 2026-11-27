import 'package:app_core/app_core.dart';
import 'package:feature_coupons/feature_coupons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<CouponsCubit> _pumpScreen(
  WidgetTester tester, {
  CouponsConfig config = const CouponsConfig(),
}) async {
  final cubit = CouponsCubit(
    repository: FakeCouponsRepository(),
    eventBus: EventBus(),
  );
  await cubit.loadFor('u-1');
  await tester.pumpWidget(
    MaterialApp(
      home: BlocProvider.value(
        value: cubit,
        child: CouponsScreen(config: config),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return cubit;
}

void main() {
  group('Coupons screen (ro2)', () {
    testWidgets('renders both sections, codes, and the progress card', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpScreen(tester);
      expect(find.text('الكوبونات والعروض'), findsOneWidget);
      expect(find.text('صالحة للاستخدام (٣)'), findsOneWidget);
      expect(find.text('خصم ٢٥٪ على أي طلب'), findsOneWidget);
      expect(find.text('SHARQ25'), findsOneWidget);
      expect(find.text('منتهية'), findsOneWidget);
      expect(find.text('خصم ٤٠٪ أول طلب'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('قريب من كوبون جديد!'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('قريب من كوبون جديد!'), findsOneWidget);
      expect(find.byKey(const Key('coupons.progress')), findsOneWidget);
      // The expired card has no استخدام button.
      expect(find.byKey(const Key('coupons.use.FIRST40')), findsNothing);
      expect(find.byKey(const Key('coupons.use.SHARQ25')), findsOneWidget);
    });

    testWidgets('استخدام moves the coupon to the expired section', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpScreen(tester);
      await tester.tap(find.byKey(const Key('coupons.use.SWEET2')));
      await tester.pumpAndSettle();

      expect(find.text('صالحة للاستخدام (٢)'), findsOneWidget);
      expect(find.byKey(const Key('coupons.use.SWEET2')), findsNothing);
      expect(find.text('١ + ١ على الحلويات'), findsOneWidget);
    });

    testWidgets('progress_visible=no hides the progress card', (tester) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpScreen(
        tester,
        config: const CouponsConfig(progressVisible: false),
      );
      expect(find.text('قريب من كوبون جديد!'), findsNothing);
      expect(find.byKey(const Key('coupons.progress')), findsNothing);
    });
  });
}
