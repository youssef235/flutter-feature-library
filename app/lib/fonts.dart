import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_core/app_core.dart';

import 'ui/arabic_text.dart';
import 'ui/pui.dart';

/// The app's bundled families, file by file.
///
/// They are shipped as plain assets, not as `pubspec.yaml` `fonts:`. A family
/// declared there is fetched by the web loader before the first frame — all
/// four of them, ~920KB compressed, while a screen draws with one or two. Here
/// the app loads the families it is about to draw with, then the rest once the
/// first frame is on screen.
/// Each family ships twice: `.ttf` for the platforms whose text engine wants it
/// and `.woff2` for the web, which is about half the bytes over the wire. Both
/// are subsets — see tools/subset_fonts.py.
const Map<String, List<String>> bundledFontFiles = {
  'NotoSansArabic': ['assets/fonts/NotoSansArabic'],
  'Cairo': ['assets/fonts/Cairo'],
  'Alexandria': [
    'assets/fonts/Alexandria-SemiBold',
    'assets/fonts/Alexandria-Bold',
  ],
  'IBMPlexSansArabic': [
    'assets/fonts/IBMPlexSansArabic-Regular',
    'assets/fonts/IBMPlexSansArabic-Medium',
    'assets/fonts/IBMPlexSansArabic-SemiBold',
  ],
};

/// The file for [stem] on this platform.
String fontAssetPath(String stem) => '$stem.${kIsWeb ? 'woff2' : 'ttf'}';

/// Registers one bundled family under its own name. Unknown names are a no-op,
/// so a family the build never shipped cannot stop the app.
Future<void> loadFontFamily(String family) async {
  final files = bundledFontFiles[family];
  if (files == null || files.isEmpty) return;
  final loader = FontLoader(family);
  for (final stem in files) {
    loader.addFont(rootBundle.load(fontAssetPath(stem)));
  }
  await loader.load();
}

/// The families the first frame can name, loaded before `runApp`.
///
/// It is not enough to load the owner's two picks. Every Text in the app is
/// painted with a style that names a family and a fallback chain, and a
/// screen can pin a family of its own (the design screen pins Cairo). A
/// family asked for before it is registered does not fall back to Arabic on
/// the web: it draws boxes. So everything the first paint can reach is
/// loaded here, and the rest after the frame.
///
/// [MidnightThemeConfig] is set by the build (the owner's font pick) before
/// this runs.
Set<String> primaryFontFamilies() => <String>{
  MidnightThemeConfig.displayFont,
  MidnightThemeConfig.textFont,
  // The chain every Text falls back to (arabic_text.dart) and the family the
  // app-wide DefaultTextStyle names (pui.dart).
  ...kArabicFallback,
  Pui.font,
  // Pinned by the design screen's own styles.
  'Cairo',
};

Future<void> loadPrimaryFonts({
  Future<void> Function(String family)? load,
}) async {
  // Together, not one after another. Each family used to await the previous
  // family's bytes, so a cold start queued seven font files in a row before
  // anything could paint: measured 30 Dec 2026, the fonts held the first frame
  // for 3.4s of a 17.9s start on a warm-ish cache, and they are a larger share
  // of a cold one. The set is the same one, loaded before the same first
  // frame; only the waiting overlaps. [load] is the test seam.
  final loader = load ?? loadFontFamily;
  await Future.wait(primaryFontFamilies().map(loader));
}

/// Everything else, after the first frame: nothing the opening screen draws
/// waits for these.
Future<void> loadDeferredFonts() async {
  final primary = primaryFontFamilies();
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
