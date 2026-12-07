import 'package:app_core/app_core.dart';
import 'package:banna_app/shell/app_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The literal answer the backend sends for an app that never had colours
/// picked for it.
const _plain = <String, dynamic>{
  'mode': 'light',
  'primaryColor': '#111418',
  'secondaryColor': '#6B7280',
  'cardColor': '#FFFFFF',
  'backgroundColor': '#FFFFFF',
  'surface': '#FFFFFF',
  'onPrimary': '#FFFFFF',
  'isDefault': true,
};

/// tt12: an app whose owner picked a green from the dashboard.
const _green = <String, dynamic>{
  'mode': 'light',
  'primaryColor': '#16A34A',
  'secondaryColor': '#0EA5E9',
  'cardColor': '#FFFFFF',
  'backgroundColor': '#F3F7FF',
  'surface': '#FFFFFF',
  'onPrimary': '#FFFFFF',
  'isDefault': false,
};

void main() {
  setUp(MidnightThemeConfig.reset);

  test('a server theme colours the app with its own values', () {
    applyServerTheme(_plain);
    expect(MidnightThemeConfig.light, isTrue);
    expect(Midnight.accent, const Color(0xFF111418));
    expect(Midnight.bg, const Color(0xFFFFFFFF));
  });

  test('an app the owner re-coloured looks that way, not the default', () {
    applyServerTheme(_green);
    expect(Midnight.accent, const Color(0xFF16A34A));
    expect(Midnight.bg, const Color(0xFFF3F7FF));
  });

  test('no theme leaves the build its own colours', () {
    final before = Midnight.accent;
    applyServerTheme(null);
    applyServerTheme(const {});
    expect(Midnight.accent, before);
  });

  test('a server that still asks for dark gets the light look', () {
    applyServerTheme({..._plain, 'mode': 'dark'});
    expect(MidnightThemeConfig.light, isTrue);
  });
}
