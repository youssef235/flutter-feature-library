import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_core/app_core.dart';

/// The app's bundled families, file by file.
///
/// They are shipped as plain assets, not as `pubspec.yaml` `fonts:`. A family
/// declared there is fetched by the web loader before the first frame — all
/// four of them, ~920KB compressed, while a screen draws with one or two. Here
/// the app loads the families it is about to draw with, then the rest once the
/// first frame is on screen.
const Map<String, List<String>> bundledFontFiles = {
  'NotoSansArabic': ['assets/fonts/NotoSansArabic.ttf'],
  'Cairo': ['assets/fonts/Cairo.ttf'],
  'Alexandria': [
    'assets/fonts/Alexandria-SemiBold.ttf',
    'assets/fonts/Alexandria-Bold.ttf',
  ],
  'IBMPlexSansArabic': [
    'assets/fonts/IBMPlexSansArabic-Regular.ttf',
    'assets/fonts/IBMPlexSansArabic-Medium.ttf',
    'assets/fonts/IBMPlexSansArabic-SemiBold.ttf',
  ],
};

/// Registers one bundled family under its own name. Unknown names are a no-op,
/// so a family the build never shipped cannot stop the app.
Future<void> loadFontFamily(String family) async {
  final files = bundledFontFiles[family];
  if (files == null || files.isEmpty) return;
  final loader = FontLoader(family);
  for (final path in files) {
    loader.addFont(rootBundle.load(path));
  }
  await loader.load();
}

/// The families the first screen draws with, loaded before `runApp`.
///
/// [MidnightThemeConfig] is set by the build (the owner's font pick) before
/// this runs, so an app built with one family loads exactly that one.
Future<void> loadPrimaryFonts() async {
  final families = <String>{
    MidnightThemeConfig.displayFont,
    MidnightThemeConfig.textFont,
  };
  for (final family in families) {
    await loadFontFamily(family);
  }
}

/// Everything else, after the first frame: nothing the opening screen draws
/// waits for these.
Future<void> loadDeferredFonts() async {
  final primary = <String>{
    MidnightThemeConfig.displayFont,
    MidnightThemeConfig.textFont,
  };
  for (final family in bundledFontFiles.keys) {
    if (primary.contains(family)) continue;
    await loadFontFamily(family);
  }
}

/// [loadPrimaryFonts] then [loadDeferredFonts] once the first frame is up.
/// Never throws: a font that failed to load falls back, it does not stop the
/// app from starting.
Future<void> loadFonts() async {
  try {
    await loadPrimaryFonts();
  } catch (_) {
    // The fallback family draws the screen; a missing font is not fatal.
  }
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(loadDeferredFonts().catchError((_) {}));
  });
}
