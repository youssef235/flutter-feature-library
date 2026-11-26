import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth_config.dart';
import '../../auth_feature.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_fields.dart';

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
  final _identifier = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthCubit>().signIn(_identifier.text, _password.text);
  }

  void _socialNotAvailable() {
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Social sign-in is coming soon.')));
  }

  @override
  Widget build(BuildContext context) {
    final socialOnly = widget.config.identifierMode == IdentifierMode.social;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: BlocBuilder<AuthCubit, AuthState>(
                builder: (context, state) {
                  final submitting = state is AuthSubmitting;
                  final error =
                      state is AuthSignedOut ? state.errorMessage : null;
                  return Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Welcome back',
                            style: Theme.of(context).textTheme.headlineMedium),
                        const SizedBox(height: AppSpacing.sm),
                        Text('Sign in to continue',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: AppColors.textSecondary)),
                        const SizedBox(height: AppSpacing.xl),
                        if (!socialOnly) ...[
                          AuthIdentifierField(
                            mode: widget.config.identifierMode,
                            controller: _identifier,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AuthPasswordField(
                            fieldKey: const Key('auth.password'),
                            controller: _password,
                          ),
                        ],
                        if (error != null) AuthErrorBanner(message: error),
                        const SizedBox(height: AppSpacing.lg),
                        if (!socialOnly)
                          AuthSubmitButton(
                            label: 'Sign in',
                            submitting: submitting,
                            onPressed: _submit,
                          ),
                        if (widget.config.socialLogin || socialOnly) ...[
                          const SizedBox(height: AppSpacing.md),
                          SocialSignInSection(onPressed: _socialNotAvailable),
                        ],
                        const SizedBox(height: AppSpacing.sm),
                        TextButton(
                          key: const Key('auth.toRegister'),
                          onPressed: () => Navigator.of(context)
                              .pushNamed(AuthFeature.registerRoute),
                          child: const Text("Don't have an account? Register"),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
