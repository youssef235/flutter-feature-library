import 'package:flutter/widgets.dart';

/// Google sign-in for the platform page, and the words for when it fails.
///
/// The page no longer uses Firebase Authentication's popup or redirect: on a
/// phone those depend on a popup the browser may block, or on storage that
/// Safari 16.4+ partitions by site, which is how a person could finish at
/// Google and come back to a login form with nothing. Google Identity
/// Services signs in inside the page and hands back an ID token, and the
/// backend verifies that token itself.

/// The OAuth web client the page and the server both name.
///
/// Public by design: it identifies the app, it is not a secret. The same value
/// is the `aud` the backend requires, so a token minted for another client is
/// refused there.
const String googleWebClientId = String.fromEnvironment(
  'GOOGLE_WEB_CLIENT_ID',
  defaultValue:
      '603056281592-pnsddml872d3fcqj6p1igflr3af2m5d9.apps.googleusercontent.com',
);

/// Why Google sign-in did not happen, in the terms a screen can show.
enum GoogleSignInProblem {
  /// This build carries no client id, so nothing can be asked of Google.
  notConfigured,

  /// This origin is not listed under Authorized JavaScript origins.
  unauthorizedOrigin,

  /// Google's own button could not be rendered or its prompt was dismissed.
  dismissed,

  /// The phone or the browser could not reach Google.
  network,

  /// A step took longer than the page is willing to wait for.
  timeout,

  /// Anything else; [GoogleSignInFailure.code] carries Google's own code.
  unknown,
}

/// A sign-in that failed with a reason worth showing.
final class GoogleSignInFailure implements Exception {
  const GoogleSignInFailure(this.problem, [this.code = '', this.detail = '']);

  final GoogleSignInProblem problem;

  /// The code Google or the SDK reported, e.g. `origin_mismatch`.
  final String code;

  /// The provider's own message, shown so a report carries the truth.
  final String detail;

  @override
  String toString() =>
      'GoogleSignInFailure($problem, code: $code, detail: $detail)';
}

/// What an auth page needs from Google sign-in.
abstract interface class GoogleSignInPort {
  /// Prepares the SDK. Safe to call once per page load.
  Future<void> initialize();

  /// True on the web, where Google's own rendered button is the only button
  /// Google Identity Services allows.
  bool get usesSdkButton;

  /// Google's own button, drawn as wide as [width] and in [locale]. Its
  /// presses are reported through [idTokens].
  Widget sdkButton({double? width, String? locale});

  /// ID tokens delivered by the rendered button.
  Stream<String> get idTokens;

  /// Sign-in from our own button, on platforms that allow it. Null when the
  /// platform has no such route.
  Future<String?> signInHere();
}
