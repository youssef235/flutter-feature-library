/// A booking number is an identifier the customer reads out and types, so its
/// digits stay Latin in both languages: an Arabic app shows «BK-1024», never
/// «BK-١٠٢٤».
library;

import 'package:app_core/app_core.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _booking = MyBooking(
  id: 'bk-1024',
  number: 'BK-١٠٢٤',
  serviceName: 'حلاقة + ذقن',
  specialistName: 'كريم عادل',
  venueName: 'صالون إليجانس — الدقي',
  whenLabel: 'الجمعة ٢٧ نوفمبر — ٦:٠٠ م',
  status: 'confirmed',
  payNowEgp: 30,
  remainingEgp: 0,
  customerName: 'محمد سيد',
  customerPhone: '01012345678',
);

final class _OneBookingRepository implements MyBookingsRepository {
  @override
  Future<List<MyBooking>> list(String userId) async => const [_booking];

  @override
  Future<MyBooking> detail(String userId, String bookingId) async => _booking;

  @override
  Future<MyBooking> cancel(String userId, String bookingId) async => _booking;
}

void main() {
  testWidgets('the booking number reads Latin digits in an Arabic app', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => AppMoney.language = AppLanguage.arabicEgypt);
    AppMoney.language = AppLanguage.arabicEgypt;

    final eventBus = EventBus();
    addTearDown(eventBus.dispose);
    final cubit = MyBookingsCubit(
      repository: _OneBookingRepository(),
      eventBus: eventBus,
    );
    await tester.runAsync(() => cubit.openDetail('u1', 'bk-1024'));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: MyBookingDetailScreen(config: MyBookingsConfig(), userId: 'u1'),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('BK-1024'), findsOneWidget);
    expect(find.text('BK-١٠٢٤'), findsNothing);
  });
}
