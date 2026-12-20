import 'dart:math';

import 'package:web/web.dart' as web;

/// Where the callback page leaves the token it came back with. Namespaced and
/// short-lived: the page removes it as soon as the app takes it.
const String _tokenKey = 'banna.google.id_token';
const String _errorKey = 'banna.google.error';
const String _stateKey = 'banna.google.state';

/// iOS and every WebKit browser: the Google popup does not come back there.
///
/// Chrome on iOS is WebKit too, so the user agent is what decides, not the
/// brand on the icon.
bool googleRedirectPreferred() {
  final ua = web.window.navigator.userAgent;
  final ios = RegExp(r'iPhone|iPad|iPod').hasMatch(ua);
  final android = RegExp(r'Android').hasMatch(ua);
  final webkitOnly = ua.contains('AppleWebKit') &&
      !RegExp(r'Chrome|CriOS|Chromium|Edg|OPR|Firefox|FxiOS').hasMatch(ua);
  // Android's Chrome completes the popup, so it keeps the SDK button.
  return ios || (!android && webkitOnly);
}

String _random(int bytes) {
  final rnd = Random.secure();
  final b = List<int>.generate(bytes, (_) => rnd.nextInt(256));
  return b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
}

void startGoogleRedirect(String clientId, String redirectUri) {
  final state = _random(16);
  try {
    web.window.localStorage.setItem(_stateKey, state);
  } catch (_) {}
  final url = Uri.https('accounts.google.com', '/o/oauth2/v2/auth', {
    'client_id': clientId,
    'redirect_uri': redirectUri,
    'response_type': 'id_token',
    'scope': 'openid email profile',
    'nonce': _random(16),
    'state': state,
    'prompt': 'select_account',
  });
  web.window.location.assign(url.toString());
}

String? _take(String key) {
  try {
    final v = web.window.localStorage.getItem(key);
    if (v == null) return null;
    web.window.localStorage.removeItem(key);
    return v.isEmpty ? null : v;
  } catch (_) {
    return null;
  }
}

String? takeGoogleRedirectToken() => _take(_tokenKey);

String? takeGoogleRedirectError() => _take(_errorKey);
