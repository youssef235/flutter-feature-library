import 'dart:convert';
import 'dart:io';

import 'package:banna_app/feature_groups.dart';
import 'package:banna_app/feature_groups.g.dart';
import 'package:flutter_test/flutter_test.dart';

/// P2-E step 3: a feature's loader group comes from its manifest, and a
/// feature with no manifest entry is an error, not a restaurant feature.
void main() {
  test('a feature that is in no manifest is an error, not restaurant', () {
    expect(() => loaderGroupOf('does_not_exist'), throwsStateError);
    expect(() => loaderGroupOf('new_neutral_feature'), throwsStateError);
  });

  test('the map equals the real manifests (drift guard)', () {
    final dirs = Directory('../features')
        .listSync()
        .whereType<Directory>()
        .where((d) => File('${d.path}/feature.manifest.json').existsSync());
    final want = <String, String>{};
    for (final d in dirs) {
      final m = jsonDecode(
        File('${d.path}/feature.manifest.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      want[m['id'] as String] = m['category'] == 'core'
          ? 'core'
          : m['group'] as String;
    }
    // 33 since `booking_payment` joined the bookings group (its own
    // manifest); 32 was `prescription` joining as a store feature.
    expect(want.length, 33);
    expect(featureGroups, want);
  });

  test('same groups as the old switch, except the two it got wrong', () {
    // The old _groupOf: booking_*/my_bookings, store_*, the core four, and
    // everything else was 'restaurant'.
    String old(String id) {
      if (id.startsWith('booking_') || id == 'my_bookings') return 'bookings';
      if (id.startsWith('store_')) return 'store';
      if (const {'auth', 'profile', 'settings', 'notifications'}.contains(id)) {
        return 'core';
      }
      return 'restaurant';
    }

    final different = <String>{};
    for (final id in featureGroups.keys) {
      if (loaderGroupOf(id) != old(id)) different.add(id);
    }
    // admin, theme_mode and banners are shared features in their manifests;
    // the old default put them in restaurant by accident.
    // addresses is shared too: it belongs to the account, not to one
    // template, so a restaurant app and a store app both get it.
    // prescription is a store feature in its manifest; the old default put
    // every id that did not start with store_ into restaurant.
    expect(different, {
      'admin',
      'theme_mode',
      'banners',
      'addresses',
      'prescription',
    });
    expect(loaderGroupOf('banners'), 'shared');
    expect(loaderGroupOf('admin'), 'shared');
    expect(loaderGroupOf('theme_mode'), 'shared');
    expect(loaderGroupOf('addresses'), 'shared');
    expect(loaderGroupOf('orders'), 'restaurant');
    expect(loaderGroupOf('store_cart'), 'store');
    expect(loaderGroupOf('my_bookings'), 'bookings');
  });
}
