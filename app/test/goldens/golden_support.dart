import 'dart:io';
import 'dart:ui' as ui;

import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show Widget;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The generated app is a phone app. Every app golden is rendered at this
/// size so a change in layout shows up as a pixel diff, not as a size change.
const Size appGoldenSize = Size(390, 844);

/// Loads the app's real fonts, the ones pubspec.yaml bundles: without them
/// every golden renders text in the test fallback face, which is wider than
/// the design's and hides (or invents) overflows.
Future<void> loadGoldenFonts() async {
  const families = <String, List<String>>{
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
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      final bytes = await File(path).readAsBytes();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }
  final sdk =
      Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['HOME']}/flutter';
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      Future.value(
        ByteData.view(
          (await File(
            '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
          ).readAsBytes()).buffer,
        ),
      ),
    );
  await icons.load();
}

/// Pumps [app] at the app size with a fixed text scale, then lets every
/// animation settle for a fixed number of frames, so two runs of the same
/// commit produce the same pixels.
Future<void> pumpGolden(
  WidgetTester tester,
  Widget app, {
  Size size = appGoldenSize,
  int pumps = 8,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 1;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
  await tester.pumpWidget(app);
  for (var i = 0; i < pumps; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

/// Signs in on the composed app so the golden shows the screens a customer
/// actually sees, not the sign-in wall.
Future<void> signInGolden(WidgetTester tester, List<FeatureModule> features) async {
  final auth = features.whereType<AuthFeature>().first;
  await tester.runAsync(() => auth.cubit.signIn('user@banna.app', 'password123'));
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

/// The image bytes of [finder]'s nearest repaint boundary, for the rare case
/// where a test needs to compare two renders instead of one against a file.
Future<ui.Image> captureGolden(WidgetTester tester, Finder finder) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.ancestor(of: finder, matching: find.byType(RepaintBoundary)).first,
  );
  return boundary.toImage(pixelRatio: 1);
}
