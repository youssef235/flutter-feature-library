import 'dart:async';
import 'dart:math' as math;

import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:material_ui/material_ui.dart';

import '../auth/google_identity.dart';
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
class PlatformLoginPage extends StatefulWidget {
  const PlatformLoginPage({super.key, required this.auth, this.google});

  final AuthFeature auth;

  /// Google sign-in; a test passes a fake, production leaves it null.
  final GoogleSignInPort? google;

  @override
  State<PlatformLoginPage> createState() => _PlatformLoginPageState();
}

class _PlatformLoginPageState extends State<PlatformLoginPage> {
  final _form = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _pw = TextEditingController();
  bool _hide = true;
  bool _googleBusy = false;
  late final GoogleSignInPort _googleAuth =
      widget.google ?? GoogleIdentitySignIn();
  StreamSubscription<String>? _googleTokens;

  @override
  void initState() {
    super.initState();
    _startGoogle();
  }

  /// Google Identity Services first: the rendered button reports its ID
  /// tokens through a stream, and each one becomes a session.
  Future<void> _startGoogle() async {
    try {
      await _googleAuth.initialize();
    } on GoogleSignInFailure catch (failure) {
      _report(failure);
      return;
    } catch (error) {
      _report(
        GoogleSignInFailure(
          GoogleSignInProblem.unknown,
          'client/init',
          error.toString(),
        ),
      );
      return;
    }
    _googleTokens = _googleAuth.idTokens.listen(
      _completeGoogle,
      onError: (Object error) => _report(GoogleIdentitySignIn.failureFor(error)),
    );
  }

  Future<void> _completeGoogle(String token) async {
    if (!mounted) return;
    setState(() => _googleBusy = true);
    try {
      await widget.auth.cubit.signInWithGoogleIdToken(token);
    } catch (error) {
      _report(
        GoogleSignInFailure(
          GoogleSignInProblem.unknown,
          'client/session',
          error.toString(),
        ),
      );
    } finally {
      if (mounted) setState(() => _googleBusy = false);
    }
  }

  /// Never silent: the reason, the provider's code and its message, on the
  /// page and in the browser console.
  void _report(GoogleSignInFailure failure) {
    debugPrint('Google sign-in failed: $failure');
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 12),
          content: Text(
            AuthCopy(!platformAuthEnglish.value).googleFailureDetail(failure),
          ),
        ),
      );
  }

  /// Our own button, on platforms where Google allows a call to start sign-in.
  Future<void> _google(AuthCopy copy) async {
    if (_googleBusy) return;
    setState(() => _googleBusy = true);
    try {
      final token = await _googleAuth.signInHere();
      if (token == null) return;
      await widget.auth.cubit.signInWithGoogleIdToken(token);
    } on GoogleSignInFailure catch (failure) {
      _report(failure);
    } catch (error) {
      _report(
        GoogleSignInFailure(
          GoogleSignInProblem.unknown,
          'client/exception',
          error.toString(),
        ),
      );
    } finally {
      if (mounted) setState(() => _googleBusy = false);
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
                    subtitle: copy.subtitleLogin,
                  ),
                  const SizedBox(height: 22),
                  if (_googleAuth.usesSdkButton)
                    SizedBox(
                      height: 48,
                      child: Center(
                        child: _googleBusy
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : _googleAuth.sdkButton(),
                      ),
                    )
                  else
                    GoogleSignInButton(
                      copy: copy,
                      busy: _googleBusy,
                      onPressed: () => _google(copy),
                    ),
                  const SizedBox(height: 16),
                  AuthOrDivider(label: copy.orEmail),
                  const SizedBox(height: 16),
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
                          ..showSnackBar(SnackBar(content: Text(copy.forgotSoon)));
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
                  const SizedBox(height: 14),
                  TextButton(
                    key: const Key('auth.toRegister'),
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AuthFeature.registerRoute),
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
}
