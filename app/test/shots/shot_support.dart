import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Loads the real fonts so test renders look like the web build.
Future<void> loadShotFonts() async {
  Future<void> load(String family, String path) async {
    final bytes = await File(path).readAsBytes();
    final loader = FontLoader(family)
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await loader.load();
  }

  await load('NotoSansArabic', 'assets/fonts/NotoSansArabic.ttf');
  final sdk =
      Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['HOME']}/flutter';
  await load(
    'MaterialIcons',
    '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
}

/// Renders [widget] at [size] logical pixels and writes a PNG to [path].
Future<void> shoot(
  WidgetTester tester,
  Widget widget,
  Size size,
  String path, {
  Future<void> Function()? before,
  int pumps = 3,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  if (before != null) await tester.runAsync(before);
  await tester.pumpWidget(
    RepaintBoundary(key: const Key('shot'), child: widget),
  );
  for (var i = 0; i < pumps; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.runAsync(() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const Key('shot')),
    );
    final image = await boundary.toImage(pixelRatio: 1);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    await File(path).writeAsBytes(data!.buffer.asUint8List());
  });
}
