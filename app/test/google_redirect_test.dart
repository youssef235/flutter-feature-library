import 'dart:io';

import 'package:banna_app/auth/google_redirect.dart';
import 'package:flutter_test/flutter_test.dart';

/// The redirect route is off unless a build names where Google comes back to,
/// and the page it comes back to has to hand the token over properly.
void main() {
  test('no redirect URI in the build means Google\'s own button stays', () {
    // This is the state of every build today: the OAuth client lists no
    // redirect URI, so a redirect would end on Google's mismatch page.
    expect(googleRedirectConfigured, isFalse);
  });

  test('the callback page stores the token and lands on the apps page', () {
    final page = File('web/auth-callback.html');
    expect(page.existsSync(), isTrue);
    final html = page.readAsStringSync();
    expect(html, contains('banna.google.id_token'));
    expect(html, contains('params.id_token'));
    expect(html, contains("done('/#/apps')"));
    // A state that does not match what the page sent is not accepted.
    expect(html, contains('state_mismatch'));
  });
}
