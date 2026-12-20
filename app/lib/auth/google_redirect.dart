import 'google_redirect_stub.dart'
    if (dart.library.js_interop) 'google_redirect_web.dart' as impl;

/// Google sign-in by a whole-page redirect, for the browsers where Google's
/// popup never comes back.
///
/// iOS Safari (and every browser on iOS, which is WebKit under the hood) parks
/// the Google Identity Services popup on accounts.google.com/gsi/transform and
/// the page never returns: the person sees an empty white page and no sign-in.
/// A top-level navigation is what those browsers complete.
///
/// The route needs one thing outside this code: the redirect URI below must be
/// listed under the OAuth client's Authorized redirect URIs. Until it is,
/// [googleRedirectReady] is false (the build names no URI) and the page keeps
/// Google's own button.
const String googleRedirectUri = String.fromEnvironment(
  'GOOGLE_REDIRECT_URI',
  // Registered in the OAuth client on 20 Dec 2026 under Authorized redirect
  // URIs. A build can still point it elsewhere with --dart-define.
  defaultValue: 'https://www.benaa.site/auth-callback.html',
);

/// True when this build carries a redirect URI to come back to.
bool get googleRedirectConfigured => googleRedirectUri.trim().isNotEmpty;

/// True when this browser should use the redirect route rather than the popup.
bool get googleRedirectPreferred => impl.googleRedirectPreferred();

/// Leaves the page for Google's own consent screen.
void startGoogleRedirect(String clientId) =>
    impl.startGoogleRedirect(clientId, googleRedirectUri);

/// The ID token the callback page stored, taken once.
String? takeGoogleRedirectToken() => impl.takeGoogleRedirectToken();

/// Why a redirect came back without a token, taken once.
String? takeGoogleRedirectError() => impl.takeGoogleRedirectError();
