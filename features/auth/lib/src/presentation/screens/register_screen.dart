import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth_config.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_fields.dart';
import '../../auth_strings.dart';

/// Name + identifier + password registration. The identifier field follows
/// the mounted [AuthConfig.identifierMode]; in `namePassword` mode the
/// username doubles as the display name, so no separate name field shows.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.config = const AuthConfig()});

  final AuthConfig config;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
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

  bool get _canSwitchMode =>
      widget.config.identifierMode == IdentifierMode.email ||
      widget.config.identifierMode == IdentifierMode.phone;

  @override
  void dispose() {
    _name.dispose();
    _emailIdentifier.dispose();
    _phoneIdentifier.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    // Navigation on success belongs to the host: it listens for
    // `UserSignedIn` on the event bus and replaces the whole stack. The
    // screen must not pop itself - whether the host's listener runs before
    // or after this await resumes, a pop here could remove the wrong route.
    final name = _mode == IdentifierMode.namePassword
        ? _activeIdentifier.text
        : _name.text;
    await context.read<AuthCubit>().register(
      name,
      _activeIdentifier.text,
      _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AuthStrings.forAppLanguage;
    final namePasswordMode = _mode == IdentifierMode.namePassword;
    final app = widget.config.appName;
    return AuthShell(
      appName: app,
      switchKey: const Key('auth.toLogin'),
      switchPrompt: s.registerSwitchPrompt,
      switchAction: s.registerSwitchAction,
      onSwitch: () => Navigator.of(context).maybePop(),
      notes: app != null
          ? [(Icons.shield_outlined, s.dataEncrypted)]
          : [
              (Icons.shield_outlined, s.dataEncrypted),
              (Icons.schedule, s.firstAppMinutes),
              (Icons.check, s.noCreditCard),
            ],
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
                  title: app == null
                      ? s.registerTitleOwner
                      : s.registerTitleApp,
                  subtitle: s.registerSubtitle(app),
                ),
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
                if (!namePasswordMode)
                  GlassField(
                    roomy: true,
                    fieldKey: const Key('auth.name'),
                    label: s.nameLabel,
                    hint: s.nameHint,
                    icon: Icons.person_outline,
                    controller: _name,
                    validator: (value) =>
                        (value?.trim().isEmpty ?? true) ? s.nameRequired : null,
                  ),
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
                  validator: (value) =>
                      (value ?? '').length < 8 ? s.atLeast8 : null,
                ),
                if (error != null) AuthErrorBanner(message: error),
                AuthSubmitButton(
                  label: app == null ? s.createAndBuild : s.createAccount,
                  submitting: submitting,
                  onPressed: _submit,
                ),
                if (widget.config.socialLogin)
                  SocialSignInSection(
                    onPressed: () => ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(s.socialSoon))),
                  ),
                const SizedBox(height: 14),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: s.agreePrefix),
                      TextSpan(
                        text: s.terms,
                        style: TextStyle(
                          color: Midnight.label,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(text: s.andWord),
                      TextSpan(
                        text: s.privacy,
                        style: TextStyle(
                          color: Midnight.label,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Midnight.muted,
                    fontSize: 11,
                    height: 1.8,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
