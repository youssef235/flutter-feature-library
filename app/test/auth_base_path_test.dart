import 'package:banna_app/build_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('platform build signs in on /api/v1/auth', () {
    expect(BuildConfig.authBasePath, '/api/v1/auth');
    expect(
      BuildConfig.authBasePathFor(mode: 'platform', appId: 'a1'),
      '/api/v1/auth',
    );
  });

  test('app mode uses the app-auth pool with the app id encoded', () {
    expect(
      BuildConfig.authBasePathFor(mode: 'app', appId: 'a1'),
      '/api/v1/app-auth/a1',
    );
    expect(
      BuildConfig.authBasePathFor(mode: 'app', appId: 'a/b'),
      '/api/v1/app-auth/a%2Fb',
    );
  });

  test('app mode without an app id falls back to platform', () {
    expect(BuildConfig.authBasePathFor(mode: 'app', appId: ''), '/api/v1/auth');
  });
}
