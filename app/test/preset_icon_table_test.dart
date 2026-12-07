import 'package:app_core/app_core.dart';
import 'package:banna_app/shell/preview_shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:banna_app/presets/presets.dart';

void main() {
  test('every preset icon name resolves through the one table', () {
    for (final name in Presets.iconKeys.keys) {
      final feature = Presets.iconKeys[name]!;
      expect(featureUiIconKeys.containsKey(feature), isTrue,
          reason: 'no ui key for feature "$feature" (preset icon "$name")');
    }
  });

  test('every drawn tab icon is a real icon of the set', () {
    Presets.tabs.forEach((id, tabs) {
      for (final t in tabs) {
        expect(t.iconKey, isNotNull, reason: '$id tab "${t.label}" has no key');
        expect(bannaIconKeys.contains(t.iconKey), isTrue,
            reason: '$id tab "${t.label}" asks for "${t.iconKey}"');
      }
    });
  });

  test('the store categories tab draws the grid, not the menu cup', () {
    final cats = <PreviewTab>[];
    Presets.tabs.forEach((id, tabs) {
      for (final t in tabs) {
        if (t.route == '/store-categories') cats.add(t);
      }
    });
    expect(cats, isNotEmpty);
    for (final t in cats) {
      expect(t.iconKey, 'ui_grid', reason: 'store categories tab "${t.label}"');
    }
  });

  test('an unmapped feature falls back instead of guessing', () {
    expect(uiIconKeyFor('nope-not-a-feature'), isNull);
    expect(uiIconKeyFor(null), isNull);
  });
}
