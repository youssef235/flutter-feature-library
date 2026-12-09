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

    testWidgets('the card keeps the reference measurements', (tester) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpScreen(tester);

      TextStyle styleOf(String text) =>
          tester.widget<Text>(find.text(text)).style!;

      // Section heading 12.5/800, title 13/900, then the two muted lines at
      // 10 and 9, and the code at 11/900 — design/restaurant/ro2.
      final heading = styleOf('صالحة للاستخدام (٣)');
      expect(heading.fontSize, 12.5);
      expect(heading.fontWeight, FontWeight.w800);

      final title = styleOf('خصم ٢٥٪ على أي طلب');
      expect(title.fontSize, 13);
      expect(title.fontWeight, FontWeight.w900);

      expect(styleOf('حد أقصى للخصم ١٠٠ ج — على كل المنيو').fontSize, 11);
      expect(styleOf('صالح حتى الخميس ٢٧ نوفمبر').fontSize, 11);

      final code = styleOf('SHARQ25');
      expect(code.fontSize, 11);
      expect(code.fontWeight, FontWeight.w900);

      // The code panel is the reference's 88 wide strip on the seam.
      final panel = tester.widget<SizedBox>(
        find
            .ancestor(of: find.text('SHARQ25'), matching: find.byType(SizedBox))
            .first,
      );
      expect(panel.width, 88);

      // The card itself carries the language's card radius, not a sharp box.
      final card = tester.widget<Container>(
        find
            .ancestor(
              of: find.text('خصم ٢٥٪ على أي طلب'),
              matching: find.byType(Container),
            )
            .first,
      );
      final decoration = card.decoration! as BoxDecoration;
      expect(
        decoration.borderRadius,
        BorderRadius.circular(MidnightAppRadius.card),
      );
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
