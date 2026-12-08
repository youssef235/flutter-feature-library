// DESIGN-LAYER
// Light and dark Material themes composed only from shared design tokens.

import 'package:material_ui/material_ui.dart';

import 'package:app_core/app_core.dart' show MidnightThemeConfig;

import '../tokens/design_tokens.dart';

/// Keeps the generated host's existing light-theme entry point stable.
ThemeData designTheme() => DesignTheme.light();

abstract final class DesignTheme {
  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final foreground = isDark
        ? DesignColors.darkForeground
        : DesignColors.lightForeground;
    final muted = isDark ? DesignColors.darkMuted : DesignColors.lightMuted;
    final surface = isDark
        ? DesignColors.darkSurface
        : DesignColors.lightSurface;
    final outline = isDark
        ? DesignColors.darkOutline
        : DesignColors.lightOutline;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: DesignColors.primary,
      onPrimary: DesignColors.onPrimary,
      secondary: DesignColors.secondary,
      onSecondary: DesignColors.onSecondary,
      error: DesignColors.error,
      onError: DesignColors.onError,
      surface: surface,
      onSurface: foreground,
      surfaceContainerHighest: isDark
          ? const Color(0xFF303A35)
          : const Color(0xFFEAF0ED),
      onSurfaceVariant: muted,
      outline: outline,
      outlineVariant: outline,
      shadow: const Color(0xFF000000),
      scrim: const Color(0xFF000000),
      inverseSurface: isDark
          ? DesignColors.lightSurface
          : DesignColors.darkSurface,
      onInverseSurface: isDark
          ? DesignColors.lightForeground
          : DesignColors.darkForeground,
      inversePrimary: isDark
          ? const Color(0xFF8BD3BC)
          : const Color(0xFF3D806F),
      surfaceTint: DesignColors.primary,
    );

    final textTheme = Typography.material2021().black
        .apply(
          bodyColor: foreground,
          displayColor: foreground,
          fontFamily: DesignTypography.arabicFontFamily,
        )
        .copyWith(
          bodyLarge: TextStyle(
            color: foreground,
            height: DesignTypography.bodyLineHeight,
            fontFamily: DesignTypography.arabicFontFamily,
          ),
          bodyMedium: TextStyle(
            color: foreground,
            height: DesignTypography.bodyLineHeight,
            fontFamily: DesignTypography.arabicFontFamily,
          ),
          bodySmall: TextStyle(
            color: muted,
            height: DesignTypography.compactLineHeight,
            fontFamily: DesignTypography.arabicFontFamily,
          ),
          titleLarge: TextStyle(
            color: foreground,
            height: DesignTypography.headingLineHeight,
            fontWeight: FontWeight.w700,
            fontFamily: DesignTypography.arabicFontFamily,
          ),
          titleMedium: TextStyle(
            color: foreground,
            height: DesignTypography.headingLineHeight,
            fontWeight: FontWeight.w600,
            fontFamily: DesignTypography.arabicFontFamily,
          ),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark
          ? DesignColors.darkBackground
          : DesignColors.lightBackground,
      fontFamily: DesignTypography.arabicFontFamily,
      textTheme: textTheme,
      visualDensity: VisualDensity.standard,
      splashFactory: InkSparkle.splashFactory,
      cardTheme: CardThemeData(
        color: surface,
        elevation: DesignElevation.card,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignRadius.large * MidnightThemeConfig.radiusScale),
          side: BorderSide(color: outline),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: DesignSpacing.x4,
          vertical: DesignSpacing.x3,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignRadius.medium),
          borderSide: BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignRadius.medium),
          borderSide: BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignRadius.medium),
          borderSide: const BorderSide(color: DesignColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignRadius.medium),
          borderSide: const BorderSide(color: DesignColors.error),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: DesignSpacing.x6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignRadius.medium),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: DesignSpacing.x6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignRadius.medium),
          ),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: DesignColors.primary,
        linearTrackColor: Color(0x33276F5F),
      ),
    );
  }
}
