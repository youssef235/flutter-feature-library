import 'package:banna_app/shell/embed_route.dart';
import 'package:banna_app/shell/more_screen.dart';
import 'package:banna_app/shell/preview_shell.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/feature_routes.dart';

/// The owner's rule: a preview that only opens for one-family apps sells the
/// app blind. Measured live: a blank app composed from a store catalog, a menu
/// and bookings got «معاينة المتصفح غير متاحة» in the dashboard, while the
/// same embed address typed by hand opened with its tabs and its data.
void main() {
  const appId = '918ea0bb-0395-4600-9fea-8493c716a844';
  const families = <String, List<String>>{
    'store only': ['store_catalog', 'store_cart', 'store_orders'],
    'menu only': ['catalog', 'cart', 'orders'],
    'bookings only': ['booking_catalog', 'my_bookings'],
    'three families': [
      'auth',
      'profile',
      'settings',
      'notifications',
      'booking_catalog',
      'store_catalog',
      'catalog',
      'orders',
      'cart',
    ],
  };

  for (final template in previewTabs.keys) {
    for (final entry in families.entries) {
      test('$template preview opens with ${entry.key}', () {
        final url = EmbedRoute.urlForLook(
          template,
          features: entry.value,
          appId: appId,
        );
        final route = EmbedRoute.parse(Uri.parse('https://binaa.site$url'));

        // The address the dashboard hands the owner has to be one the preview
        // accepts, and it has to keep the app and every feature it picked.
        expect(route, isNotNull, reason: 'not an embed address: $url');
        expect(route!.isValid, isTrue, reason: 'unknown template in $url');
        expect(route.ownerAppId, appId, reason: 'lost the app id: $url');
        final kept = route.features ?? const <String>[];
        for (final id in entry.value) {
          expect(kept, contains(id), reason: '$id dropped from $url');
        }

        // And the shell has to have something to open: the tabs the template
        // gives, kept only where the app has the route, plus the «المزيد»
        // rows for what has no tab. A menu-only blank app has no tab of its
        // own, and its preview still opens on «المزيد» with its screens.
        final routes = <String>{
          for (final id in entry.value) ...?routesByFeature[id],
        };
        final tabs = tabsWithRoutes(previewTabs[template]!, routes);
        final onTab = {for (final t in tabs) t.route};
        final more = moreEntriesFor(routes, tabs: onTab);
        // Nothing twice: a screen the nav draws is not a row as well.
        expect(
          [for (final e in more) if (onTab.contains(e.route)) e.route],
          isEmpty,
          reason: 'tab and row for the same route on $template',
        );
        expect(
          tabs.isNotEmpty || more.isNotEmpty,
          isTrue,
          reason: 'nothing to open on $template with ${entry.key}',
        );
        // Every feature the app picked is one tap away: a tab, a «المزيد»
        // row, or (sign-in only) the screen behind sign-out.
        final reachable = <String>{
          ...tabs.map((t) => t.route),
          ...more.map((e) => e.route),
        };
        for (final id in entry.value) {
          if (id == 'auth') continue;
          final own = routesByFeature[id] ?? const <String>[];
          if (own.isEmpty) continue;
          expect(
            own.any(reachable.contains),
            isTrue,
            reason: '$id is picked but nothing opens it on $template',
          );
        }
      });
    }
  }
}
