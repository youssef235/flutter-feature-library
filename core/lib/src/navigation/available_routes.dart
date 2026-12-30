import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The routes the host shell actually put on screen, for a feature that has to
/// know whether the control it draws leads anywhere.
///
/// A feature names a route; the host decides which of them this app has. The
/// store's bag is the case that forced this: the catalog was handed
/// `/store-cart` unconditionally, so a preview with no cart feature drew a bag
/// whose tap went nowhere (measured live 30 Dec 2026: the icon drew with a
/// badge of 1, the tap did nothing, and the page was otherwise live). A
/// missing icon is honest; a dead one is a bug.
///
/// Absent scope means the question cannot be answered, and the caller keeps its
/// old behaviour: every screen that runs outside the host (a feature's own
/// tests, a template gallery) has no route table to ask.
class AvailableRoutes extends InheritedWidget {
  const AvailableRoutes({
    super.key,
    required this.routes,
    required super.child,
  });

  final Set<String> routes;

  /// Whether [route] is on screen in this app. True when no scope is above the
  /// caller, so a widget keeps drawing its control where the host said nothing.
  static bool has(BuildContext context, String route) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<AvailableRoutes>();
    return scope?.routes.contains(route) ?? true;
  }

  @override
  bool updateShouldNotify(AvailableRoutes oldWidget) =>
      !setEquals(routes, oldWidget.routes);
}
