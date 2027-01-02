/// The detail screen draws the server's words (the date label, the venue, the
/// customer's name, the address), so an English app reads their Arabic-Indic
/// digits as Latin.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _booking = MyBooking(
  id: 'bk-1024',
  number: 'BK-1024',
  serviceName: 'كشف أسنان',
  specialistName: 'د. مريم سعيد',
  venueName: 'فرع ٢ — المهندسين',
  whenLabel: 'الأحد ٣ يناير — ٨:٠٠ مساءً',
  status: 'confirmed',
  payNowEgp: 0,
  remainingEgp: 300,
  customerName: 'محمد ٢ سيد',
  customerPhone: '01012345678',
  address: '٥ شارع الجيزة',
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
  testWidgets('the detail screen reads server digits in the app language', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => AppMoney.language = AppLanguage.arabicEgypt);

    final eventBus = EventBus();
    addTearDown(eventBus.dispose);
    final cubit = MyBookingsCubit(
      repository: _OneBookingRepository(),
      eventBus: eventBus,
    );
    await tester.runAsync(() => cubit.openDetail('u1', 'bk-1024'));

    AppMoney.language = AppLanguage.english;
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: MyBookingDetailScreen(config: MyBookingsConfig(), userId: 'u1'),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('الأحد 3 يناير — 8:00 مساءً'), findsOneWidget);
    expect(find.textContaining('فرع 2'), findsWidgets);
    expect(find.textContaining('فرع ٢'), findsNothing);
    expect(find.text('محمد 2 سيد'), findsOneWidget);
  });
}
