// ignore_for_file: avoid_relative_lib_imports
/// One closure for the wizard, the preview and the export. For every composed
/// template and every single component, every pair of components, the whole
/// template and the empty selection:
///   wizard closure == what compose (so the export and the APK) builds
///   == what the preview shows (the template's components inside the closure).
library;

import 'dart:convert';
import 'dart:io';

import 'package:banna_app/composition_closure.dart';
import 'package:banna_app/presets/presets.dart';
import 'package:banna_app/shell/embed_route.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tools/compose.dart';

Map<String, dynamic> _json(String p) =>
    jsonDecode(File('../docs/$p').readAsStringSync()) as Map<String, dynamic>;

void main() {
  final deps = _json('feature-dependencies.json');
  final factories = _json('feature-factories.json');
  final templates = (jsonDecode(
    File('../docs/composition-supported.json').readAsStringSync(),
  ) as List).cast<String>();

  test('the always-on list is the one compose uses', () {
    expect(kAlwaysComposed, alwaysComposed);
  });

  test(
    'the closure really adds what a selection needs (not a pass-through)',
    () {
      expect(
        compositionClosure(['store_cart']),
        containsAll(['auth', 'store_cart', 'store_catalog']),
      );
      expect(compositionClosure([]), ['auth']);
    },
  );

  for (final t in templates) {
    final comps = Presets.byId(t)!.components;
    final combos = <List<String>>[
      const [],
      comps,
      for (final a in comps) [a],
      for (var i = 0; i < comps.length; i++)
        for (var j = i + 1; j < comps.length; j++) [comps[i], comps[j]],
    ];
    test('$t: wizard closure == compose == preview, ${combos.length} selections', () {
      final problems = <String>[];
      for (final sel in combos) {
        final wizard = compositionClosure(sel).toSet();
        final built = resolveFeatures(sel, deps, factories).toSet();
        // The preview shows the template's components that are in the closure.
        final shown = (EmbedRoute.validFeatures(t, wizard) ?? const <String>[])
            .toSet();
        final shouldShow = comps.where(wizard.contains).toSet();
        if (wizard.length != built.length || !wizard.containsAll(built)) {
          problems.add('[${sel.join(',')}] wizard=$wizard compose=$built');
        }
        if (shown.length != shouldShow.length ||
            !shown.containsAll(shouldShow)) {
          problems.add(
            '[${sel.join(',')}] preview=$shown closure∩components=$shouldShow',
          );
        }
      }
      expect(problems, isEmpty, reason: problems.take(8).join('\n'));
    });
  }
}
