import 'dart:io';

import 'package:banna_app/component_info.dart';
import 'package:banna_app/feature_art_paths.dart';
import 'package:banna_app/ui/feature_art.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('every component has art or is an explicit fallback', () {
    for (final id in componentInfo.keys) {
      expect(
        featureArtPaths.containsKey(id) || featureArtFallbackIds.contains(id),
        isTrue,
        reason:
            '$id has no art in featureArtPaths and is not a listed fallback',
      );
    }
  });

  test('every art path points at a real, non-empty svg file', () {
    for (final e in featureArtPaths.entries) {
      final f = File(e.value);
      expect(f.existsSync(), isTrue, reason: '${e.key}: ${e.value} missing');
      expect(f.lengthSync(), greaterThan(0), reason: '${e.key} is empty');
      expect(f.readAsStringSync().contains('<svg'), isTrue);
    }
  });

  testWidgets(
    'a component with art draws its svg, one without draws the icon',
    (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              FeatureArt(id: 'auth', fallbackIcon: Icons.lock_rounded),
              FeatureArt(id: 'no_such_component', fallbackIcon: Icons.star),
            ],
          ),
        ),
      );
      expect(find.byType(SvgPicture), findsOneWidget);
      expect(find.byIcon(Icons.star), findsOneWidget);
    },
  );
}
