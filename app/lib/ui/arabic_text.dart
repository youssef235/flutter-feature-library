import 'package:material_ui/material_ui.dart';

import 'pui.dart';

/// The Arabic families, in the order a missing glyph should fall back.
///
/// Two, not one: Alexandria is the display family and ships only SemiBold and
/// Bold, so a character it does not carry must reach a text family that has it.
const List<String> kArabicFallback = ['IBMPlexSansArabic', 'NotoSansArabic'];

/// The families the build actually ships, all of them Arabic-capable. A theme
/// whose own family is anything else (Roboto, the engine default) is not a
/// choice: it is the absence of one, and it is replaced.
const Set<String> kArabicFamilies = {
  'Alexandria',
  'IBMPlexSansArabic',
  'NotoSansArabic',
  'Cairo',
};

/// One text style, guaranteed to name an Arabic family.
///
/// A style that leaves `fontFamily` null does not inherit the theme's family
/// when a widget puts it in a `DefaultTextStyle` of its own: `Text` merges the
/// ambient style with its own, and a null family stays null. The engine then
/// draws with its default font, which has no Arabic at all, and the web build
/// answers the fallback request with whatever the pack holds. That is how a
/// SnackBar, a dialog or a toast ends up as boxes while the page behind it
/// reads fine.
TextStyle withArabicFont(TextStyle style, {String family = Pui.font}) =>
    style.copyWith(
      fontFamily: style.fontFamily ?? family,
      fontFamilyFallback: kArabicFallback,
    );

TextStyle? _maybe(TextStyle? style, String family) =>
    style == null ? null : withArabicFont(style, family: family);

ButtonStyle? _button(ButtonStyle? style, String family) {
  final base = style;
  if (base == null) return null;
  final textStyle = base.textStyle;
  return base.copyWith(
    textStyle: WidgetStateProperty.resolveWith((states) {
      final s = textStyle?.resolve(states);
      return s == null ? null : withArabicFont(s, family: family);
    }),
  );
}

/// The one place that makes it impossible for a text style in this app to lose
/// the Arabic font.
///
/// Every style the theme can hand to a widget is walked: the text themes, and
/// the component styles that carry a `TextStyle` of their own (SnackBar, dialog,
/// app bar, buttons, chips, list tiles, inputs). Components that take no style
/// inherit the text theme, which is covered here too. `test/arabic_theme_test`
/// walks the same fields and fails if any of them resolves to a font without
/// Arabic coverage, so a new component style added later cannot slip through
/// silently.
ThemeData withArabicText(ThemeData theme, {String? family}) {
  final own = family ?? theme.textTheme.bodyMedium?.fontFamily;
  final f = own != null && kArabicFamilies.contains(own) ? own : Pui.font;
  return theme.copyWith(
    textTheme: theme.textTheme.apply(
      fontFamily: f,
      fontFamilyFallback: kArabicFallback,
    ),
    primaryTextTheme: theme.primaryTextTheme.apply(
      fontFamily: f,
      fontFamilyFallback: kArabicFallback,
    ),
    snackBarTheme: theme.snackBarTheme.copyWith(
      contentTextStyle: _maybe(theme.snackBarTheme.contentTextStyle, f) ??
          TextStyle(
            fontFamily: f,
            fontFamilyFallback: kArabicFallback,
            fontSize: 13,
          ),
    ),
    dialogTheme: theme.dialogTheme.copyWith(
      titleTextStyle: _maybe(theme.dialogTheme.titleTextStyle, f),
      contentTextStyle: _maybe(theme.dialogTheme.contentTextStyle, f),
    ),
    appBarTheme: theme.appBarTheme.copyWith(
      titleTextStyle: _maybe(theme.appBarTheme.titleTextStyle, f),
      toolbarTextStyle: _maybe(theme.appBarTheme.toolbarTextStyle, f),
    ),
    chipTheme: theme.chipTheme.copyWith(
      labelStyle: _maybe(theme.chipTheme.labelStyle, f),
      secondaryLabelStyle: _maybe(theme.chipTheme.secondaryLabelStyle, f),
    ),
    listTileTheme: theme.listTileTheme.copyWith(
      titleTextStyle: _maybe(theme.listTileTheme.titleTextStyle, f),
      subtitleTextStyle: _maybe(theme.listTileTheme.subtitleTextStyle, f),
      leadingAndTrailingTextStyle:
          _maybe(theme.listTileTheme.leadingAndTrailingTextStyle, f),
    ),
    inputDecorationTheme: theme.inputDecorationTheme.copyWith(
      labelStyle: _maybe(theme.inputDecorationTheme.labelStyle, f),
      hintStyle: _maybe(theme.inputDecorationTheme.hintStyle, f),
      helperStyle: _maybe(theme.inputDecorationTheme.helperStyle, f),
      errorStyle: _maybe(theme.inputDecorationTheme.errorStyle, f),
      prefixStyle: _maybe(theme.inputDecorationTheme.prefixStyle, f),
      suffixStyle: _maybe(theme.inputDecorationTheme.suffixStyle, f),
      counterStyle: _maybe(theme.inputDecorationTheme.counterStyle, f),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: _button(theme.filledButtonTheme.style, f),
    ),
    textButtonTheme: TextButtonThemeData(
      style: _button(theme.textButtonTheme.style, f),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: _button(theme.elevatedButtonTheme.style, f),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: _button(theme.outlinedButtonTheme.style, f),
    ),
    tooltipTheme: theme.tooltipTheme.copyWith(
      textStyle: _maybe(theme.tooltipTheme.textStyle, f),
    ),
    popupMenuTheme: theme.popupMenuTheme.copyWith(
      textStyle: _maybe(theme.popupMenuTheme.textStyle, f),
    ),
  );
}

