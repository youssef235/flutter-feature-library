import 'package:feature_auth/feature_auth.dart';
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
    _name.dispose();
    _pw.dispose();
    super.dispose();
  }

  /// Google sign-in from the register page lands on the same account the
  /// login page would find: the backend links or creates it.
  Future<void> _google(AuthCopy copy) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final token = await _googleAuth.signIn();
      if (token == null) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(copy.googleSoon)));
        return;
      }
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
                  GoogleSignInButton(copy: copy, onPressed: () => _google(copy)),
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
