import 'package:banna_app/feature_settings_catalog.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:banna_app/feature_settings_values.dart';
import 'package:banna_app/shell/embed_route.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FeatureValues', () {
    test('reads the build define and keeps only what it can trust', () {
      final v = FeatureValues.fromJson(
        '{"catalog":{"calories":"hidden","ratings":"visible"},'
        '"banners":{"max_banners":"10"},'
        '"BAD":{"x":"y"},"auth":{"identifier_mode":3}}',
      );
      expect(v.value('catalog', 'calories'), 'hidden');
      expect(v.value('banners', 'max_banners'), '10');
      expect(v.of('BAD'), isEmpty);
      expect(v.value('auth', 'identifier_mode'), isNull);
    });

    test('a broken or empty define is no choices at all', () {
      expect(FeatureValues.fromJson('').isEmpty, isTrue);
      expect(FeatureValues.fromJson('{not json').isEmpty, isTrue);
      expect(FeatureValues.fromJson('[]').isEmpty, isTrue);
    });

    test('the query form round-trips, sorted, and drops a crafted key', () {
      final v = FeatureValues.fromQuery(
        'store_cart.free_shipping_threshold:3000,catalog.calories:hidden,'
        'catalog.not_a_key_../../etc:x,auth.social_login:enabled',
      );
      expect(
        v.toQuery(),
        'auth.social_login:enabled,catalog.calories:hidden,'
        'store_cart.free_shipping_threshold:3000',
      );
      expect(FeatureValues.fromQuery(v.toQuery()).toQuery(), v.toQuery());
    });

    test('the app settings object reads the way the dashboard saves it', () {
      final v = FeatureValues.fromSettings({
        'catalog': {'calories': 'hidden'},
        'store_orders': {'show_canceled_tab': 'no'},
      });
      expect(v.value('catalog', 'calories'), 'hidden');
      expect(v.value('store_orders', 'show_canceled_tab'), 'no');
      expect(FeatureValues.fromSettings(null).isEmpty, isTrue);
    });
  });

  group('preview URL', () {
    test('carries the owner choices and comes back parsed', () {
      final look = EmbedRoute.lookOf({
        'primaryColor': '#2F6BFF',
        'featureSettings': {
          'catalog': {'calories': 'hidden'},
        },
      });
      expect(look['fs'], 'catalog.calories:hidden');
      final url = EmbedRoute.urlForLook(
        'restaurant',
        features: const ['catalog'],
        look: look,
      );
      final parsed = EmbedRoute.parse(Uri.parse('https://x$url'))!;
      expect(parsed.look['fs'], 'catalog.calories:hidden');
    });

    test('an app with no choices carries no fs at all', () {
      expect(EmbedRoute.lookOf({'primaryColor': '#2F6BFF'}).containsKey('fs'),
          isFalse);
    });
  });

  group('FeatureSettingsCatalog', () {
    const raw = '''
    {"features":{"catalog":{"name":{"ar":"قائمة الطعام","en":"Menu"},
      "settings":{"calories":{"label":{"ar":"السعرات","en":"Calories"},
        "default":"visible","customerEditable":true,
        "options":[{"value":"visible","ar":"ظاهرة","en":"Shown"},
                   {"value":"hidden","ar":"مخفية","en":"Hidden"}]},
        "ratings":{"label":{"ar":"التقييمات","en":"Ratings"},
        "default":"visible","customerEditable":false,
        "options":[{"value":"visible","ar":"ظاهرة","en":"Shown"},
                   {"value":"hidden","ar":"مخفية","en":"Hidden"}]}}}}}''';

    test('parses the asset and keeps the manifest order of options', () {
      final c = FeatureSettingsCatalog.parse(raw);
      final g = c.byId('catalog')!;
      expect(g.ar, 'قائمة الطعام');
      expect(g.settings.map((s) => s.key), ['calories', 'ratings']);
      expect(g.setting('calories')!.options.map((o) => o.value),
          ['visible', 'hidden']);
      expect(g.setting('ratings')!.customerEditable, isFalse);
    });

    test('shows only the features the app carries, in its own order', () {
      final c = FeatureSettingsCatalog.parse(raw);
      expect(c.forFeatures(const ['catalog', 'cart']).map((g) => g.id),
          ['catalog']);
      expect(c.forFeatures(const ['cart']), isEmpty);
    });

    test('a stored value the manifest no longer offers opens on the default',
        () {
      final catalog = FeatureSettingsCatalog.parse(raw);
      // What an app saved before `hidden` was renamed, plus one good value.
      final stale = FeatureValues.fromJson(
        '{"catalog":{"calories":"gone","ratings":"hidden"},'
        '"cart":{"coupons":"disabled"}}',
      );
      final safe = catalog.sanitize(stale);
      // The stale value is gone, so the feature reads the manifest default...
      expect(safe.value('catalog', 'calories'), isNull);
      // ...and the values around it survive, including the other feature's.
      expect(safe.value('catalog', 'ratings'), 'hidden');
      expect(safe.value('cart', 'coupons'), isNull);
      final config = CatalogConfig.fromMap(safe.of('catalog'));
      expect(config.showCalories, isTrue);
      expect(config.showRatings, isFalse);
      // The typed parser is still strict: composition keeps failing loudly.
      expect(
        () => CatalogConfig.fromMap(const {'calories': 'gone'}),
        throwsArgumentError,
      );
    });

    test('a malformed document is an empty catalog, not a crash', () {
      expect(FeatureSettingsCatalog.parse('nope').groups, isEmpty);
    });
  });
}
