import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthConfig', () {
    test('defaults match the module.yaml configuration defaults', () {
      const config = AuthConfig();
      expect(config.identifierMode, IdentifierMode.email);
      expect(config.socialLogin, isFalse);
    });

    test('fromMap parses every declared module.yaml value', () {
      expect(
        AuthConfig.fromMap(const {
          'identifier_mode': 'phone',
          'social_login': 'enabled',
        }),
        const AuthConfig(
          identifierMode: IdentifierMode.phone,
          socialLogin: true,
        ),
      );
      expect(
        AuthConfig.fromMap(const {
          'identifier_mode': 'name_password',
        }).identifierMode,
        IdentifierMode.namePassword,
      );
      expect(
        AuthConfig.fromMap(const {'identifier_mode': 'social'}).identifierMode,
        IdentifierMode.social,
      );
      expect(
        AuthConfig.fromMap(const {'social_login': 'disabled'}).socialLogin,
        isFalse,
      );
    });

    test('fromMap falls back to defaults for absent keys', () {
      expect(AuthConfig.fromMap(const {}), const AuthConfig());
    });

    test('fromMap rejects values outside the declared options', () {
      expect(
        () => AuthConfig.fromMap(const {'identifier_mode': 'iris'}),
        throwsArgumentError,
      );
      expect(
        () => AuthConfig.fromMap(const {'social_login': 'maybe'}),
        throwsArgumentError,
      );
    });

    test('yamlValue round-trips through parse', () {
      for (final mode in IdentifierMode.values) {
        expect(IdentifierMode.parse(mode.yamlValue), mode);
      }
    });
  });
}
