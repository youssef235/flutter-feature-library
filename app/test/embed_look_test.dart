import 'package:app_core/app_core.dart';
import 'package:banna_app/build_config.dart';
import 'package:banna_app/shell/embed_route.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The preview must look like the app the owner built: the app's own mode and
/// colors travel in the embed URL and are applied before anything builds.
void main() {
  EmbedRoute? parse(String fragment) =>
      EmbedRoute.parse(Uri.parse('https://x.test/#$fragment'));

  group('the owner app in the URL', () {
    const id = 'c38bf7a3-0e91-48d0-ab81-65fde841283c';

    test('the app id travels with the template, the features and the look', () {
      final u = EmbedRoute.urlForLook(
        'store',
        features: const ['store_catalog'],
        look: const {'n': 'sacdcas'},
        appId: id,
      );
      final r = EmbedRoute.parse(Uri.parse('https://x.test$u'))!;
      expect(r.templateId, 'store');
      expect(r.ownerAppId, id);
      expect(r.features, contains('store_catalog'));
      expect(r.look['n'], 'sacdcas');
    });

    test('a bare template URL names no owner app', () {
      final r = EmbedRoute.parse(
        Uri.parse('https://x.test/#/preview-embed/tpl-store'),
      )!;
      expect(r.ownerAppId, isNull);
    });

    test('an app id that is not one is dropped', () {
      for (final bad in ['../etc', 'a', '', 'x/../y', 'app id']) {
        final r = EmbedRoute.parse(
          Uri.parse(
            'https://x.test/#/preview-embed/tpl-store?a=${Uri.encodeComponent(bad)}',
          ),
        )!;
        expect(r.ownerAppId, isNull, reason: bad);
      }
    });

    test('the login screens travel as screen=login, and parse back', () {
      final u = EmbedRoute.urlForLook('store', appId: id, authPreview: true);
      expect(u, contains('screen=login'));
      final r = EmbedRoute.parse(Uri.parse('https://x.test$u'))!;
      expect(r.authPreview, isTrue);
      expect(r.ownerAppId, id);
    });

    test('an ordinary preview never asks for the login screens', () {
      final u = EmbedRoute.urlForLook('store', appId: id);
      expect(u, isNot(contains('screen=login')));
      expect(
        EmbedRoute.parse(Uri.parse('https://x.test$u'))!.authPreview,
        isFalse,
      );
    });

    test('urlForLook drops an id that is not one', () {
      expect(
        EmbedRoute.urlForLook('store', appId: 'no spaces allowed here'),
        '/#/preview-embed/tpl-store',
      );
    });
  });

  group('the look in the URL', () {
    test('a URL with the app colors parses back to the same look', () {
      const look = {
        'm': 'dark',
        'p': '112233',
        's': '445566',
        'c': 'AABBCC',
        'b': 'FFFFFF',
      };
      final u = EmbedRoute.urlForLook('store', look: look);
      final r = EmbedRoute.parse(Uri.parse('https://x.test$u'))!;
      expect(r.templateId, 'store');
      expect(r.look, look);
    });

    test('features and look travel together', () {
      final valid = EmbedRoute.validFeatures('store', const ['auth'])!;
      final u = EmbedRoute.urlForLook(
        'store',
        features: valid,
        look: const {'p': '123456'},
      );
      final r = EmbedRoute.parse(Uri.parse('https://x.test$u'))!;
      expect(r.features, valid);
      expect(r.look, {'p': '123456'});
    });

    test('the app name travels in the URL, encoded, and parses back', () {
      final look = EmbedRoute.lookOf(const {}, name: '  متجر نادر & ولاده  ');
      expect(look['n'], 'متجر نادر & ولاده');
      final u = EmbedRoute.urlForLook('store', look: look);
      expect(u.contains('&ولاده'), isFalse);
      final r = EmbedRoute.parse(Uri.parse('https://x.test$u'))!;
      expect(r.look['n'], 'متجر نادر & ولاده');
    });

    test('a blank or very long name is cleaned or dropped', () {
      expect(EmbedRoute.lookOf(const {}, name: '   '), isEmpty);
      expect(EmbedRoute.cleanName('a' * 90)!.length, 40);
      expect(parse('/preview-embed/tpl-store?n=%20')!.look, isEmpty);
    });

    test('no look means the template look', () {
      expect(EmbedRoute.urlForLook('store'), '/#/preview-embed/tpl-store');
      expect(parse('/preview-embed/tpl-store')!.look, isEmpty);
    });

    test('a leading # is accepted and dropped', () {
      expect(parse('/preview-embed/tpl-store?p=%23112233')!.look, {
        'p': '112233',
      });
    });

    test('junk values are dropped, the good ones stay', () {
      final r = parse(
        '/preview-embed/tpl-store?m=blue&p=zzzzzz&s=12345&c=11223&b=445566',
      )!;
      expect(r.look, {'b': '445566'}, reason: 'only a real RRGGBB survives');
    });

    test('an app id in the path is still rejected, look or not', () {
      final r = parse('/preview-embed/app_123?p=112233')!;
      expect(r.isValid, isFalse);
      expect(r.templateId, isNull);
    });
  });

  group('the look of a saved app', () {
    test('settings map to the five keys, junk is dropped', () {
      final look = EmbedRoute.lookOf({
        'themeMode': 'dark',
        'primaryColor': '#112233',
        'secondaryColor': '445566',
        'cardColor': '',
        'backgroundColor': 'not-a-color',
        'unrelated': 'x',
      });
      expect(look, {'m': 'dark', 'p': '112233', 's': '445566'});
    });

    test('an app with no theme settings has an empty look', () {
      expect(EmbedRoute.lookOf(const {}), isEmpty);
      expect(EmbedRoute.lookOf(const {'themeMode': 'purple'}), isEmpty);
    });

    test('a non-string value is ignored', () {
      expect(EmbedRoute.lookOf(const {'primaryColor': 0xFF112233}), isEmpty);
    });
  });


  group('a served preview address carries the look', () {
    const served = 'https://www.benaa.site/#/preview-embed/tpl-store'
        '?a=c38bf7a3-0e91-48d0-ab81-65fde841283c&f=store_catalog';

    test('the keys it is missing are added, the ones it has are kept', () {
      final out = EmbedRoute.withLook(served, const {
        'm': 'light',
        'p': '8C3B23',
        'n': 'متجري',
      });
      // What the server chose stays exactly as it wrote it.
      expect(out, contains('a=c38bf7a3-0e91-48d0-ab81-65fde841283c'));
      expect(out, contains('f=store_catalog'));
      // What it was missing arrives, and the name is encoded.
      expect(out, contains('m=light'));
      expect(out, contains('p=8C3B23'));
      expect(out, contains('n=${Uri.encodeQueryComponent('متجري')}'));
      // The address still parses back to the same app and the same look.
      final r = EmbedRoute.parse(Uri.parse(out))!;
      expect(r.ownerAppId, 'c38bf7a3-0e91-48d0-ab81-65fde841283c');
      expect(r.look['p'], '8C3B23');
      expect(r.look['n'], 'متجري');
    });

    test('a key the address already carries is not overwritten', () {
      final out = EmbedRoute.withLook(
        'https://www.benaa.site/#/preview-embed/tpl-store?p=222222',
        const {'p': '111111', 'm': 'dark'},
      );
      expect(out, contains('p=222222'));
      expect(out.contains('p=111111'), isFalse);
      expect(out, contains('m=dark'));
    });

    test('an address that is not a preview route is left exactly alone', () {
      for (final other in const [
        'https://www.benaa.site/#/apps/c38bf7a3-0e91-48d0-ab81-65fde841283c/overview',
        'https://www.benaa.site/#/apps',
        'https://www.benaa.site/apps',
      ]) {
        expect(EmbedRoute.withLook(other, const {'p': '111111'}), other,
            reason: other);
      }
      // Nothing to add, nothing to change.
      expect(EmbedRoute.withLook(served, const {}), served);
    });
  });

  group('applying the look before the app builds', () {
    tearDown(MidnightThemeConfig.reset);

    test('mode and colors land on the theme', () {
      MidnightThemeConfig.reset();
      BuildConfig.applyEmbedLook(const {
        'm': 'dark',
        'p': '112233',
        'c': 'AABBCC',
        'b': 'FFFFFF',
      });
      // The owner hid dark mode on purpose ("إخفاء مش حذف", Dec 7 2026), so
      // a preview always lands on the light look whatever an older app's
      // saved theme says. This expectation used to read isFalse.
      expect(MidnightThemeConfig.light, isTrue);
      expect(MidnightThemeConfig.primary, const Color(0xFF112233));
      expect(MidnightThemeConfig.card, const Color(0xFFAABBCC));
      expect(Midnight.bg, const Color(0xFFFFFFFF));
    });

    test('an empty look changes nothing', () {
      MidnightThemeConfig.reset();
      MidnightThemeConfig.light = true;
      MidnightThemeConfig.primary = const Color(0xFF000001);
      BuildConfig.applyEmbedLook(const {});
      expect(MidnightThemeConfig.light, isTrue);
      expect(MidnightThemeConfig.primary, const Color(0xFF000001));
    });
  });
}
