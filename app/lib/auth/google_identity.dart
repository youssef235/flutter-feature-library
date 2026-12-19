import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'gsi_render.dart';
import 'google_sign_in.dart';

/// Google Identity Services, in the page.
///
/// On the web Google only signs in through its own rendered button, so this
/// hands the page that button and reports the ID tokens it produces. On a
/// platform that allows a call to start sign-in, [signInHere] does that.
final class GoogleIdentitySignIn implements GoogleSignInPort {
  GoogleIdentitySignIn({this.clientId = googleWebClientId});

  final String clientId;

  /// One initialization for the whole page load, shared by every instance.
  ///
  /// Google's web SDK refuses a second `init()` on the same page: it throws
  /// `Bad state: init() has already been called`. The sign-in page is built
  /// again after every sign-out, so an initialization kept on the object
  /// would be a second one on the same page. Keeping the future here means
  /// the page after a sign-out reuses the first one's result.
  static Future<void>? _readyOnce;
  static GoogleSignIn? _sdkOnce;

  bool get _configured => clientId.trim().isNotEmpty;

  GoogleSignIn get _sdk => _sdkOnce ??= GoogleSignIn.instance;

  @override
  bool get usesSdkButton => kIsWeb;

  @override
  Future<void> initialize() {
    if (!_configured) {
      throw const GoogleSignInFailure(GoogleSignInProblem.notConfigured);
    }
    final ready = _readyOnce;
    if (ready != null) return ready;
    final started = _start(clientId);
    _readyOnce = started;
    // A start that failed may be tried again. Only a failure clears the slot:
    // a second init() on the same page is the one thing Google refuses.
    started.catchError((Object _) {
      if (identical(_readyOnce, started)) _readyOnce = null;
    });
    return started;
  }

  static Future<void> _start(String clientId) async {
    try {
      _sdkOnce = GoogleSignIn.instance;
      await _sdkOnce!.initialize(clientId: clientId);
    } on GoogleSignInException catch (error) {
      throw failureFor(error);
    } on StateError catch (error) {
      // An earlier page instance already initialized it, so the SDK is ready.
      // That is not a failure, and it is never something a person should see.
      if (error.message.contains('already been called')) return;
      throw GoogleSignInFailure(
        GoogleSignInProblem.unknown,
        'client/init',
        error.toString(),
      );
    } catch (error) {
      throw GoogleSignInFailure(
        GoogleSignInProblem.unknown,
        'client/init',
        error.toString(),
      );
    }
  }

  /// Google's own button, drawn the way the page wants it: outlined, the logo
  /// on the left, the text centred, and as wide as the sign-in button. Google
  /// caps the width at 400px. Off the browser there is no such button.
  @override
  Widget sdkButton({double? width, String? locale}) =>
      googleRenderedButton(width: width, locale: locale) ??
      const SizedBox.shrink();

  @override
  Stream<String> get idTokens => _sdk.authenticationEvents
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
    final sdk = _sdk;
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
      final description = error.description ?? '';
      final problem = switch (code) {
        'canceled' => GoogleSignInProblem.dismissed,
        'networkError' => GoogleSignInProblem.network,
        // Google refuses the page itself when this origin is not listed for
        // the client: the popup comes back with origin_mismatch, and the SDK
        // reports a client configuration error. It is the one failure an
        // operator can fix, so it is named instead of folded into unknown.
        'clientConfigurationError' => GoogleSignInProblem.unauthorizedOrigin,
        _ when refusedOrigin(description) => GoogleSignInProblem.unauthorizedOrigin,
        _ => GoogleSignInProblem.unknown,
      };
      return GoogleSignInFailure(problem, code, description);
    }
    if (refusedOrigin(error.toString())) {
      return GoogleSignInFailure(
        GoogleSignInProblem.unauthorizedOrigin,
        'client/origin',
        error.toString(),
      );
    }
    return GoogleSignInFailure(
      GoogleSignInProblem.unknown,
      'client/unknown',
      error.toString(),
    );
  }

  /// The words Google uses when it will not let this page use the client:
  /// `origin_mismatch` in the popup, `invalid_client` when the client itself
  /// is refused. Either way the page origin is what has to be registered.
  static bool refusedOrigin(String text) {
    final lower = text.toLowerCase();
    return lower.contains('origin_mismatch') || lower.contains('invalid_client');
  }
}
