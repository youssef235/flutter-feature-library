import 'package:app_core/app_core.dart';
import 'package:feature_store_coupons/feature_store_coupons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus eventBus;
  late StoreCouponsCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = StoreCouponsCubit(
      repository: FakeStoreCouponsRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  Future<void> pumpIt(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: BlocProvider.value(
        value: cubit,
        child: const StoreCouponsScreen(userId: 'u1'),
      ),
    ),
  );

  testWidgets('the wallet renders both design sections', (tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));
    await pumpIt(tester);
    await tester.pump();

    expect(find.text('الكوبونات'), findsOneWidget);
    expect(find.text('متاحة ليك'), findsOneWidget);
    expect(find.text('٣٠٪'), findsOneWidget);
    expect(find.text('SEASON30'), findsOneWidget);
    expect(find.text('مجاني'), findsOneWidget);
    expect(find.text('استخدام'), findsNWidgets(3));
    expect(find.text('اتستخدمتها قبل كده'), findsOneWidget);
    expect(find.text('منتهي'), findsOneWidget);
    expect(find.text('مستخدم'), findsOneWidget);
  });

  testWidgets('using a coupon removes its button', (tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));
    await pumpIt(tester);
    await tester.pump();

    await tester.runAsync(() => cubit.use('u1', 'SEASON30'));
    await pumpIt(tester);
    await tester.pump();

    expect(find.text('استخدام'), findsNWidgets(2));
    // The used card moved into the history section, which the shorter
    // list now brings into view.
    expect(find.text('SEASON30'), findsOneWidget);
    expect(find.text('اتستخدمتها قبل كده'), findsOneWidget);
    expect(find.text('مستخدم'), findsNWidgets(2));
  });
}
