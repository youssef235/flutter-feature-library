import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A demo/preview image that ships with the app is read from the bundle; a
/// backend URL keeps going through the network path, and no URL keeps the icon.
void main() {
  Future<Widget> pump(WidgetTester t, String? url) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 200,
            height: 200,
            child: ContentImage(imageUrl: url, color: const Color(0xFF7C3AED)),
          ),
        ),
      ),
    );
    await t.pump();
    return const SizedBox();
  }

  testWidgets('an asset: URL is read from the bundle', (t) async {
    await pump(t, 'asset:assets/placeholders/menu-classic-burger.png');
    final image = t.widget<Image>(find.byType(Image));
    expect(image.image, isA<AssetImage>());
    expect(
      (image.image as AssetImage).assetName,
      'assets/placeholders/menu-classic-burger.png',
    );
  });

  testWidgets('a backend URL still uses the network', (t) async {
    await pump(t, 'https://example.test/p.png');
    final image = t.widget<Image>(find.byType(Image));
    expect(image.image, isA<NetworkImage>());
  });

  testWidgets('no URL shows the icon instead of an image', (t) async {
    await pump(t, null);
    expect(find.byType(Image), findsNothing);
    expect(find.byIcon(neutralContentIcon), findsOneWidget);
  });
}
