import 'package:app_core/app_core.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus eventBus;
  late MyBookingsCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = MyBookingsCubit(
      repository: FakeMyBookingsRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  Widget host(Widget child) => MaterialApp(
    home: BlocProvider.value(value: cubit, child: child),
  );

  testWidgets('b7 lists the upcoming bookings with actions', (tester) async {
    await tester.runAsync(() => cubit.loadFor('u1'));
    await tester.pumpWidget(
      host(MyBookingsScreen(config: MyBookingsConfig(), userId: 'u1')),
    );
    await tester.pump();
    expect(find.text('حجوزاتي'), findsOneWidget);
    expect(find.text('حلاقة + ذقن — كريم عادل'), findsOneWidget);
    expect(find.text('بكرة'), findsOneWidget);
    expect(find.text('إعادة جدولة'), findsNWidgets(2)); // wired to the host now
    expect(find.text('إلغاء'), findsNWidgets(2));
    await tester.tap(find.text('سابقة'));
    await tester.pump();
    expect(find.text('احجز تاني'), findsNothing);
    expect(find.text('قيمته ★★★★★'), findsOneWidget);
  });

  testWidgets('cancel off hides the cancel buttons', (tester) async {
    await tester.runAsync(() => cubit.loadFor('u1'));
    await tester.pumpWidget(
      host(
        MyBookingsScreen(
          config: MyBookingsConfig(cancelEnabled: false),
          userId: 'u1',
        ),
      ),
    );
    await tester.pump();
    expect(find.text('إلغاء'), findsNothing);
  });

  testWidgets('backing out of the question keeps the booking', (tester) async {
    await tester.runAsync(() => cubit.openDetail('u1', 'bk-1024'));
    await tester.pumpWidget(
      host(MyBookingDetailScreen(config: MyBookingsConfig(), userId: 'u1')),
    );
    await tester.pump();
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إلغاء الحجز'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('رجوع'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(cubit.state.detail!.status, isNot('canceled'));
  });

  testWidgets('b8 detail shows the facts and cancels', (tester) async {
    await tester.runAsync(() => cubit.openDetail('u1', 'bk-1024'));
    await tester.pumpWidget(
      host(MyBookingDetailScreen(config: MyBookingsConfig(), userId: 'u1')),
    );
    await tester.pump();
    expect(find.text('فاضل على ميعادك'), findsOneWidget);
    expect(find.text('BK-1024'), findsOneWidget);
    // The customer's own name and phone sit on the booking, from the server's
    // `customer` block — never an account id.
    expect(find.text('العميل'), findsOneWidget);
    expect(find.text('محمد سيد'), findsOneWidget);
    expect(find.text('التليفون'), findsOneWidget);
    expect(find.text('01012345678'), findsOneWidget);
    expect(find.text('٣٠ ج.م'), findsOneWidget);
    expect(find.text('١٢ ش التحرير، الدقي'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إلغاء الحجز'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));
    // One tap asks first: cancelling is final and has no undo.
    expect(find.text('تلغي الحجز؟'), findsOneWidget);
    expect(cubit.state.detail!.status, isNot('canceled'));
    await tester.tap(find.text('أيوة، الغيه'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));
    expect(cubit.state.detail!.status, 'canceled');
  });
}
