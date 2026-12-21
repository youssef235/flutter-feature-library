import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

BookingAvailability _twoWeeks() => BookingAvailability(
  serviceId: 's',
  monthLabel: 'نوفمبر ٢٠٢٦',
  weekdays: const ['أحد', 'اثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة', 'سبت'],
  days: [
    for (var d = 1; d <= 14; d++)
      BookingDay(
        dateId: 'd$d',
        weekdayLabel: 'يوم',
        dayNum: '$d',
        closed: false,
        availableCount: 2,
        slots: const [
          BookingSlot(timeLabel: '٤:٠٠', period: 'night', available: true),
        ],
      ),
  ],
  closedNote: '',
);

void main() {
  testWidgets('the strip moves a week at a time and keeps every day reachable', (
    tester,
  ) async {
    String? picked;
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: WeekStrip(
              availability: _twoWeeks(),
              selectedDateId: 'd1',
              onSelect: (id) => picked = id,
            ),
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('booking_flow.day.d1')), findsOneWidget);
    expect(find.byKey(const Key('booking_flow.day.d8')), findsNothing);

    await tester.tap(find.byKey(const Key('booking_flow.week.next')));
    await tester.pump();
    expect(find.byKey(const Key('booking_flow.day.d1')), findsNothing);
    expect(find.byKey(const Key('booking_flow.day.d8')), findsOneWidget);

    await tester.tap(find.byKey(const Key('booking_flow.day.d10')));
    expect(picked, 'd10');

    await tester.tap(find.byKey(const Key('booking_flow.week.prev')));
    await tester.pump();
    expect(find.byKey(const Key('booking_flow.day.d1')), findsOneWidget);
  });

  testWidgets('the week arrows say which way they move', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: WeekStrip(
              availability: _twoWeeks(),
              selectedDateId: 'd1',
              onSelect: (_) {},
            ),
          ),
        ),
      ),
    );

    // First week: nothing before it, so only the forward arrow is enabled,
    // but both arrows still say what they do.
    expect(find.bySemanticsLabel('الأسبوع اللي فات'), findsOneWidget);
    expect(find.bySemanticsLabel('الأسبوع اللي جاي'), findsOneWidget);
    handle.dispose();
  });
}
