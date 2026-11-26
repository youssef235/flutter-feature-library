import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'shot_support.dart';

/// Not a regression test: renders screens to /tmp/shots for visual review
/// against design/*.png. Run with `flutter test test/shots`.
void main() {
  if (Platform.environment['SHOTS'] != '1') return;
  setUpAll(loadShotFonts);

  testWidgets('b1 home', (tester) async {
    final bus = EventBus();
    final cubit = BookingCatalogCubit(
        repository: FakeBookingCatalogRepository(), eventBus: bus);
    await shoot(
      tester,
      MaterialApp(
          debugShowCheckedModeBanner: false,
          home: BlocProvider.value(
              value: cubit,
              child: const BookingHomeScreen(config: BookingCatalogConfig()))),
      const Size(390, 844),
      '/tmp/shots/b1.png',
      before: cubit.load,
    );
    await bus.dispose();
  });

  Future<void> catalogShot(WidgetTester tester, Widget screen, String out,
      Future<void> Function(BookingCatalogCubit) prep) async {
    final bus = EventBus();
    final cubit = BookingCatalogCubit(
        repository: FakeBookingCatalogRepository(), eventBus: bus);
    await shoot(
      tester,
      MaterialApp(
          debugShowCheckedModeBanner: false,
          home: BlocProvider.value(value: cubit, child: screen)),
      const Size(390, 844),
      out,
      before: () => prep(cubit),
    );
    await bus.dispose();
  }

  testWidgets('b2 service', (tester) async {
    await catalogShot(tester, const BookingServiceScreen(), '/tmp/shots/b2.png',
        (c) async {
      await c.load();
      await c.openService('bsvc-haircut');
      c.selectPackage(1);
    });
  });

  testWidgets('b3 specialist', (tester) async {
    await catalogShot(
        tester, const BookingSpecialistScreen(), '/tmp/shots/b3.png', (c) async {
      await c.load();
      await c.openSpecialist('bsp-karem');
    });
  });

  Future<void> flowShot(WidgetTester tester, Widget screen, String out,
      Future<void> Function(BookingFlowCubit) prep) async {
    final bus = EventBus();
    final cubit = BookingFlowCubit(
        repository: FakeBookingFlowRepository(), eventBus: bus);
    await shoot(
      tester,
      MaterialApp(
          debugShowCheckedModeBanner: false,
          home: BlocProvider.value(value: cubit, child: screen)),
      const Size(390, 844),
      out,
      before: () async {
        await cubit.startFlow(
            serviceId: 'bsvc-haircut',
            packageName: 'حلاقة + ذقن',
            specialistName: 'كريم عادل',
            venueName: 'صالون إليجانس',
            durationMin: 45,
            priceEgp: 120);
        await prep(cubit);
      },
    );
    await bus.dispose();
  }

  const flowCfg = BookingFlowConfig();
  testWidgets('b4 calendar', (tester) async {
    await flowShot(
        tester,
        const BookingCalendarScreen(config: flowCfg, userId: 'u1'),
        '/tmp/shots/b4.png',
        (c) async {});
  });
  testWidgets('b5 slots', (tester) async {
    await flowShot(
        tester,
        const BookingSlotsScreen(config: flowCfg, userId: 'u1'),
        '/tmp/shots/b5.png',
        (c) async => c.selectSlot('٦:٠٠'));
  });
  testWidgets('b6 confirm', (tester) async {
    await flowShot(
        tester,
        const BookingConfirmScreen(config: flowCfg, userId: 'u1'),
        '/tmp/shots/b6.png',
        (c) async {
      c.selectSlot('٦:٠٠');
      c.confirmSlot();
    });
  });
}
