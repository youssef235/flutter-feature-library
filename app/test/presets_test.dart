import 'dart:convert';
import 'dart:io';

import 'package:banna_app/preview_session.dart';
import 'package:banna_app/presets/presets.dart';
import 'package:banna_app/presets/presets.g.dart';
import 'package:banna_app/shell/embed_route.dart';
import 'package:banna_app/shell/more_screen.dart';
import 'package:banna_app/shell/preview_shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// P2-E step 2: preview tabs and preview app ids are preset data, not a Dart
/// map keyed by template name.
void main() {
  tearDown(() => Presets.debugSet(null));

  test('a preset with no entry in any Dart map still previews', () {
    Presets.debugSet([
      ...builtInPresets,
      const Preset(
        id: 'cafe',
        previewAppId: 'tpl-cafe',
        sampleRestaurant: false,
        tabs: [
          PresetTab('القائمة', 'Menu', 'restaurant_menu_rounded', '/cafe-menu'),
          PresetTab('حسابي', 'Account', 'person_rounded', '/profile'),
        ],
      ),
    ]);
    // The embed route accepts tpl-cafe, the preview has its tabs and its app.
    expect(EmbedRoute.templateIdFor('tpl-cafe'), 'cafe');
    expect(previewTabs['cafe']!.map((t) => t.route), [
      '/cafe-menu',
      '/profile',
    ]);
    expect(PreviewSession.needsSession('cafe'), isTrue);
    expect(PreviewSession.appIds['cafe'], 'tpl-cafe');
    expect(
      tabsWithRoutes(previewTabs['cafe']!, ['/cafe-menu']).map((t) => t.label),
      ['القائمة'],
    );
    // An id that is not a preset is still rejected.
    expect(EmbedRoute.templateIdFor('tpl-nope'), isNull);
  });

  test(
    'the built-in presets give exactly the old maps (no behaviour change)',
    () {
      const old = <String, List<List<Object>>>{
        'bookings': [
          ['الرئيسية', Icons.home_rounded, '/booking-home'],
          ['حجوزاتي', Icons.event_note_rounded, '/my-bookings'],
          ['حسابي', Icons.person_rounded, '/profile'],
          ['المزيد', Icons.grid_view_rounded, moreRoute],
        ],
        // The store nav is the approved render's four tabs; cart and orders
        // are rows inside the account tab instead.
        'store': [
          ['الرئيسية', Icons.home_outlined, '/store'],
          ['الأقسام', Icons.grid_view_outlined, '/store-categories'],
          ['المفضلة', Icons.favorite_border, '/store-favorites'],
          ['حسابي', Icons.person_outline, '/profile'],
        ],
        // The empty app (ابدأ من الصفر) is a preset of its own: its shell
        // starts with the generic tabs until the owner picks components.
        'blank': [
          ['الرئيسية', Icons.home_outlined, '/store'],
          ['احجز', Icons.event_available, '/booking-home'],
          ['حجوزاتي', Icons.event_note_rounded, '/my-bookings'],
          ['حسابي', Icons.person_outline, '/profile'],
          ['المزيد', Icons.grid_view_rounded, moreRoute],
        ],
        'restaurant': [
          ['المنيو', Icons.restaurant_menu_rounded, '/catalog/menu'],
          ['طلباتي', Icons.receipt_long_rounded, '/orders'],
          ['المفضلة', Icons.favorite_rounded, '/favorites'],
          ['حسابي', Icons.person_rounded, '/profile'],
          ['المزيد', Icons.grid_view_rounded, moreRoute],
        ],
        // A pharmacy is the store's own tabs, with the orders tab where the
        // prescription lives.
        'pharmacy': [
          ['الرئيسية', Icons.home_outlined, '/store'],
          ['الأقسام', Icons.grid_view_outlined, '/store-categories'],
          ['طلباتي', Icons.receipt_long_rounded, '/store-orders'],
          ['حسابي', Icons.person_outline, '/profile'],
        ],
        // A clinic is the bookings' tabs with its own wording: appointments
        // instead of bookings, and the same "more" sheet.
        'clinic': [
          ['الرئيسية', Icons.home_rounded, '/booking-home'],
          ['مواعيدي', Icons.event_note_rounded, '/my-bookings'],
          ['حسابي', Icons.person_rounded, '/profile'],
          ['المزيد', Icons.grid_view_rounded, moreRoute],
        ],
      };
      expect(previewTabs.keys.toSet(), old.keys.toSet());
      for (final e in old.entries) {
        final got = previewTabs[e.key]!;
        expect(got.length, e.value.length, reason: e.key);
        for (var i = 0; i < got.length; i++) {
          expect(got[i].label, e.value[i][0], reason: '${e.key}[$i]');
          expect(got[i].icon, e.value[i][1], reason: '${e.key}[$i]');
          expect(got[i].route, e.value[i][2], reason: '${e.key}[$i]');
        }
      }
      expect(PreviewSession.appIds, {
        'store': 'tpl-store',
        'pharmacy': 'tpl-pharmacy',
        'bookings': 'tpl-bookings',
      });
      expect(PreviewSession.needsSession('store'), isTrue);
      expect(PreviewSession.needsSession('pharmacy'), isTrue);
      // The clinic template has its own app on the server, so its preview runs
      // against that app's data instead of the in-memory fakes.
      expect(PreviewSession.needsSession('bookings'), isTrue);
      expect(PreviewSession.needsSession('restaurant'), isFalse);
    },
  );

  test('docs/presets/*.json and presets.g.dart say the same (drift guard)', () {
    final files =
        Directory('../docs/presets')
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.json'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    expect(files.length, builtInPresets.length);
    for (var i = 0; i < files.length; i++) {
      final d = jsonDecode(files[i].readAsStringSync()) as Map<String, dynamic>;
      final p = builtInPresets[i];
      expect(d['id'], p.id);
      expect(d['previewAppId'], p.previewAppId);
      expect(d['sampleRestaurant'], p.sampleRestaurant);
      expect(d['sampleStore'], p.sampleStore);
      final tabs = d['tabs'] as List<dynamic>;
      expect(tabs.length, p.tabs.length, reason: p.id);
      for (var j = 0; j < tabs.length; j++) {
        final t = tabs[j] as Map<String, dynamic>;
        expect(t['label'], p.tabs[j].label, reason: p.id);
        expect(t['icon'], p.tabs[j].icon, reason: p.id);
        expect(t['route'], p.tabs[j].route, reason: p.id);
      }
    }
  });

  test('every preset icon is known and every route is a path', () {
    expect(moreRoute, '/__more');
    for (final p in builtInPresets) {
      expect(RegExp(r'^[a-z0-9]+$').hasMatch(p.id), isTrue, reason: p.id);
      for (final t in p.tabs) {
        expect(
          Presets.icons.containsKey(t.icon),
          isTrue,
          reason: '${p.id} ${t.icon}',
        );
        expect(t.route.startsWith('/'), isTrue, reason: '${p.id} ${t.route}');
      }
    }
  });
}
