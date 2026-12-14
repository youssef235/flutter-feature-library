import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:material_ui/material_ui.dart';

import '../auth/google_sign_in.dart';
import 'platform_auth_shell.dart';

/// Registration page of the builder platform (route `/auth/register`, builder
/// only). Same mockup layout as [PlatformLoginPage] via [PlatformAuthShell];
/// generated apps keep the auth feature's own register screen. Same keys as
/// that screen.
class PlatformRegisterPage extends StatefulWidget {
  const PlatformRegisterPage({super.key, required this.auth, this.google});

  final AuthFeature auth;

  /// Google sign-in; a test passes a fake, production leaves it null.
  final GoogleSignInPort? google;

  @override
  State<PlatformRegisterPage> createState() => _PlatformRegisterPageState();
}

class _PlatformRegisterPageState extends State<PlatformRegisterPage> {
  final _form = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _name = TextEditingController();
  final _pw = TextEditingController();
  bool _hide = true;
  bool _googleBusy = false;
  late final GoogleSignInPort _googleAuth =
      widget.google ?? FirebaseGoogleSignIn();

  @override
  void initState() {
    super.initState();
    _finishGoogleRedirect();
  }

  /// Coming back from Google. Only a load that left a marker is treated as a
  /// return trip; every ordinary page load stays silent.
  Future<void> _finishGoogleRedirect() async {
    final cubit = widget.auth.cubit;
    if (!await cubit.takeGoogleRedirectPending()) return;
    if (!mounted) return;
    setState(() => _googleBusy = true);
    try {
      final token = await _googleAuth.completeRedirect();
      if (!mounted) return;
      if (token == null || token.isEmpty) {
        _report(
          const GoogleSignInFailure(
            GoogleSignInProblem.redirectReturnedNothing,
            'auth/no-redirect-result',
            'The browser came back from Google without a Firebase result.',
          ),
        );
        return;
      }
      await cubit.signInWithGoogleIdToken(token);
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

  /// Never silent: the reason, Firebase's code and its message, on the page
  /// and in the browser console.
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

  /// The Google door.
  Future<void> _google(AuthCopy copy) async {
    if (_googleBusy) return;
    setState(() => _googleBusy = true);
    final cubit = widget.auth.cubit;
    try {
      await cubit.markGoogleRedirectPending();
      final outcome = await _googleAuth.signIn();
      switch (outcome) {
        case GoogleSignInCompleted(:final idToken):
          await cubit.clearGoogleRedirectPending();
          await cubit.signInWithGoogleIdToken(idToken);
        case GoogleSignInRedirecting():
          // The page is leaving for Google: keep the marker and the spinner,
          // they are what completes the session when it comes back.
          return;
        case GoogleSignInDismissed():
          await cubit.clearGoogleRedirectPending();
      }
    } on GoogleSignInFailure catch (failure) {
      await cubit.clearGoogleRedirectPending();
      _report(failure);
    } catch (error) {
      await cubit.clearGoogleRedirectPending();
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
    widget.auth.cubit.register(_name.text.trim(), _id.text.trim(), _pw.text);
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
                    greeting: copy.greetingRegister,
                    title: copy.titleRegister,
                    subtitle: copy.subtitleRegister,
                  ),
                  const SizedBox(height: 22),
                  GoogleSignInButton(
                    copy: copy,
                    busy: _googleBusy,
                    onPressed: () => _google(copy),
                  ),
                  const SizedBox(height: 16),
                  AuthOrDivider(label: copy.orEmail),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('auth.name'),
                    controller: _name,
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? copy.nameRequired : null,
                    decoration: authFieldDecoration(copy.name),
                  ),
                  const SizedBox(height: 12),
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
                        (v ?? '').length < 8 ? copy.passwordShort : null,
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
                  if (error != null) ...[
                    const SizedBox(height: 12),
                    AuthErrorBox(message: error),
                  ],
                  const SizedBox(height: 16),
                  AuthPrimaryButton(
                    label: copy.submitRegister,
                    submitting: submitting,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 14),
                  TextButton(
                    key: const Key('auth.toLogin'),
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: Text(
                      copy.toLogin,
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
