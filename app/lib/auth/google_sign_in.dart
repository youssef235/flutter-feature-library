import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// The Firebase web config the platform page signs in with.
///
/// Nothing is committed: the values come from the build command, exactly like
/// the push config, so one source tree serves every environment. A build that
/// carries none of them still compiles and still runs; the Google button then
/// keeps saying it is not available yet instead of failing in the user's face.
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

/// Gets a Google ID token for the platform's own sign-in page.
///
/// The token is not trusted here: it goes to the backend, which verifies the
/// signature, the issuer and the audience before it becomes a session.
final class GoogleSignIn {
  GoogleSignIn({GoogleSignInConfig? config})
    : config = config ?? GoogleSignInConfig.fromEnvironment();

  final GoogleSignInConfig config;

  /// The Firebase ID token, or null when this build has no config values or
  /// when the person closed the popup without choosing an account.
  Future<String?> idToken() async {
    if (!config.isConfigured || !kIsWeb) return null;
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(options: config.options);
    }
    final credential = await FirebaseAuth.instance.signInWithPopup(
      GoogleAuthProvider(),
    );
    final user = credential.user;
    if (user == null) return null;
    return user.getIdToken();
  }
}
