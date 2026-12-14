import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// The Firebase web config the platform page signs in with.
///
/// Nothing is committed: the values come from the build command, exactly like
/// the push config, so one source tree serves every environment. A build that
/// carries none of them still compiles and still runs; the Google button then
/// says the provider is not configured instead of failing in the user's face.
final class GoogleSignInConfig {
  const GoogleSignInConfig({
    required this.projectId,
    required this.apiKey,
    required this.authDomain,
    required this.appId,
    required this.messagingSenderId,
  });

  factory GoogleSignInConfig.fromEnvironment() => const GoogleSignInConfig(
    projectId: String.fromEnvironment(
      'FIREBASE_PROJECT_ID',
      defaultValue: 'banna-2-f358a',
    ),
    apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
    authDomain: String.fromEnvironment('FIREBASE_AUTH_DOMAIN'),
    appId: String.fromEnvironment('FIREBASE_APP_ID'),
    messagingSenderId: String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID'),
  );

  final String projectId;
  final String apiKey;
  final String authDomain;
  final String appId;
  final String messagingSenderId;

  /// True only when Firebase can actually start a web app with these values.
  bool get isConfigured =>
      apiKey.isNotEmpty &&
      authDomain.isNotEmpty &&
      appId.isNotEmpty &&
      messagingSenderId.isNotEmpty;

  /// The defines a build is still missing, by their exact names.
  List<String> get missing => [
    if (apiKey.isEmpty) 'FIREBASE_API_KEY',
    if (authDomain.isEmpty) 'FIREBASE_AUTH_DOMAIN',
    if (appId.isEmpty) 'FIREBASE_APP_ID',
    if (messagingSenderId.isEmpty) 'FIREBASE_MESSAGING_SENDER_ID',
  ];

  FirebaseOptions get options => FirebaseOptions(
    apiKey: apiKey,
    authDomain: authDomain,
    projectId: projectId,
    appId: appId,
    messagingSenderId: messagingSenderId,
  );
}

/// Why Google sign-in did not happen, in the terms a screen can show.
enum GoogleSignInProblem {
  /// This build carries no Firebase config values.
  notConfigured,

  /// The browser refused the popup and the redirect fallback did not run.
  popupBlocked,

  /// This origin is not listed under Authentication → Authorized domains.
  unauthorizedDomain,

  /// The Google provider is switched off in the Firebase project.
  providerDisabled,

  /// The phone or the browser could not reach Google.
  network,

  /// The page came back from Google and there was no result waiting.
  redirectReturnedNothing,

  /// Anything else; [GoogleSignInFailure.code] carries Firebase's own code.
  unknown,
}

/// A sign-in that failed with a reason worth showing.
final class GoogleSignInFailure implements Exception {
  const GoogleSignInFailure(this.problem, [this.code = '', this.detail = '']);

  final GoogleSignInProblem problem;

  /// Firebase's error code, e.g. `auth/unauthorized-domain`. Empty when the
  /// failure was ours rather than Firebase's.
  final String code;

  /// Firebase's own message, shown to the person so a report carries the
  /// truth instead of "it did not work".
  final String detail;

  @override
  String toString() =>
      'GoogleSignInFailure($problem, code: $code, detail: $detail)';
}

/// How a sign-in attempt ended before any session exists.
sealed class GoogleSignInOutcome {
  const GoogleSignInOutcome();
}

/// The popup finished: here is the token to send to the backend.
final class GoogleSignInCompleted extends GoogleSignInOutcome {
  const GoogleSignInCompleted(this.idToken);
  final String idToken;
}

/// The browser is on its way to Google. The page is about to unload, and
/// [GoogleSignInPort.completeRedirect] finishes the job when it comes back.
final class GoogleSignInRedirecting extends GoogleSignInOutcome {
  const GoogleSignInRedirecting();
}

/// The person closed the popup. Nothing to report.
final class GoogleSignInDismissed extends GoogleSignInOutcome {
  const GoogleSignInDismissed();
}

