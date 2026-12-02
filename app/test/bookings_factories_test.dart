// ignore_for_file: avoid_relative_lib_imports
/// P2-H bookings: the bookings template composes from the same engine as the
/// store and restaurant templates.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tools/compose.dart';

Map<String, dynamic> _json(String p) =>
    jsonDecode(File('../docs/$p').readAsStringSync()) as Map<String, dynamic>;

void main() {
  final deps = _json('feature-dependencies.json');
  final factories = _json('feature-factories.json');
  final preset = List<String>.from(
    (deps['template_presets'] as Map)['bookings'] as List,
  );

  test('every id of the bookings preset has a factory entry', () {
    final table = factories['features'] as Map<String, dynamic>;
    for (final id in preset) {
      expect(table, contains(id), reason: 'no factory for "$id"');
    }
  });

  test('the bookings preset resolves in dependency order', () {
    final ids = resolveFeatures(preset, deps, factories);
    expect(ids.toSet(), containsAll(preset));
    int at(String s) => ids.indexOf(s);
    expect(at('booking_catalog'), lessThan(at('booking_flow')));
    expect(at('booking_flow'), lessThan(at('my_bookings')));
    expect(at('my_bookings'), lessThan(at('booking_reminders')));
    expect(at('my_bookings'), lessThan(at('booking_rating')));
  });

  test('the registry builds each booking feature with its repository', () {
    final ids = resolveFeatures(preset, deps, factories);
    final text = renderRegistry(ids, factories);
    for (final cls in const [
      'BookingCatalogFeature',
      'BookingFlowFeature',
      'MyBookingsFeature',
      'BookingRemindersFeature',
      'BookingRatingFeature',
      'BookingSearchFeature',
      'BookingBranchesFeature',
      'BookingChatFeature',
    ]) {
      expect(text, contains('$cls('), reason: cls);
    }
    expect(text, contains('SpringBootBookingFlowRepository'));
    expect(text, contains('SpringBootMyBookingsRepository'));
  });

  test('the booking package ids are the feature package names', () {
    final ids = resolveFeatures(preset, deps, factories);
    final block = renderPubspecBlock(packageIds(ids, factories), factories);
    expect(block, contains('feature_booking_catalog:'));
    expect(block, contains('path: ../features/my_bookings'));
  });

  test('bookings is listed as a composed template', () {
    final supported = jsonDecode(
      File('../docs/composition-supported.json').readAsStringSync(),
    ) as List<dynamic>;
    expect(supported, contains('bookings'));
  });
}
