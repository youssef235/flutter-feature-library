import 'dart:async';
import 'dart:math' as math;

import 'package:feature_auth/feature_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/chooser_watch.dart';
import '../auth/google_identity.dart';
import '../auth/google_redirect.dart';
import '../auth/google_sign_in.dart';
import 'platform_auth_shell.dart';

/// Palette and sky of the landing and not-found pages (Aeline direction).
/// The auth pages themselves follow the approved mockup; see
/// [PlatformAuthShell]. These stay here because the not-found page imports
/// them from this file.
abstract final class PlatformPalette {
  static const Color sky = Color(0xFF1E88E5);
  static const Color skyDeep = Color(0xFF0B5FD0);
  static const Color navy = Color(0xFF0B2A5B);
  static const Color lime = Color(0xFFD7F75B);
  static const Color ink = Color(0xFF111418);
  static const Color body = Color(0xFF5B6270);
  static const String font = 'Cairo';
}

class PlatformSky extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    c.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            PlatformPalette.skyDeep,
            PlatformPalette.sky,
            Color(0xFF5BB4F5),
          ],
        ).createShader(Offset.zero & s),
    );
    final cloud = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22);
    final r = math.Random(7);
    for (var i = 0; i < 14; i++) {
      c.drawOval(
        Rect.fromCenter(
          center: Offset(
            r.nextDouble() * s.width,
            s.height * (0.55 + r.nextDouble() * 0.45),
          ),
          width: 120 + r.nextDouble() * 220,
          height: 40 + r.nextDouble() * 60,
        ),
        cloud,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Sign-in page of the builder platform (route `/auth/login`, builder only),
/// laid out per the owner's approved mockup through [PlatformAuthShell]: a
/// light split screen with a real live restaurant preview on one side and the
/// form on the other, Arabic-first with an English toggle for this page's
/// copy. It is a platform page: generated apps never import it and keep the
/// login screen of the auth feature. It talks to the feature's cubit like
/// that screen does and keeps its keys.
/// Why a visitor is looking at the sign-in page.
enum PlatformLoginNotice {
  /// Nothing to explain: he came here himself.
  none,

  /// He opened an address that needs a session. Before 23 Dec 2026 that drew
  /// the page anyway, empty, with the address unchanged and no message.
  signInToOpen,

  /// He had a session and it ended while he was using the platform.
  sessionExpired,
}

class PlatformLoginPage extends StatefulWidget {
  const PlatformLoginPage({
    super.key,
    required this.auth,
    this.google,
    this.chooserFocus,
    this.notice = PlatformLoginNotice.none,
  });

  final AuthFeature auth;

  /// Why the app put this page on screen, when it did.
  final PlatformLoginNotice notice;

  /// Google sign-in; a test passes a fake, production leaves it null.
  final GoogleSignInPort? google;

  /// How the page learns that the window's focus moved. Production watches the
  /// browser window; a test hands it a stream it can steer, so the busy cover
  /// can be tested without a browser.
  final Stream<bool> Function()? chooserFocus;

  @override
  State<PlatformLoginPage> createState() => _PlatformLoginPageState();
}

class _PlatformLoginPageState extends State<PlatformLoginPage> {
  /// How long one Google step may take before the page says so and offers a
  /// retry: Google's script loading, the chooser's token, the session itself.
  static const Duration _stepTimeout = Duration(seconds: 20);

  /// How long the page waits after the chooser closes for a token to land,
  /// before it takes the busy cover off a press that went nowhere.
  static const Duration _chooserGrace = Duration(milliseconds: 1500);

  final _form = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _pw = TextEditingController();
  bool _hide = true;

  late final GoogleSignInPort _googleAuth =
      widget.google ?? GoogleIdentitySignIn();
  StreamSubscription<String>? _googleTokens;
  StreamSubscription<bool>? _chooserWatch;
  Timer? _graceTimer;

  /// A ceiling on the busy cover: a blur that no token ever lifts must not
  /// leave «بندخل…» on the button forever.
  Timer? _chooserCeiling;

  /// Google's SDK is ready on this page, so its button can be drawn at all.
  bool _googleReady = false;

  /// The account chooser is open over the page.
  bool _chooserOpen = false;

  /// The ID token is in and the backend is creating the session.
  bool _exchanging = false;

  /// What went wrong with Google, in words a person can act on.
  String? _googleError;

  /// Bumped on a retry, so Google draws a fresh button.
  int _googleRender = 0;

  /// Google's button is drawn once, in the language it was given: its own
  /// widget keeps the drawing it made and ignores a new locale. The key
  /// carries the language, so switching the page to English draws the button
  /// again in English instead of leaving Google's Arabic words in it.
  String get _googleButtonKey =>
      'google-$_googleRender-${platformAuthEnglish.value ? 'en' : 'ar'}';

  bool get _googleBusy => _chooserOpen || _exchanging;

  @override
  void initState() {
    super.initState();
    // A redirect that just came back: the callback page stored the token (or
    // the reason it failed) before sending the browser here.
    final pendingToken = takeGoogleRedirectToken();
    final pendingError = takeGoogleRedirectError();
    if (pendingError != null) {
      _googleReady = true;
      _googleError = AuthCopy(!platformAuthEnglish.value).googleFailureDetail(
        GoogleSignInFailure(
          GoogleSignInProblem.dismissed,
          'redirect/$pendingError',
        ),
      );
    }
    if (_redirectGoogle) {
      // Google's popup does not come back on this browser (iOS Safari parks on
      // accounts.google.com/gsi/transform), so the SDK is not started at all:
      // the button below navigates the whole page instead.
      _googleReady = true;
    } else {
      _startGoogle();
    }
    if (pendingToken != null) _completeGoogle(pendingToken);
    _chooserWatch = (widget.chooserFocus ?? chooserFocus)().listen(_onChooser);
  }

  /// True when this page's Google button is a plain navigation to Google's
  /// consent screen rather than Google's own rendered button.
  bool get _redirectGoogle =>
      googleRedirectConfigured && googleRedirectPreferred;

  /// Leaves the page for Google. The browser comes back to /auth-callback.html,
  /// which hands the token over and returns to the app.
  void _googleRedirect() {
    setState(() {
      _exchanging = true;
      _googleError = null;
    });
    startGoogleRedirect(googleWebClientId);
  }

  @override
  void dispose() {
    _googleTokens?.cancel();
    _chooserWatch?.cancel();
    _graceTimer?.cancel();
    _chooserCeiling?.cancel();
    _id.dispose();
    _pw.dispose();
    super.dispose();
  }

  /// Google Identity Services first: the rendered button reports its ID
  /// tokens through a stream, and each one becomes a session.
  ///
  /// Google refuses a second `init()` on the same page, and this page is built
  /// again after every sign-out, so the initialization lives on
  /// [GoogleIdentitySignIn] and is shared. When it cannot start, the page says
  /// nothing: the email form still works, and the reason goes to the console.
  Future<void> _startGoogle() async {
    try {
      await _googleAuth.initialize().timeout(_stepTimeout);
    } catch (error) {
      debugPrint('Google sign-in is not available on this page: $error');
      if (mounted) setState(() => _googleReady = false);
      return;
    }
    if (!mounted) return;
    setState(() => _googleReady = true);
    _googleTokens ??= _googleAuth.idTokens.listen(
      _completeGoogle,
      onError: (Object error) =>
          _googleFailed(GoogleIdentitySignIn.failureFor(error)),
    );
  }

  /// One token, one session: the exchange runs once, and a slow one ends in
  /// words and a retry instead of a page that waits forever.
  Future<void> _completeGoogle(String token) async {
    if (!mounted || _exchanging) return;
    _graceTimer?.cancel();
    _chooserCeiling?.cancel();
    setState(() {
      _exchanging = true;
      _chooserOpen = false;
      _googleError = null;
    });
    try {
      await widget.auth.cubit
          .signInWithGoogleIdToken(token)
          .timeout(_stepTimeout);
    } on TimeoutException {
      _googleFailed(
        const GoogleSignInFailure(
          GoogleSignInProblem.timeout,
          'client/session',
        ),
      );
    } catch (error) {
      _googleFailed(
        GoogleSignInFailure(
          GoogleSignInProblem.unknown,
          'client/session',
          error.toString(),
        ),
      );
    } finally {
      if (mounted) setState(() => _exchanging = false);
    }
  }

  /// A failure a person can act on: the reason on the page, and a retry.
  void _googleFailed(GoogleSignInFailure failure) {
    debugPrint('Google sign-in failed: $failure');
    if (!mounted) return;
    _chooserCeiling?.cancel();
    setState(() {
      _exchanging = false;
      _chooserOpen = false;
      _googleError = AuthCopy(!platformAuthEnglish.value)
          .googleFailureDetail(failure);
    });
  }

  /// Clears the failure and puts a fresh button back.
  void _retryGoogle() {
    setState(() {
      _googleError = null;
      _googleRender++;
    });
    if (_googleTokens == null) _startGoogle();
  }

  /// Google's own button reports nothing until it has a token, so a press
  /// shows up as the account chooser taking the window's focus. That is what
  /// lets the page say «بندخل…» from the press itself.
  void _onChooser(bool open) {
    if (!mounted || !_googleReady) return;
    if (open) {
      _graceTimer?.cancel();
      if (!_chooserOpen) setState(() => _chooserOpen = true);
      // Google's button reports nothing until it has a token, so a press looks
      // like a focus change. If no token follows, the cover comes off and the
      // page says so instead of spinning for ever.
      _chooserCeiling?.cancel();
      _chooserCeiling = Timer(_stepTimeout, () {
        if (mounted && _chooserOpen && !_exchanging) {
          _googleFailed(
            const GoogleSignInFailure(
              GoogleSignInProblem.timeout,
              'client/chooser',
            ),
          );
        }
      });
      return;
    }
    if (!_chooserOpen) return;
    _graceTimer?.cancel();
    _chooserCeiling?.cancel();
    _graceTimer = Timer(_chooserGrace, () {
      if (mounted && _chooserOpen && !_exchanging) {
        setState(() => _chooserOpen = false);
      }
    });
  }

  /// Our own button, on platforms where Google allows a call to start
  /// sign-in. The web never reaches this: it draws Google's own button.
  Future<void> _google(AuthCopy copy) async {
    if (_googleBusy) return;
    setState(() {
      _exchanging = true;
      _googleError = null;
    });
    try {
      final token = await _googleAuth.signInHere().timeout(_stepTimeout);
      if (token == null) return;
      await widget.auth.cubit
          .signInWithGoogleIdToken(token)
          .timeout(_stepTimeout);
    } on GoogleSignInFailure catch (failure) {
      _googleFailed(failure);
    } on TimeoutException {
      _googleFailed(
        const GoogleSignInFailure(GoogleSignInProblem.timeout, 'client/signin'),
      );
    } catch (error) {
      _googleFailed(
        GoogleSignInFailure(
          GoogleSignInProblem.unknown,
          'client/exception',
          error.toString(),
        ),
      );
    } finally {
      if (mounted) setState(() => _exchanging = false);
    }
  }

  void _submit() {
    if (!(_form.currentState?.validate() ?? false)) return;
    widget.auth.cubit.signIn(_id.text, _pw.text);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = widget.auth.cubit;
    return PlatformAuthShell(
      formBuilder: (context, copy) {
        String? idError(String? v) {
          final t = (v ?? '').trim();
          if (t.isEmpty) return copy.emailRequired;
          if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t)) {
            return copy.emailInvalid;
          }
          return null;
        }

        return StreamBuilder<AuthState>(
          stream: cubit.stream,
          initialData: cubit.state,
          builder: (context, snap) {
            final state = snap.data;
            final submitting = state is AuthSubmitting;
            final error = state is AuthSignedOut ? state.errorMessage : null;
            return Form(
              key: _form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthHeading(
                    greeting: copy.greetingLogin,
                    title: copy.titleLogin,
                    subtitle: switch (widget.notice) {
                      PlatformLoginNotice.none => copy.subtitleLogin,
                      PlatformLoginNotice.signInToOpen =>
                        copy.noticeSignInToOpen,
                      PlatformLoginNotice.sessionExpired =>
                        copy.noticeSessionExpired,
                    },
                  ),
                  const SizedBox(height: 22),
                  TextFormField(
                    key: const Key('auth.identifier'),
                    controller: _id,
                    keyboardType: TextInputType.emailAddress,
                    textDirection: TextDirection.ltr,
                    validator: idError,
                    decoration: authFieldDecoration(copy.email),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('auth.password'),
                    controller: _pw,
                    obscureText: _hide,
                    textDirection: TextDirection.ltr,
                    validator: (v) =>
                        (v ?? '').isEmpty ? copy.passwordRequired : null,
                    onFieldSubmitted: (_) => _submit(),
                    decoration: authFieldDecoration(
                      copy.password,
                      suffix: IconButton(
                        icon: Icon(
                          _hide
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () => setState(() => _hide = !_hide),
                      ),
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(content: Text(copy.forgotSoon)),
                          );
                      },
                      child: Text(
                        copy.forgot,
                        style: const TextStyle(
                          color: AuthPalette.blue,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  if (error != null) ...[
                    AuthErrorBox(message: error),
                    const SizedBox(height: 12),
                  ],
                  AuthPrimaryButton(
                    label: copy.submitLogin,
                    submitting: submitting,
                    onPressed: _submit,
                  ),
                  // Google sits under the sign-in button, its own way in.
                  if (_googleReady) ...[
                    const SizedBox(height: 18),
                    AuthOrDivider(label: copy.orSeparator),
                    const SizedBox(height: 14),
                    _googleSlot(copy),
                    if (_googleError != null) ...[
                      const SizedBox(height: 12),
                      AuthErrorBox(message: _googleError!),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton(
                          key: const Key('auth.social.google.retry'),
                          onPressed: _retryGoogle,
                          child: Text(
                            copy.googleRetry,
                            style: const TextStyle(
                              color: AuthPalette.blue,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 14),
                  TextButton(
                    key: const Key('auth.toRegister'),
                    onPressed: () =>
                        Navigator.of(context)
                            .pushNamed(AuthFeature.registerRoute),
                    child: Text(
                      copy.toRegister,
                      style: const TextStyle(
                        color: AuthPalette.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// Google's button, as wide as the sign-in button, with the busy cover over
  /// it from the press until the session exists.
  Widget _googleSlot(AuthCopy copy) {
    if (_redirectGoogle) {
      // Google's own button cannot be told to do a redirect, so on iOS the
      // same button is drawn here and the page navigates instead.
      return LayoutBuilder(
        builder: (context, box) => Align(
          alignment: Alignment.center,
          child: GoogleContinueButton(
            copy: copy,
            busy: _googleBusy,
            width: math.min(box.maxWidth, 400.0),
            onPressed: _googleRedirect,
          ),
        ),
      );
    }
    if (!_googleAuth.usesSdkButton) {
      return GoogleSignInButton(
        copy: copy,
        busy: _googleBusy,
        onPressed: () => _google(copy),
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final width = math.min(box.maxWidth, 400.0);
        return SizedBox(
          height: 40,
          child: Stack(
            alignment: Alignment.center,
            children: [
              KeyedSubtree(
                key: ValueKey(_googleButtonKey),
                child: SizedBox(
                  width: width,
                  height: 40,
                  child: _googleAuth.sdkButton(
                    width: width,
                    locale: platformAuthEnglish.value ? 'en' : 'ar',
                  ),
                ),
              ),
              if (_googleBusy)
                Positioned.fill(child: _GoogleBusyCover(copy: copy)),
            ],
          ),
        );
      },
    );
  }
}

/// Covers Google's button while a press is in flight: the same width and
/// corners, saying «بندخل…» instead of leaving the page looking stuck.
class _GoogleBusyCover extends StatelessWidget {
  const _GoogleBusyCover({required this.copy});

  final AuthCopy copy;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('auth.social.google.busy'),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AuthPalette.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 10),
          Text(
            copy.googleWorking,
            style: const TextStyle(
              color: AuthPalette.ink,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
