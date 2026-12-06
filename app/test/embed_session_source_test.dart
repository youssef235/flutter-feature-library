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
  sessionJsonTests();
}

void sessionJsonTests() {
  group('stored session token', () {
    test('reads a plain session object', () {
      expect(
        EmbedRoute.tokenFromSessionJson('{"token":"abc","email":"x"}'),
        'abc',
      );
    });

    test('reads a session stored as a JSON string of JSON', () {
      expect(
        EmbedRoute.tokenFromSessionJson('"{\\"token\\":\\"abc\\"}"'),
        'abc',
      );
    });

    test('no session, empty token and junk all read as null', () {
      expect(EmbedRoute.tokenFromSessionJson(null), isNull);
      expect(EmbedRoute.tokenFromSessionJson(''), isNull);
      expect(EmbedRoute.tokenFromSessionJson('{"token":""}'), isNull);
      expect(EmbedRoute.tokenFromSessionJson('not json'), isNull);
      expect(EmbedRoute.tokenFromSessionJson('[1,2]'), isNull);
    });
  });
}