/// Every style in [theme] that a widget can be handed, for the coverage test.
Map<String, TextStyle?> arabicTextStyles(ThemeData theme) {
  final t = theme.textTheme;
  return {
    'textTheme.displayLarge': t.displayLarge,
    'textTheme.displayMedium': t.displayMedium,
    'textTheme.displaySmall': t.displaySmall,
    'textTheme.headlineLarge': t.headlineLarge,
    'textTheme.headlineMedium': t.headlineMedium,
    'textTheme.headlineSmall': t.headlineSmall,
    'textTheme.titleLarge': t.titleLarge,
    'textTheme.titleMedium': t.titleMedium,
    'textTheme.titleSmall': t.titleSmall,
    'textTheme.bodyLarge': t.bodyLarge,
    'textTheme.bodyMedium': t.bodyMedium,
    'textTheme.bodySmall': t.bodySmall,
    'textTheme.labelLarge': t.labelLarge,
    'textTheme.labelMedium': t.labelMedium,
    'textTheme.labelSmall': t.labelSmall,
    'snackBarTheme.contentTextStyle': theme.snackBarTheme.contentTextStyle,
    'dialogTheme.titleTextStyle': theme.dialogTheme.titleTextStyle,
    'dialogTheme.contentTextStyle': theme.dialogTheme.contentTextStyle,
    'appBarTheme.titleTextStyle': theme.appBarTheme.titleTextStyle,
    'appBarTheme.toolbarTextStyle': theme.appBarTheme.toolbarTextStyle,
    'chipTheme.labelStyle': theme.chipTheme.labelStyle,
    'listTileTheme.titleTextStyle': theme.listTileTheme.titleTextStyle,
    'listTileTheme.subtitleTextStyle': theme.listTileTheme.subtitleTextStyle,
    'inputDecorationTheme.labelStyle': theme.inputDecorationTheme.labelStyle,
    'inputDecorationTheme.hintStyle': theme.inputDecorationTheme.hintStyle,
    'inputDecorationTheme.errorStyle': theme.inputDecorationTheme.errorStyle,
    'tooltipTheme.textStyle': theme.tooltipTheme.textStyle,
    'popupMenuTheme.textStyle': theme.popupMenuTheme.textStyle,
  };
}
