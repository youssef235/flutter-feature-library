import 'dart:math' as math;

import 'package:feature_auth/feature_auth.dart';
import 'package:material_ui/material_ui.dart';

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
  late final GoogleSignInPort _googleAuth =
      widget.google ?? FirebaseGoogleSignIn();

  @override
  void initState() {
    super.initState();
    _finishGoogleRedirect();
  }

  /// Coming back from Google's redirect: the page was reloaded, and this is
  /// where the session that came back is completed.
  Future<void> _finishGoogleRedirect() async {
    try {
      final token = await _googleAuth.completeRedirect();
      if (token == null || !mounted) return;
      await widget.auth.cubit.signInWithGoogleIdToken(token);
    } on GoogleSignInFailure catch (failure) {
      if (mounted) _say(failure);
    } catch (_) {
      // Nothing waiting on this load: the ordinary case.
    }
  }

  void _say(GoogleSignInFailure failure) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AuthCopy(!platformAuthEnglish.value).googleFailure(failure))),
      );
  }

  @override
  void dispose() {
    _id.dispose();
    _pw.dispose();
    super.dispose();
  }

  /// The Google door: a Firebase popup gives an ID token, the backend verifies
  /// it and answers with the same session the email form gets.
  Future<void> _google(AuthCopy copy) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final token = await _googleAuth.signIn();
      // Null means the page is leaving for Google (redirect route) or the
      // person closed the popup: neither is an error to shout about.
      if (token == null) return;
      await widget.auth.cubit.signInWithGoogleIdToken(token);
    } on GoogleSignInFailure catch (failure) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(copy.googleFailure(failure))));
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(copy.googleFailed)));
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
                  GoogleSignInButton(copy: copy, onPressed: () => _google(copy)),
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
