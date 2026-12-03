import 'package:banna_app/design/layouts/screen_layouts.dart';
import 'package:banna_app/design/theme/design_theme.dart';
import 'package:banna_app/design/tokens/design_tokens.dart';
import 'package:material_ui/material_ui.dart' show Brightness, ThemeData;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the design layer builds light and dark themes from the tokens', () {
    final ThemeData light = designTheme();
    final ThemeData dark = DesignTheme.dark();
    expect(light.brightness, Brightness.light);
    expect(dark.brightness, Brightness.dark);
    // Both come from the shared tokens, not from inline values.
    expect(light.colorScheme.primary, DesignColors.primary);
    expect(dark.colorScheme.primary, DesignColors.primary);
    expect(light.colorScheme.surface, DesignColors.lightSurface);
    expect(dark.colorScheme.surface, DesignColors.darkSurface);
    expect(
      light.textTheme.bodyMedium?.fontFamily,
      DesignTypography.arabicFontFamily,
    );
    expect(wideLayoutMinWidth, 720);
  });
}
