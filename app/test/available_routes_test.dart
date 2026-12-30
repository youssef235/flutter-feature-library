import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every app the host builds publishes the routes it actually shows.
///
/// The store's bag asked its cubit whether a cart route existed, and the cubit
/// held one the shell had hidden: the bag drew and its tap went nowhere
/// (30 Dec 2026, #580). The answer now comes from the shell through
/// [AvailableRoutes], and there are two places the shell builds an app — the
/// preview's and the customer's. A guard that reaches only one of them leaves
/// the other with the dead control, and nothing in a screen's own tests can
/// see the difference, so the source is pinned here.
void main() {
  final main = File('lib/main.dart');

  test('both app paths publish their route table', () {
    final source = main.readAsStringSync();
    expect(main.existsSync(), isTrue);
    final published = RegExp(
      r'AvailableRoutes\(\s*routes: routeMap\.keys\.toSet\(\)',
    ).allMatches(source).length;
    expect(
      published,
      2,
      reason: 'the preview app and the built app both have to answer the '
          'question, or one of them draws a control that leads nowhere',
    );
    // The embed app is the one the platform shows; the builder is the one a
    // customer opens. Both are named here so a refactor that drops either
    // fails with a reason instead of a count.
    expect(source, contains('Widget _embedApp('));
    expect(source, contains('builder: (context, child) => AvailableRoutes('));
  });
}
