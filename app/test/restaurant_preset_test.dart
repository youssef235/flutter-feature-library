import 'package:banna_app/presets/presets.dart';
import 'package:banna_app/presets/presets.g.dart';
import 'package:banna_app/restaurant_config.dart';
import 'package:flutter_test/flutter_test.dart';

/// P2-E step 5: which builds get the sample restaurant is preset data, not a
/// comparison with the template name 'restaurant'.
void main() {
  tearDown(() => Presets.debugSet(null));

  test('a preset that asks for the sample restaurant gets it', () {
    Presets.debugSet([
      ...builtInPresets,
      const Preset(
        id: 'cafe',
        previewAppId: null,
        sampleRestaurant: true,
        tabs: [PresetTab('القائمة', 'Menu', 'restaurant_menu_rounded', '/cafe-menu')],
      ),
    ]);
    expect(RestaurantDefaults.idFor(template: 'cafe', env: ''), isEmpty);
    // The preset's sample name is the fallback: an app with its own title
    // keeps that title, so the sample name is what is left when there is no
    // title at all.
    expect(
      RestaurantDefaults.nameFor(template: 'cafe', env: '', appTitle: ''),
      'مطعم الشرق',
    );
    expect(
      RestaurantDefaults.nameFor(template: 'cafe', env: '', appTitle: 'T'),
      'T',
      reason: 'a real app title is never replaced by the sample name',
    );
  });

  test('the built-in presets keep the old answer for every template id', () {
    for (final e in {
      'restaurant': true,
      '': true, // the platform app
      'store': false,
      'bookings': false,
      'blank': false, // not a preset
    }.entries) {
      expect(RestaurantDefaults.appliesTo(e.key), e.value, reason: e.key);
    }
  });

  test('turning the flag off in the data removes the defaults', () {
    Presets.debugSet([
      for (final p in builtInPresets)
        Preset(
          id: p.id,
          previewAppId: p.previewAppId,
          sampleRestaurant: false,
          tabs: p.tabs,
        ),
    ]);
    expect(RestaurantDefaults.idFor(template: 'restaurant', env: ''), isEmpty);
    expect(RestaurantDefaults.idFor(template: '', env: ''), isEmpty);
  });
}
