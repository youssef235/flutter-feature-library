import 'package:banna_app/presets/presets.dart';
import 'package:banna_app/shell/more_screen.dart';
import 'package:banna_app/shell/preview_shell.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/feature_routes.dart';

/// The owner's rule, in one test: a component he picked must be reachable —
/// a tab or a «المزيد» row. A pick with no way in is a lie.
///
/// Measured live on a blank app with قائمة الطعام and الطلبات picked: the
/// preview showed neither, because the blank template gives them no tab and
/// «المزيد» had no row for their routes.
void main() {
  final blank = <String>[...?Presets.byId('blank')?.components];
  // The families a real app is composed from; an app carries one catalog
  // family, never both, so each is measured on its own.
  const families = <String, List<String>>{
    'store': ['store_catalog', 'store_cart', 'store_orders', 'store_coupons'],
    'restaurant': [
      'catalog',
      'cart',
      'orders',
      'favorites',
      'coupons',
      'support',
      'addresses',
      'loyalty',
      'rating',
    ],
    'bookings': [
      'booking_catalog',
      'booking_flow',
      'my_bookings',
      'booking_search',
      'booking_branches',
      'booking_chat',
      'booking_reminders',
      'booking_rating',
    ],
  };

  // Screens a customer reaches from another screen, never from a tab or a
  // «المزيد» row: sign-in is behind sign-out on the profile, and the booking
  // flow and the order rating open from a service and from a delivered order.
  const reachedFromAScreen = {'auth', 'booking_flow', 'booking_rating'};

  for (final entry in families.entries) {
    test('every ${entry.key} component on a blank app is reachable', () {
      final picked = <String>[...blank, ...entry.value];
      final routes = <String>{for (final id in picked) ...?routesByFeature[id]};
      final reachable = <String>{
        ...tabsWithRoutes(previewTabs['blank']!, routes).map((t) => t.route),
        ...moreEntriesFor(routes).map((e) => e.route),
      };
      final missing = <String>[];
      for (final id in picked) {
        if (reachedFromAScreen.contains(id)) continue;
        final own = routesByFeature[id] ?? const <String>[];
        if (own.isEmpty) continue;
        if (!own.any(reachable.contains)) missing.add('$id (${own.first})');
      }
      expect(missing, isEmpty, reason: 'picked but unreachable: $missing');
    });
  }

  test('a route drawn as a tab is never a «المزيد» row', () {
    // Measured live on a blank app carrying the menu family: «المنيو» came up
    // as a tab and as a row, both going to /catalog/menu. The rule is general:
    // on every template, whatever the app carries, a screen the nav already
    // draws is not repeated in «المزيد».
    final everyRoute = <String>{
      for (final list in routesByFeature.values) ...list,
    };
    for (final entry in previewTabs.entries) {
      final tabs = tabsWithRoutes(entry.value, everyRoute);
      final onTab = {for (final t in tabs) t.route};
      final more = moreEntriesFor(everyRoute, tabs: onTab);
      final dupes = [
        for (final e in more)
          if (onTab.contains(e.route)) e.route,
      ];
      expect(dupes, isEmpty, reason: '${entry.key}: $dupes');
    }
  });

  test('«المزيد» never lists the same label twice', () {
    final routes = <String>{for (final list in routesByFeature.values) ...list};
    final labels = moreEntriesFor(routes).map((e) => e.label).toList();
    expect(labels.toSet().length, labels.length, reason: '$labels');
  });
}
