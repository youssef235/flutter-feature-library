import 'dart:io';
import 'dart:ui' as ui;

import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/build_config.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Renders the same screen twice, side by side: the template look the preview
/// showed before, and the app's own look it shows now. Local render, not a
/// browser screenshot.
/// Run with `SHOTS=1 flutter test test/shots/embed_look_shots_test.dart`.
void main() {
  if (Platform.environment['SHOTS'] != '1') return;

  setUpAll(() async {
    final bytes = await File('assets/fonts/Cairo.ttf').readAsBytes();
    final loader = FontLoader('Cairo')
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await loader.load();
  });

  Widget screen(String title, Color accent) => Container(
    color: Midnight.bg,
    padding: const EdgeInsets.all(18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Midnight.ink,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Midnight.glass,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Midnight.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'طلبات النهاردة',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  color: Midnight.muted,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '٢٤ طلب',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Midnight.ink,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'اعرض الطلبات',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  testWidgets('embed look: template vs the app own look', (t) async {
    t.view.physicalSize = const Size(820, 420);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);

    // Before: the template color, dark, no app colors.
    MidnightThemeConfig.reset();
    MidnightThemeConfig.primary = Color(AppTemplate.store.colorValue);
    final templateColor = MidnightThemeConfig.primary!;
    final before = screen('قبل: لون القالب', templateColor);

    // After: the app's own mode and colors, as the preview URL carries them.
    BuildConfig.applyEmbedLook(const {
      'm': 'dark',
      'p': 'C2410C',
      's': '0F766E',
      'c': '1C1917',
      'b': '0C0A09',
    });
    final after = screen('بعد: شكل التطبيق', MidnightThemeConfig.primary!);

    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: RepaintBoundary(
          key: const Key('shot'),
          child: Row(
            children: [
              Expanded(child: before),
              Expanded(child: after),
            ],
          ),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 50));

    await t.runAsync(() async {
      final boundary = t.renderObject<RenderRepaintBoundary>(
        find.byKey(const Key('shot')),
      );
      final image = await boundary.toImage(pixelRatio: 1);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      Directory('/tmp/shots').createSync(recursive: true);
      await File('/tmp/shots/embed-look.png').writeAsBytes(
        data!.buffer.asUint8List(),
      );
    });
    MidnightThemeConfig.reset();
  });
}
