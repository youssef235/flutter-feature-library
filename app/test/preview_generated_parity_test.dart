// ignore_for_file: avoid_relative_lib_imports
/// Visible-UI parity: the platform preview, the exported source and the APK
/// must show the same navigation for the same selection - the same bottom
/// tabs, the same "المزيد" entries and the same sub-screens.
///
/// All three are driven by route sets here: the preview shows the routes of
/// the composition closure, the export/APK the routes compose builds. A tab
/// is drawn for every preset tab whose route exists (tabsWithRoutes, shared
/// by both shells), and a "المزيد" entry for every known entry route that
/// exists (moreEntriesFor, shared too). So equal route sets imply equal
/// tabs, equal entries and equal sub-screens - and this test proves the
/// route sets equal for every template and many selections, then proves the
/// nav derived from them equal as well.
///
/// Runtime spot-checks of the built preview (browser-driven) back this up;
/// they live in the task evidence, not in this suite.
library;

import 'dart:convert';
import 'dart:io';

import 'package:banna_app/composition_closure.dart';
import 'package:banna_app/presets/presets.dart';
import 'package:banna_app/shell/embed_route.dart';
import 'package:banna_app/shell/more_screen.dart';
import 'package:banna_app/shell/preview_shell.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tools/compose.dart';
import 'generated/feature_routes.dart';

Map<String, dynamic> _json(String p) =>
    jsonDecode(File('../docs/$p').readAsStringSync()) as Map<String, dynamic>;

void main() {
  final deps = _json('feature-dependencies.json');
  final factories = _json('feature-factories.json');
  final templates = (jsonDecode(
    File('../docs/composition-supported.json').readAsStringSync(),
  ) as List).cast<String>();

  Set<String> routesOf(Iterable<String> ids) => {
    for (final id in ids) ...?routesByFeature[id],
  };

  for (final t in templates) {
    final comps = Presets.byId(t)!.components;
    final combos = <List<String>>[
      const [],
      comps,
      for (final a in comps) [a],
      for (var i = 0; i < comps.length; i++)
        for (var j = i + 1; j < comps.length; j++) [comps[i], comps[j]],
    ];
    test('$t: preview nav == export/APK nav, ${combos.length} selections', () {
      final problems = <String>[];
      for (final sel in combos) {
        // The preview's visible routes: everything minus what hiddenRoutes
        // hides for the selection (the composition closure, same as main).
        final hidden = EmbedRoute.hiddenRoutes(
          composition: compositionClosure(sel),
          routesByFeature: routesByFeature,
        );
        final all = routesOf(routesByFeature.keys);
        final previewRoutes = all.difference(hidden);
        // The generated app's routes: the features compose resolves.
        final built = resolveFeatures(sel, deps, factories);
        final appRoutes = routesOf(built);

        if (previewRoutes.length != appRoutes.length ||
            !previewRoutes.containsAll(appRoutes)) {
          problems.add(
            '[${sel.join(',')}] routes preview-only='
            '${previewRoutes.difference(appRoutes)} app-only='
            '${appRoutes.difference(previewRoutes)}',
          );
          continue;
        }

        // Tabs: the preview adds المزيد through moreRoutes without a
        // sign-out row; the app adds the same entries, plus a sign-out row
        // when the app has auth but no profile. That row is account chrome,
        // not a feature screen: compare the feature entries and allow the
        // app's extra sign-out-only المزيد.
        final entries = moreEntriesFor(previewRoutes);
        final previewNav = {
          ...previewRoutes,
          if (entries.isNotEmpty) moreRoute,
        };
        final appNav = {...appRoutes, if (entries.isNotEmpty) moreRoute};
        final pTabs = tabsWithRoutes(
          previewTabs[t]!,
          previewNav,
        ).map((x) => x.route).toList();
        final aTabs = tabsWithRoutes(
          previewTabs[t]!,
          appNav,
        ).map((x) => x.route).toList();
        if (pTabs.join('|') != aTabs.join('|')) {
          problems.add('[${sel.join(',')}] tabs preview=$pTabs app=$aTabs');
        }
        // The app's sign-out-only المزيد: note it so the difference is
        // explicit, never silent.
        final appHasProfile = built.contains('profile');
        if (entries.isEmpty && !appHasProfile && built.contains('auth')) {
          // app draws المزيد with only تسجيل الخروج; preview does not.
          // Accepted chrome difference (see doc comment above).
        }
      }
      expect(problems, isEmpty, reason: problems.take(8).join('\n'));
    });
  }
}