/// What a page needs from Google sign-in. An interface so a widget test can
/// answer without Firebase.
abstract interface class GoogleSignInPort {
  /// Starts sign-in. Throws [GoogleSignInFailure] with a reason when it cannot
  /// even begin or when Firebase refused it.
  Future<GoogleSignInOutcome> signIn();

  /// Finishes a sign-in that came back through a redirect.
  ///
  /// Returns null when there was nothing waiting, which is the normal case on
  /// every ordinary page load.
  Future<String?> completeRedirect();
}

/// The real one, on Firebase Authentication.
///
/// Popups are fine on a desktop browser and unreliable on a phone: iOS Safari
/// and Android in-app browsers block the popup or lose its opener, and the
/// promise then never resolves. So the phone takes the redirect route, where
/// Google returns to this page and [completeRedirect] completes the session on
/// the way back. A desktop browser whose popup is blocked falls back to the
/// same route instead of failing.
final class FirebaseGoogleSignIn implements GoogleSignInPort {
  FirebaseGoogleSignIn({GoogleSignInConfig? config})
    : config = config ?? GoogleSignInConfig.fromEnvironment();

  final GoogleSignInConfig config;

  bool get _usable => config.isConfigured && kIsWeb;

  /// Phones get the redirect. `defaultTargetPlatform` is read from the
  /// browser's own user agent on web, so this follows the device the page is
  /// actually running on.
  bool get popupSupported => switch (defaultTargetPlatform) {
    TargetPlatform.iOS || TargetPlatform.android => false,
    _ => true,
  };

  Future<void> _ensureApp() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(options: config.options);
    }
  }

  @override
  Future<GoogleSignInOutcome> signIn() async {
    if (!_usable) {
      throw const GoogleSignInFailure(GoogleSignInProblem.notConfigured);
    }
    await _ensureApp();
    final auth = FirebaseAuth.instance;
    if (popupSupported) {
      try {
        // A popup that never comes back is the failure a real phone showed:
        // Google's window finishes and the promise simply does not settle. Give
        // it a bound, then take the route that does not depend on a popup.
        final credential = await auth
            .signInWithPopup(GoogleAuthProvider())
            .timeout(const Duration(seconds: 30));
        final user = credential.user;
        if (user == null) {
          return const GoogleSignInDismissed(); // closed before choosing
        }
        final token = await user.getIdToken();
        if (token == null || token.isEmpty) {
          throw const GoogleSignInFailure(
            GoogleSignInProblem.unknown,
            'auth/no-id-token',
            'Firebase returned a user but no ID token.',
          );
        }
        return GoogleSignInCompleted(token);
      } on TimeoutException {
        // fall through to the redirect below
      } on FirebaseAuthException catch (error) {
        switch (error.code) {
          case 'auth/popup-closed-by-user':
          case 'auth/cancelled-popup-request':
            return const GoogleSignInDismissed();
          case 'auth/popup-blocked':
          case 'auth/operation-not-supported-in-this-environment':
            // Not a failure: it is the reason the redirect route exists.
            break;
          default:
            throw failureFor(error);
        }
      }
    }
    await auth.signInWithRedirect(GoogleAuthProvider());
    return const GoogleSignInRedirecting(); // this page is on its way to Google
  }

  @override
  Future<String?> completeRedirect() async {
    if (!_usable) return null;
    await _ensureApp();
    try {
      final credential = await FirebaseAuth.instance.getRedirectResult();
      final user = credential.user;
      if (user == null) return null;
      return await user.getIdToken();
    } on FirebaseAuthException catch (error) {
      throw failureFor(error);
    }
  }

  /// Firebase's code, translated into something a person can act on.
  static GoogleSignInFailure failureFor(FirebaseAuthException error) {
    final problem = switch (error.code) {
      'auth/unauthorized-domain' => GoogleSignInProblem.unauthorizedDomain,
      'auth/popup-blocked' => GoogleSignInProblem.popupBlocked,
      'auth/operation-not-allowed' => GoogleSignInProblem.providerDisabled,
      'auth/network-request-failed' => GoogleSignInProblem.network,
      _ => GoogleSignInProblem.unknown,
    };
    return GoogleSignInFailure(problem, error.code, error.message ?? '');
  }
}
