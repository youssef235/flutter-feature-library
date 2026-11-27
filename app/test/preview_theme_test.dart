import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:banna_app/build_config.dart';

void main() {
  test(
    'preview applies the template look and restores the platform theme',
    () async {
      MidnightThemeConfig.reset();
      var rebuilds = 0;
      BuildConfig.rebuildHost = () => rebuilds++;
      bool? lightInside;
      Color? primaryInside;
      await BuildConfig.withPreviewTheme(0xFF0D9488, () async {
        lightInside = MidnightThemeConfig.light;
        primaryInside = MidnightThemeConfig.primary;
      });
      expect(lightInside, isTrue);
      expect(primaryInside, const Color(0xFF0D9488));
      expect(MidnightThemeConfig.light, isFalse);
      expect(MidnightThemeConfig.primary, isNull);
      expect(rebuilds, 2);
      BuildConfig.rebuildHost = null;
    },
  );
}
