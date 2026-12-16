import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:app_core/app_core.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Loads the real faces so the render reads like the app.
Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final path in paths) {
      final bytes = await File(path).readAsBytes();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  await load('Alexandria', [
    '/home/sandbox/flutter-feature-library/app/assets/fonts/Alexandria-SemiBold.ttf',
    '/home/sandbox/flutter-feature-library/app/assets/fonts/Alexandria-Bold.ttf',
  ]);
  await load('IBMPlexSansArabic', [
    '/home/sandbox/flutter-feature-library/app/assets/fonts/IBMPlexSansArabic-Regular.ttf',
    '/home/sandbox/flutter-feature-library/app/assets/fonts/IBMPlexSansArabic-Medium.ttf',
    '/home/sandbox/flutter-feature-library/app/assets/fonts/IBMPlexSansArabic-SemiBold.ttf',
  ]);
  final sdk =
      Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['HOME']}/flutter';
  await load('MaterialIcons', [
    '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
}

/// The restaurant home as the owner's customer sees it.
/// Run with `SHOTS=1 flutter test test/shots/menu_home_shot_test.dart`
/// from the repository root (the fonts are the app's assets).
void main() {
  if (Platform.environment['SHOTS'] != '1') return;
  setUpAll(_loadFonts);

  testWidgets('restaurant home', (tester) async {
    Directory('/tmp/shots').createSync(recursive: true);
    final cubit = CatalogCubit(
      repository: const FakeCatalogRepository(),
      eventBus: EventBus(),
    );
    await cubit.load(FakeCatalogRepository.sampleRestaurantId);
    tester.view.physicalSize = const Size(430, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The generated app's own look: light, with the restaurant tint.
    MidnightThemeConfig.light = true;
    addTearDown(MidnightThemeConfig.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: Midnight.theme(MidnightTint.amber),
          home: BlocProvider.value(
            value: cubit,
            child: MenuScreen(onItemTap: (_) {}),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.runAsync(() async {
      final b = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const Key('shot')),
      );
      final img = await b.toImage(pixelRatio: 1);
      final d = await img.toByteData(format: ImageByteFormat.png);
      await File('/tmp/shots/menu_home.png')
          .writeAsBytes(d!.buffer.asUint8List());
    });
  });
}
