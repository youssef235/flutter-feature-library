import 'package:banna_app/shell/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('shownFeatures', () {
    const build = {'auth', 'store_catalog', 'store_orders', 'profile'};

    test('the server closes a feature the build has', () {
      expect(
        shownFeatures(build, ['auth', 'store_catalog', 'profile']),
        {'auth', 'store_catalog', 'profile'},
      );
    });

    test('the server never opens a feature the build does not have', () {
      expect(
        shownFeatures(build, ['auth', 'crm', 'erp']),
        {'auth'},
      );
    });

    test('an empty list closes everything', () {
      expect(shownFeatures(build, const []), isEmpty);
    });

    test('a missing list closes nothing', () {
      expect(shownFeatures(build, null), build);
    });

    test('the build list is never mutated', () {
      final mine = {'auth', 'store_orders'};
      shownFeatures(mine, const ['auth']);
      expect(mine, {'auth', 'store_orders'});
    });
  });

  group('ServerAppConfig.fromJson', () {
    test('reads the app, template, features and theme', () {
      final config = ServerAppConfig.fromJson({
        'appId': 'c38bf7a3-0e91-48d0-ab81-65fde841283c',
        'name': 'متجر الندى',
        'template': 'store',
        'features': ['auth', 'store_catalog'],
        'theme': {'primaryColor': '#7C3AED'},
      });
      expect(config.appId, 'c38bf7a3-0e91-48d0-ab81-65fde841283c');
      expect(config.name, 'متجر الندى');
      expect(config.template, 'store');
      expect(config.features, ['auth', 'store_catalog']);
      expect(config.theme?['primaryColor'], '#7C3AED');
    });

    test('a missing features key is not an empty list', () {
      final config = ServerAppConfig.fromJson({'appId': 'x'});
      expect(config.features, isNull);
      expect(shownFeatures({'auth'}, config.features), {'auth'});
    });

    test('blank and non-string ids are dropped', () {
      final config = ServerAppConfig.fromJson({
        'features': ['auth', '', '  ', 3, null, 'profile'],
      });
      expect(config.features, ['auth', 'profile']);
    });

    test('tolerates a malformed payload', () {
      final config = ServerAppConfig.fromJson({'features': 'auth', 'theme': 5});
      expect(config.features, isNull);
      expect(config.theme, isNull);
      expect(config.appId, isNull);
    });
  });
}
