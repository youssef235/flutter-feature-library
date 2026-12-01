import 'package:banna_app/design/layouts/screen_layouts.dart';
import 'package:banna_app/design/theme/design_theme.dart';
import 'package:banna_app/design/tokens/design_tokens.dart';
import 'package:app_core/app_core.dart' show Midnight, MidnightTint;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'the design layer gives the theme the host used inline before step 8',
    () {
      expect(designTint, MidnightTint.platform);
      final a = designTheme();
      final b = Midnight.theme(MidnightTint.platform);
      expect(a.colorScheme, b.colorScheme);
      expect(a.scaffoldBackgroundColor, b.scaffoldBackgroundColor);
      expect(a.brightness, b.brightness);
      expect(wideLayoutMinWidth, 720);
    },
  );
}
