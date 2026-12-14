import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_web/web_only.dart' as gsi_web;

import 'google_sign_in.dart';

/// Google Identity Services, in the page.
///
/// On the web Google only signs in through its own rendered button, so this
/// hands the page that button and reports the ID tokens it produces. On a
/// platform that allows a call to start sign-in, [signInHere] does that.
final class GoogleIdentitySignIn implements GoogleSignInPort {
  GoogleIdentitySignIn({this.clientId = googleWebClientId});

  final String clientId;

  GoogleSignIn? _sdk;
  Future<void>? _ready;

  bool get _configured => clientId.trim().isNotEmpty;

  @override
  bool get usesSdkButton => kIsWeb;

  @override
  Future<void> initialize() {
    if (!_configured) {
      throw const GoogleSignInFailure(GoogleSignInProblem.notConfigured);
    }
    return _ready ??= _start();
  }

  Future<void> _start() async {
    try {
      _sdk = GoogleSignIn.instance;
      await _sdk!.initialize(clientId: clientId);
    } on GoogleSignInException catch (error) {
      throw failureFor(error);
    } catch (error) {
      throw GoogleSignInFailure(
        GoogleSignInProblem.unknown,
        'client/init',
        error.toString(),
      );
    }
  }

  @override
  Widget sdkButton() => gsi_web.renderButton();

  @override
  Stream<String> get idTokens => GoogleSignIn.instance.authenticationEvents
      .map((event) {
        if (event is GoogleSignInAuthenticationEventSignIn) {
          return event.user.authentication.idToken;
        }
        return null;
      })
      .where((token) => token != null && token.isNotEmpty)
      .cast<String>()
      .handleError((Object error) => throw failureFor(error));

  @override
  Future<String?> signInHere() async {
    await initialize();
    final sdk = _sdk!;
    if (!sdk.supportsAuthenticate()) {
      // Web: the rendered button is the only route, and the page uses it.
      return null;
    }
    try {
      final account = await sdk.authenticate();
      return account.authentication.idToken;
    } on GoogleSignInException catch (error) {
      throw failureFor(error);
    }
  }

  /// Google's own code, translated into something a person can act on.
  static GoogleSignInFailure failureFor(Object error) {
    if (error is GoogleSignInException) {
      final code = error.code.name;
      final problem = switch (code) {
        'canceled' => GoogleSignInProblem.dismissed,
        'networkError' => GoogleSignInProblem.network,
        _ => GoogleSignInProblem.unknown,
      };
      return GoogleSignInFailure(problem, code, error.description ?? '');
    }
    return GoogleSignInFailure(
      GoogleSignInProblem.unknown,
      'client/unknown',
      error.toString(),
    );
  }
}
