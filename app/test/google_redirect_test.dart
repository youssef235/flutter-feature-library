import 'dart:io';

import 'package:banna_app/auth/google_redirect.dart';
import 'package:flutter_test/flutter_test.dart';

/// The redirect route is off unless a build names where Google comes back to,
/// and the page it comes back to has to hand the token over properly.
void main() {
  test('the build names the callback Google comes back to', () {
    // Registered in the OAuth client on 20 Dec 2026. Before that, Google
    // answered this exact request with 400 redirect_uri_mismatch.
    expect(googleRedirectConfigured, isTrue);
    expect(googleRedirectUri, endsWith('/auth-callback.html'));
    expect(googleRedirectUri, startsWith('https://www.benaa.site/'));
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
