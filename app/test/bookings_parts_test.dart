// The bookings connector is built from parts, so a build that composes only
// some booking features imports only their packages
// (docs/feature-factories.json, connectors.bookings.parts; tools/compose.dart).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tools/compose.dart';

void main() {
  final fac = jsonDecode(
    File('../docs/feature-factories.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final deps = jsonDecode(
    File('../docs/feature-dependencies.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  const all = [
    'booking_catalog',
    'booking_branches',
    'booking_chat',
    'booking_flow',
    'booking_payment',
    'my_bookings',
    'booking_rating',
    'booking_reminders',
    'booking_search',
  ];
  Iterable<String> bookingPkgs(List<String> sel) =>
      packageIds(resolveFeatures(sel, deps, fac), fac).where(all.contains);

  test('the catalog alone brings one booking package, not eight', () {
    expect(bookingPkgs(const ['booking_catalog']).toList(), [
      'booking_catalog',
    ]);
  });

  test('a selection brings what it selected plus what it requires', () {
    expect(bookingPkgs(const ['booking_catalog', 'booking_search']).toSet(), {
      'booking_catalog',
      'booking_search',
    });
    // Rating requires my_bookings, which requires the flow (dependency data).
    expect(bookingPkgs(const ['booking_rating']).toSet(), {
      'booking_catalog',
      'booking_flow',
      'my_bookings',
      'booking_rating',
    });
  });

  test('every booking package is still there when all are selected', () {
    expect(bookingPkgs(all).toSet(), all.toSet());
  });

  test('catalog + search: the search link comes, nothing of the flow does', () {
    final t = renderConnectors(
      resolveFeatures(const ['booking_catalog', 'booking_search'], deps, fac),
      fac,
    );
    expect(t, contains('ComposedBookingsConnector('));
    expect(t, contains('const BookingsNavSearchLink(),'));
    expect(t, contains('const BookingsCatalogPart(),'));
    expect(t, isNot(contains("import 'bookings_connector.dart';")));
    expect(t, isNot(contains('bookings_flow_part')));
    expect(t, isNot(contains('BookingsSlotSelectionLink')));
    expect(t, isNot(contains('BookingsNavMyBookingsLink')));
  });

  test('flow without my bookings: the slot link, no reschedule link', () {
    final t = renderConnectors(
      resolveFeatures(const ['booking_catalog', 'booking_flow'], deps, fac),
      fac,
    );
    expect(t, contains('const BookingsSlotSelectionLink(),'));
    expect(t, contains('const BookingsFlowPart(),'));
    expect(t, isNot(contains('BookingsFlowMyBookingsLink')));
    expect(t, isNot(contains('bookings_my_bookings_part')));
  });

  test('with every booking feature it is the plain connector again', () {
    final t = renderConnectors(resolveFeatures(all, deps, fac), fac);
    expect(t, contains("import 'bookings_connector.dart';"));
    expect(t, contains('BookingsConnector('));
    expect(t, isNot(contains('ComposedBookingsConnector')));
  });

  test('each part file exists and imports only the packages it requires', () {
    final parts =
        ((fac['connectors'] as Map)['bookings'] as Map)['parts'] as List;
    final features = fac['features'] as Map<String, dynamic>;
    for (final p in parts.cast<Map<String, dynamic>>()) {
      final text = File('lib/connectors/${p['file']}').readAsStringSync();
      final imported = RegExp(r"import 'package:(feature_\w+)/")
          .allMatches(text)
          .map((m) => m.group(1)!)
          .toSet();
      final required = {
        for (final id in (p['requires'] as List).cast<String>())
          (features[id] as Map)['package'] as String,
      };
      expect(imported, required, reason: '${p['file']}');
    }
  });

  test('the profile is not a bookings package any more', () {
    expect(
      packageIds(resolveFeatures(const ['booking_catalog'], deps, fac), fac),
      isNot(contains('profile')),
    );
  });
}
