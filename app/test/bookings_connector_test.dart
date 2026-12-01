/// P2-H bookings: the bookings connector wires the booking features exactly as
/// main.dart used to do inline; the platform app now mounts it from the table.
library;

import 'dart:convert';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:banna_app/connectors/bookings_connector.dart';
import 'package:banna_app/connectors/connector.dart';
import 'package:banna_app/connectors/connectors.g.dart';
import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../tools/compose.dart';

void main() {
  late EventBus bus;
  late FeatureContext ctx;
  setUp(() {
    bus = EventBus();
    ctx = FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore());
  });

  BookingsConnector make(
    List<FeatureModule> features, {
    NavigatorState? Function()? navigator,
  }) => BookingsConnector(
    eventBus: bus,
    features: features,
    sessionUserId: () => 'u1',
    navigator: navigator ?? () => null,
  );

  test('nothing throws with only the booking catalog composed', () async {
    final c = make([BookingCatalogFeature()..init(ctx)])..mount();
    bus.emit(
      const BookingSlotSelectionRequested(
        serviceId: 's1',
        packageName: 'باقة',
        priceEgp: 200,
        venueName: 'فرع',
        durationMin: 30,
      ),
    );
    bus.emit(const BookingFlowFinished());
    c.loadFor('u1');
    c.ensureEntryLoaded();
    await Future<void>.delayed(Duration.zero);
  });

  test('nothing throws with no feature at all', () async {
    final c = make(const [])..mount();
    bus.emit(const BookingFlowFinished());
    c.loadFor('u1');
    c.ensureEntryLoaded();
    await Future<void>.delayed(Duration.zero);
  });

  testWidgets('slot selection opens the booking flow route', (tester) async {
    final key = GlobalKey<NavigatorState>();
    final pushed = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: key,
        onGenerateRoute: (s) {
          pushed.add(s.name ?? '');
          return MaterialPageRoute<void>(
            settings: s,
            builder: (_) => const SizedBox(),
          );
        },
      ),
    );
    make([
      BookingCatalogFeature()..init(ctx),
      BookingFlowFeature()..init(ctx),
    ], navigator: () => key.currentState).mount();
    bus.emit(
      const BookingSlotSelectionRequested(
        serviceId: 's1',
        packageName: 'باقة',
        priceEgp: 200,
        venueName: 'فرع',
        durationMin: 30,
      ),
    );
    await tester.pump();
    expect(pushed, contains(BookingFlowFeature.homeRoute));
  });

  test('requires the booking catalog and loads it as the entry', () {
    final c = make(const []);
    expect(c.requires, {'booking_catalog'});
    expect(c.id, 'bookings');
    expect(c.entryFeatureId, 'booking_catalog');
  });

  test('the data table builds the bookings connector too', () {
    final env = ConnectorEnv(
      eventBus: bus,
      features: const [],
      sessionUserId: () => null,
      restaurantId: 'r1',
      restaurantName: 'x',
    );
    expect(
      buildDataConnectors(env).map((c) => c.id),
      containsAll(['store', 'restaurant', 'bookings']),
    );
  });

  test('main.dart no longer wires the booking glue inline', () {
    final main = File('lib/main.dart').readAsStringSync();
    expect(main, contains('ConnectorHost(\n    buildDataConnectors('));
    // The listeners now live only in BookingsConnector.
    for (final inline in [
      'on<BookingSlotSelectionRequested>',
      'on<MyBookingRescheduleRequested>',
      'on<BookingNavRequested>',
      'on<MyBookingRateRequested>',
      'on<BookingFlowFinished>',
      'on<MyBookingsLoaded>',
      'on<BookingConfirmed>',
      'on<BookingRescheduled>',
    ]) {
      expect(main, isNot(contains(inline)), reason: inline);
    }
  });

  test('the connector table entry matches the class', () {
    final t =
        (jsonDecode(File('../docs/feature-factories.json').readAsStringSync())
                as Map<String, dynamic>)['connectors']
            as Map<String, dynamic>;
    final b = t['bookings'] as Map<String, dynamic>;
    expect(b['class'], 'BookingsConnector');
    expect(b['requires'], ['booking_catalog']);
  });

  test('a bookings app imports only the bookings connector', () {
    final deps =
        jsonDecode(File('../docs/feature-dependencies.json').readAsStringSync())
            as Map<String, dynamic>;
    final fac =
        jsonDecode(File('../docs/feature-factories.json').readAsStringSync())
            as Map<String, dynamic>;
    final preset = List<String>.from(
      (deps['template_presets'] as Map)['bookings'] as List,
    );
    final t = renderConnectors(resolveFeatures(preset, deps, fac), fac);
    expect(t, contains("import 'bookings_connector.dart';"));
    expect(t, isNot(contains('restaurant_connector')));
    expect(t, isNot(contains('store_connector')));
  });

  // Keep the type used so the import documents the dependency.
  test('my bookings is a feature module', () {
    expect(MyBookingsFeature(), isA<FeatureModule>());
  });
}
