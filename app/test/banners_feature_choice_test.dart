import 'package:banna_app/apps_store.dart';
import 'package:banna_app/component_info.dart';
import 'package:banna_app/feature_groups.g.dart';
import 'package:flutter_test/flutter_test.dart';

/// The home banner strip is the owner's choice: every template offers it, and
/// no template turns it on for him.
void main() {
  test('every template offers the banners feature', () {
    for (final t in AppTemplate.all) {
      expect(t.allows('banners'), isTrue, reason: t.id);
    }
  });

  test('no template picks banners for the owner', () {
    for (final t in AppTemplate.all) {
      expect(
        t.components.contains('banners'),
        isFalse,
        reason: '${t.id} would arrive with banners already on',
      );
    }
  });

  test('the picker lists banners with its own Arabic line', () {
    final info = componentInfo['banners'];
    expect(info, isNotNull, reason: 'the wizard would show the raw id');
    expect(
      RegExp(r'[\u0600-\u06FF]').hasMatch(info!.what),
      isTrue,
      reason: 'the line is the owner-facing copy, so it is Arabic',
    );
    expect(info.adds, isNotEmpty);

    // The catalog the picker draws from knows the feature.
    expect(featureGroups.containsKey('banners'), isTrue);
  });

  test('a chosen banner feature stays off until the owner ticks it', () {
    // What the wizard prefills is the template's own components, and the
    // template's allows() is only a permission, never a selection.
    final store = AppTemplate.store;
    expect(store.components, isNot(contains('banners')));
    expect(store.allows('banners'), isTrue);
  });
}
