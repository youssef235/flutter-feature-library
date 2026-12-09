import 'package:app_core/app_core.dart';
import 'package:feature_loyalty/feature_loyalty.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<LoyaltyCubit> _pumpScreen(
  WidgetTester tester, {
  LoyaltyConfig config = const LoyaltyConfig(),
}) async {
  final cubit = LoyaltyCubit(
    repository: FakeLoyaltyRepository(),
    eventBus: EventBus(),
  );
  await cubit.loadFor('u-1');
  await tester.pumpWidget(
    MaterialApp(
      home: BlocProvider.value(
        value: cubit,
        child: LoyaltyScreen(config: config),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return cubit;
}

void main() {
  group('Loyalty screen (ro3)', () {
    testWidgets('the screen keeps the reference measurements', (tester) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpScreen(tester);

      TextStyle styleOf(String text) =>
          tester.widget<Text>(find.text(text)).style!;

      // design/restaurant/ro3: 30/900 balance, 11 label, 10/800 tier chip,
      // 11/800 progress line, 12.5/800 section heading.
      final points = styleOf('٧٢٠');
      expect(points.fontSize, 30);
      expect(points.fontWeight, FontWeight.w900);

      expect(styleOf('نقطة متاحة').fontSize, 11);

      final tier = styleOf('العضوية الذهبية');
      expect(tier.fontSize, 11);
      expect(tier.fontWeight, FontWeight.w800);

      final progress = styleOf('باقي ٢٨٠ نقطة للمستوى البلاتينية');
      expect(progress.fontSize, 11);
      expect(progress.fontWeight, FontWeight.w800);

      final heading = styleOf('استبدل نقاطك');
      expect(heading.fontSize, 12.5);
      expect(heading.fontWeight, FontWeight.w800);

      // The hero is a card of the language, not a sharp box.
      final hero = tester.widget<Container>(
        find
            .ancestor(
              of: find.text('نقطة متاحة'),
              matching: find.byType(Container),
            )
            .first,
      );
      final decoration = hero.decoration! as BoxDecoration;
      expect(
        decoration.borderRadius,
        BorderRadius.circular(MidnightAppRadius.card),
      );
    });

    testWidgets('renders hero, tier progress, rewards and history', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpScreen(tester);
      expect(find.text('نقاط الولاء'), findsOneWidget);
      expect(find.byKey(const Key('loyalty.points')), findsOneWidget);
      expect(find.text('٧٢٠'), findsOneWidget);
      expect(find.text('نقطة متاحة'), findsOneWidget);
      expect(find.text('العضوية الذهبية'), findsOneWidget);
      expect(find.text('باقي ٢٨٠ نقطة للمستوى البلاتينية'), findsOneWidget);
      expect(find.byKey(const Key('loyalty.tierProgress')), findsOneWidget);
      expect(find.text('استبدل نقاطك'), findsOneWidget);
      expect(find.text('خصم ٢٥ ج على طلبك'), findsOneWidget);
      expect(find.text('٥٠٠ نقطة'), findsOneWidget);
      expect(find.text('مقفلة'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('آخر الحركات'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('آخر الحركات'), findsOneWidget);
      expect(find.text('+٣٠'), findsOneWidget);
      expect(find.text('-٥٠٠'), findsOneWidget);
    });

    testWidgets('the progress bar announces its progress in Arabic digits', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final handle = tester.ensureSemantics();
      await _pumpScreen(tester);
      // Flutter's own progress semantics print a bare Latin percentage.
      expect(
        find.bySemanticsLabel(RegExp(r'تقدّمك للمستوى [٠-٩]+٪')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('redeem flow: confirm dialog deducts and updates the hero', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpScreen(tester);
      await tester.tap(find.byKey(const Key('loyalty.reward.DISCOUNT25')));
      await tester.pumpAndSettle();
      expect(find.text('استبدال النقاط'), findsOneWidget);

      await tester.tap(find.byKey(const Key('loyalty.confirmRedeem')));
      await tester.pumpAndSettle();
      expect(find.text('٢٢٠'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('استبدال: خصم ٢٥ ج على طلبك'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('استبدال: خصم ٢٥ ج على طلبك'), findsOneWidget);
    });

    testWidgets('redeem_enabled=no makes reward rows inert', (tester) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpScreen(
        tester,
        config: const LoyaltyConfig(redeemEnabled: false),
      );
      await tester.tap(find.byKey(const Key('loyalty.reward.DISCOUNT25')));
      await tester.pumpAndSettle();
      expect(find.text('استبدال النقاط'), findsNothing);
    });

    testWidgets('the locked row never opens the dialog', (tester) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpScreen(tester);
      await tester.tap(find.byKey(const Key('loyalty.reward.FREE_MEAL')));
      await tester.pumpAndSettle();
      expect(find.text('استبدال النقاط'), findsNothing);
    });
  });
}
