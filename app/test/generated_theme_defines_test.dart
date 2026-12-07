import 'package:app_core/app_core.dart';
import 'package:banna_app/host/generated_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The generated app's colours arrive as `--dart-define` build values. This
/// walks the same path a real build walks (`GeneratedConfig.applyTheme`) and
/// checks the tokens the screens paint with, so a define that stops reaching
/// the theme fails here instead of in a customer's app.
///
/// Run it with the defines; without them it has nothing to check and skips:
///   flutter test test/generated_theme_defines_test.dart \
///     --dart-define=BANNA_PRIMARY=0D9488 --dart-define=BANNA_CARD=FFF1E6 \
///     --dart-define=BANNA_BG=FAF7F2 --dart-define=BANNA_THEME_MODE=light
const _primary = String.fromEnvironment('BANNA_PRIMARY');
const _secondary = String.fromEnvironment('BANNA_SECONDARY');
const _card = String.fromEnvironment('BANNA_CARD');
const _background = String.fromEnvironment('BANNA_BG');
const _mode = String.fromEnvironment('BANNA_THEME_MODE');

void main() {
  tearDown(MidnightThemeConfig.reset);

  test('the build defines reach the tokens the screens paint with', () {
    if (_primary.isEmpty &&
        _secondary.isEmpty &&
        _card.isEmpty &&
        _background.isEmpty) {
      markTestSkipped('no BANNA_* colour defines in this run');
      return;
    }
    GeneratedConfig.applyTheme();

    if (_primary.isNotEmpty) {
      final want = MidnightThemeConfig.parseHex('#$_primary');
      expect(want, isNotNull, reason: 'BANNA_PRIMARY is not RRGGBB');
      // The accent the buttons and badges use.
      expect(MidnightTint.violet.acc, want);
    }
    if (_secondary.isNotEmpty) {
      expect(
        MidnightTint.violet.acc2,
        MidnightThemeConfig.parseHex('#$_secondary'),
      );
    }
    if (_card.isNotEmpty) {
      // The surface a card sits on.
      expect(Midnight.glass, MidnightThemeConfig.parseHex('#$_card'));
    }
    if (_background.isNotEmpty) {
      expect(Midnight.bg, MidnightThemeConfig.parseHex('#$_background'));
    }
    expect(MidnightThemeConfig.light, _mode != 'dark');
  });
}
