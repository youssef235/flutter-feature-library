import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth_config.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_fields.dart';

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
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _identifier.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    // Navigation on success belongs to the host: it listens for
    // `UserSignedIn` on the event bus and replaces the whole stack. The
    // screen must not pop itself - whether the host's listener runs before
    // or after this await resumes, a pop here could remove the wrong route.
    final name = widget.config.identifierMode == IdentifierMode.namePassword
        ? _identifier.text
        : _name.text;
    await context
        .read<AuthCubit>()
        .register(name, _identifier.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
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
                  final namePasswordMode = widget.config.identifierMode ==
                      IdentifierMode.namePassword;
                  return Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!namePasswordMode) ...[
                          TextFormField(
                            key: const Key('auth.name'),
                            controller: _name,
                            decoration:
                                const InputDecoration(labelText: 'Full name'),
                            validator: (value) =>
                                (value?.trim().isEmpty ?? true)
                                    ? 'Name is required'
                                    : null,
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        AuthIdentifierField(
                          mode: widget.config.identifierMode,
                          controller: _identifier,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AuthPasswordField(
                          fieldKey: const Key('auth.password'),
                          controller: _password,
                          validator: (value) =>
                              (value ?? '').length < 8
                                  ? 'At least 8 characters'
                                  : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AuthPasswordField(
                          fieldKey: const Key('auth.confirm'),
                          controller: _confirm,
                          labelText: 'Confirm password',
                          validator: (value) => value != _password.text
                              ? 'Passwords do not match'
                              : null,
                        ),
                        if (error != null) AuthErrorBanner(message: error),
                        const SizedBox(height: AppSpacing.lg),
                        AuthSubmitButton(
                          label: 'Register',
                          submitting: submitting,
                          onPressed: _submit,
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
