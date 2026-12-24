import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth_config.dart';
import '../../auth_feature.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../../domain/digits.dart';
import '../widgets/auth_fields.dart';
import '../../auth_strings.dart';

/// Identifier + password login, shaped by the mounted [AuthConfig]:
/// the identifier field follows `identifierMode`, and the social section
/// appears only when `socialLogin` is enabled (or the mode itself is
/// social). Navigation after a successful sign-in belongs to the host app,
/// which listens for `UserSignedIn` on the event bus.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.config = const AuthConfig()});

  final AuthConfig config;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  // One controller per tab: switching from the phone tab to the email tab
  // must not carry the number into the email field, and must not wipe what
  // was typed on the other side either.
  final _emailIdentifier = TextEditingController();
  final _phoneIdentifier = TextEditingController();
  final _password = TextEditingController();
  late IdentifierMode _mode = widget.config.identifierMode;

  /// The field of the tab that is open right now.
  TextEditingController get _activeIdentifier =>
      _mode == IdentifierMode.phone ? _phoneIdentifier : _emailIdentifier;
  bool _remember = true;

  bool get _canSwitchMode =>
      widget.config.identifierMode == IdentifierMode.email ||
      widget.config.identifierMode == IdentifierMode.phone;

  @override
  void dispose() {
    _emailIdentifier.dispose();
    _phoneIdentifier.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    // A phone typed on an Arabic keyboard reaches the server as ASCII.
    context.read<AuthCubit>().signIn(
      normalizeDigits(_activeIdentifier.text.trim()),
      _password.text,
    );
  }

  void _socialNotAvailable() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AuthStrings.forAppLanguage.socialSoon)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AuthStrings.forAppLanguage;
    final socialOnly = widget.config.identifierMode == IdentifierMode.social;
    final app = widget.config.appName;
    return AuthShell(
      appName: app,
      switchKey: const Key('auth.toRegister'),
      switchPrompt: s.loginSwitchPrompt,
      switchAction: s.loginSwitchAction,
      onSwitch: () =>
          Navigator.of(context).pushNamed(AuthFeature.registerRoute),
      notes: [(Icons.shield_outlined, s.secureNote)],
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          final submitting = state is AuthSubmitting;
          final error = state is AuthSignedOut ? state.errorMessage : null;
          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthHeading(
                  appName: app,
                  title: s.loginTitle,
                  subtitle: s.loginSubtitle(app),
                ),
                if (!socialOnly) ...[
                  if (_canSwitchMode) ...[
                    GlassSegmented(
                      roomy: true,
                      labels: [s.byEmail, s.byPhone],
                      index: _mode == IdentifierMode.email ? 0 : 1,
                      onChanged: (i) => setState(
                        () => _mode = i == 0
                            ? IdentifierMode.email
                            : IdentifierMode.phone,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  AuthIdentifierField(
                    // One field per tab: switching tabs must not carry the
                    // other tab's text or its validation state across.
                    key: ValueKey<IdentifierMode>(_mode),
                    mode: _mode,
                    controller: _activeIdentifier,
                  ),
                  AuthPasswordField(
                    fieldKey: const Key('auth.password'),
                    controller: _password,
                  ),
                  Row(
                    children: [
                      // The two labels are longer in English than in Arabic:
                      // the remember-me side takes the room it needs and the
                      // link keeps its own, so neither runs off the row.
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _remember = !_remember),
                          child: Row(
                            children: [
                              Container(
                                width: 18,
                                height: 18,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _remember ? Midnight.action : null,
                                  borderRadius: BorderRadius.circular(2),
                                  border: Border.all(
                                    color: _remember
                                        ? Midnight.action
                                        : Midnight.line,
                                  ),
                                ),
                                child: _remember
                                    ? Icon(
                                        Icons.check,
                                        size: 13,
                                        color: Midnight.bg,
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 8),
                              // The two labels are longer in English than in
                              // Arabic; each gives way instead of running off the
                              // row.
                              Flexible(
                                child: Text(
                                  s.rememberMe,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Midnight.label,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        key: const Key('auth.forgot'),
                        onTap: () => Navigator.of(
                          context,
                        ).pushNamed(AuthFeature.forgotRoute),
                        child: Text(
                          s.forgotPassword,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Midnight.action,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (error != null) AuthErrorBanner(message: error),
                const SizedBox(height: 14),
                if (!socialOnly)
                  AuthSubmitButton(
                    label: s.signIn,
                    submitting: submitting,
                    onPressed: _submit,
                  ),
                if (widget.config.socialLogin || socialOnly)
                  SocialSignInSection(onPressed: _socialNotAvailable),
              ],
            ),
          );
        },
      ),
    );
  }
}
