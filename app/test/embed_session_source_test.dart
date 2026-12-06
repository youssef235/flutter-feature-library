import 'package:banna_app/shell/embed_route.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('embed session source', () {
    test('an embedded owner-app preview waits for the page', () {
      expect(
        EmbedRoute.waitsForParent(framed: true, hasOwnerApp: true),
        isTrue,
      );
    });

    test('a plain template preview never waits for a page', () {
      expect(
        EmbedRoute.waitsForParent(framed: true, hasOwnerApp: false),
        isFalse,
      );
      expect(
        EmbedRoute.waitsForParent(framed: false, hasOwnerApp: false),
        isFalse,
      );
    });

    test('an owner-app preview opened on its own signs in by itself', () {
      expect(
        EmbedRoute.waitsForParent(framed: false, hasOwnerApp: true),
        isFalse,
      );
    });
  });
}
