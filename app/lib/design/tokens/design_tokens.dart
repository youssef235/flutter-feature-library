// DESIGN-LAYER
// Shared, value-only design tokens for Arabic-first feature interfaces.
import 'package:app_core/app_core.dart' show MidnightThemeConfig;

import 'package:material_ui/material_ui.dart';

abstract final class DesignColors {
  static const primary = Color(0xFF176B5B);
  static const onPrimary = Color(0xFFFFFFFF);
  static const secondary = Color(0xFF8A4E25);
  static const onSecondary = Color(0xFFFFFFFF);
  static const error = Color(0xFFB3261E);
  static const onError = Color(0xFFFFFFFF);

  static const lightSurface = Color(0xFFFFFFFF);
  static const lightBackground = Color(0xFFF6F8F7);
  static const lightForeground = Color(0xFF17211E);
  static const lightMuted = Color(0xFF52615C);
  static const lightOutline = Color(0xFFD7E0DC);

  static const darkSurface = Color(0xFF202925);
  static const darkBackground = Color(0xFF111815);
  static const darkForeground = Color(0xFFE6EEE9);
  static const darkMuted = Color(0xFFB4C2BC);
  static const darkOutline = Color(0xFF43514B);
}

abstract final class DesignSpacing {
  static const double x1 = 4;
  static const double x2 = 8;
  static const double x3 = 12;
  static const double x4 = 16;
  static const double x6 = 24;
  static const double x8 = 32;
}

abstract final class DesignRadius {
  static const double small = 8;
  static const double medium = 12;
  static const double large = 20;
  static const double pill = 999;
}

abstract final class DesignElevation {
  static const double flat = 0;
  static const double card = 1;
  static const double raised = 3;
}

abstract final class DesignTypography {
  /// The family the generated app draws with. The owner picks it in the
  /// dashboard; [MidnightThemeConfig] carries the choice into the build, so
  /// this reads it instead of naming one fixed family.
  static String get arabicFontFamily => MidnightThemeConfig.textFont;
  static const double compactLineHeight = 1.45;
  static const double bodyLineHeight = 1.7;
  static const double headingLineHeight = 1.35;
}

abstract final class DesignMotion {
  static const Duration quick = Duration(milliseconds: 160);
  static const Duration standard = Duration(milliseconds: 240);
  static const Duration emphasized = Duration(milliseconds: 320);
  static const Curve curve = Curves.easeOutCubic;
  static const Curve reverseCurve = Curves.easeInCubic;
}
