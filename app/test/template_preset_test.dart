import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/app_pages.dart';
import 'package:banna_app/presets/presets.dart';

import 'old_templates.dart';

void main() {
  test('every template value is the same as before it became preset data', () {
    expect(AppTemplate.all.map((t) => t.id).toList(), [
      'restaurant',
      'store',
      'bookings',
      'blank',
    ]);
    for (final e in oldTemplates.entries) {
      final t = AppTemplate.byId(e.key);
      expect(t.id, e.key);
      expect(t.title, e.value['title']);
      expect(t.kind, e.value['kind']);
      expect(t.blurb, e.value['blurb']);
      expect(t.screens, e.value['screens']);
      // The default template colour is now the app default, black (#111111):
      // the owner asked for white + black on 2026-12-07 instead of the old
      // per-template accent. Every other value still has to match the preset.
      expect(t.colorValue, 0xFF111111);
      expect(t.components, e.value['components']);
      expect(t.previewFeature, e.value['previewFeature']);
    }
  });

  test('template icons are the same as before', () {
    expect(templateIcon('restaurant'), Icons.restaurant_menu);
    expect(templateIcon('store'), Icons.layers_outlined);
    expect(templateIcon('bookings'), Icons.event_available);
    expect(templateIcon('blank'), Icons.add_box_outlined);
    expect(templateIcon('nope'), Icons.add_box_outlined);
  });

  test('blank is a preset without a preview', () {
    expect(Presets.has('blank'), isTrue);
    expect(Presets.tabs.containsKey('blank'), isFalse);
    expect(Presets.tabs.keys.toSet(), {'restaurant', 'store', 'bookings'});
  });

  test('wizard list and enabledFeatures read the preset data', () {
    // AppTemplate.all and the builder's feature list come from the same
    // generated list as the presets: no Dart edit per template.
    expect(AppTemplate.all.length, Presets.all.length);
    for (final id in Presets.all.map((p) => p.id)) {
      expect(AppTemplate.all.any((t) => t.id == id), isTrue, reason: id);
    }
  });

  test(
    'which template accepts any component is preset data, not an id check',
    () {
      expect(AppTemplate.blank.openComponents, isTrue);
      expect(AppTemplate.blank.allows('store_cart'), isTrue);
      for (final t in [
        AppTemplate.restaurant,
        AppTemplate.store,
        AppTemplate.bookings,
      ]) {
        expect(t.openComponents, isFalse, reason: t.id);
      }
      expect(AppTemplate.store.allows('booking_flow'), isFalse);
    },
  );
}
