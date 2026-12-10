import 'package:banna_app/shell/embed_route.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  EmbedRoute? parse(String fragment) =>
      EmbedRoute.parse(Uri.parse('https://x.test/#$fragment'));

  test('accepts only tpl-<template> ids of templates that have a preview', () {
    expect(parse('/preview-embed/tpl-store')!.templateId, 'store');
    expect(parse('/preview-embed/tpl-restaurant')!.templateId, 'restaurant');
    expect(parse('/preview-embed/tpl-bookings')!.templateId, 'bookings');
    expect(parse('/preview-embed/tpl-blank')!.templateId, 'blank');
  });

  test('rejects anything that is not a template app id', () {
    for (final bad in [
      '/preview-embed/app_123',
      '/preview-embed/store',
      '/preview-embed/tpl-unknown',
      '/preview-embed/tpl-',
      '/preview-embed/',
      '/preview-embed/tpl-store/../x',
      '/preview-embed/tpl-store%2F..',
      '/preview-embed/TPL-store',
      '/preview-embed/user-1',
    ]) {
      final r = parse(bad);
      expect(r, isNotNull, reason: bad);
      expect(r!.isValid, isFalse, reason: bad);
      expect(r.templateId, isNull, reason: bad);
    }
  });

  test('a normal platform URL is not an embed', () {
    expect(parse('/apps'), isNull);
    expect(parse('/preview/store'), isNull);
    expect(EmbedRoute.parse(Uri.parse('https://x.test/')), isNull);
  });

  test('the parent builds the same-origin embed URL, with no token in it', () {
    final u = EmbedRoute.urlFor('store');
    expect(u, '/#/preview-embed/tpl-store');
    expect(u.contains('token'), isFalse);
    expect(
      EmbedRoute.parse(Uri.parse('https://x.test$u'))!.templateId,
      'store',
    );
  });

  group('messages from the iframe', () {
    const origin = 'https://app.test';
    Object ok(String e) => {'type': 'binaa-preview', 'event': e};

    test('ready and failed from our own origin are accepted', () {
      for (final e in ['ready', 'failed']) {
        expect(
          EmbedMessage.accept(origin: origin, ownOrigin: origin, data: ok(e)),
          e,
        );
      }
    });

    test('another origin is ignored', () {
      expect(
        EmbedMessage.accept(
          origin: 'https://evil.test',
          ownOrigin: origin,
          data: ok('ready'),
        ),
        isNull,
      );
      expect(
        EmbedMessage.accept(
          origin: 'null',
          ownOrigin: origin,
          data: ok('ready'),
        ),
        isNull,
      );
    });

    test('anything outside the allow-list or shape is ignored', () {
      for (final data in <Object?>[
        null,
        'ready',
        {'type': 'other', 'event': 'ready'},
        {'type': 'binaa-preview', 'event': 'token'},
        {'type': 'binaa-preview', 'event': 'navigate'},
        {'type': 'binaa-preview'},
        {'type': 'binaa-preview', 'event': 7},
      ]) {
        expect(
          EmbedMessage.accept(origin: origin, ownOrigin: origin, data: data),
          isNull,
          reason: '$data',
        );
      }
    });
  });
}
