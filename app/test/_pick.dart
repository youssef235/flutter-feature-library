import 'dart:io';
import 'dart:ui' as ui;

import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../lib/apps_store.dart';
import '../lib/generated/registry.g.dart';
import '../lib/host/registry_env.dart';
import '../lib/pages/wizard/component_picker.dart';
import '../lib/ui/pui.dart';

void main() {
  setUpAll(() async {
    for (final e in {
      'Alexandria': [
        'assets/fonts/Alexandria-SemiBold.ttf',
        'assets/fonts/Alexandria-Bold.ttf',
      ],
      'IBMPlexSansArabic': [
        'assets/fonts/IBMPlexSansArabic-Regular.ttf',
        'assets/fonts/IBMPlexSansArabic-Medium.ttf',
        'assets/fonts/IBMPlexSansArabic-SemiBold.ttf',
      ],
    }.entries) {
      final loader = FontLoader(e.key);
      for (final p in e.value) {
        loader.addFont(
          Future.value(ByteData.view(File(p).readAsBytesSync().buffer)),
        );
      }
      await loader.load();
    }
    final icons = File(
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ).readAsBytesSync();
    await (FontLoader('MaterialIcons')
          ..addFont(Future.value(ByteData.view(icons.buffer))))
        .load();
  });

  testWidgets('picker wide', (tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final features = buildRegistry(
      RegistryEnv(
        context: FeatureContext(
          eventBus: EventBus(),
          storage: InMemoryKeyValueStore(),
        ),
        apiClient: null,
        authConfig: const AuthConfig(),
        authBasePath: '/api',
        themeModeConfig: null,
      ),
    );
    final template = AppTemplate.all.first;
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('shot'),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: Pui.theme(),
          home: PuiScaffold(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(120, 18, 120, 40),
              children: [
                const PuiBrand(),
                const SizedBox(height: 18),
                ComponentPicker(
                  features: features,
                  template: template,
                  selected: {features.first.id},
                  onChanged: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final boundary = tester.firstRenderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('shot')),
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 1);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File('/downloads/picker_1440.png').writeAsBytesSync(
        data!.buffer.asUint8List(),
      );
    });
  });
}
