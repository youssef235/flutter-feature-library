import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth_config.dart';

/// The identifier field both auth screens collect, shaped by the mounted
/// [IdentifierMode]: label, keyboard and validation follow the config, so
/// a host switches modes without touching feature code.
class AuthIdentifierField extends StatelessWidget {
  const AuthIdentifierField({
    super.key,
    required this.mode,
    required this.controller,
  });

  final IdentifierMode mode;
  final TextEditingController controller;

  static String? validate(IdentifierMode mode, String? value) {
    final v = value?.trim() ?? '';
    return switch (mode) {
      IdentifierMode.email => v.isEmpty
          ? 'Email is required'
          : (!v.contains('@') ? 'Enter a valid email' : null),
      IdentifierMode.phone => !RegExp(r'^\+?[0-9]{7,15}$').hasMatch(v)
          ? 'Enter a valid phone number'
          : null,
      IdentifierMode.namePassword =>
        v.length < 3 ? 'At least 3 characters' : null,
      IdentifierMode.social => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final (String label, TextInputType keyboard) = switch (mode) {
      IdentifierMode.email => ('Email', TextInputType.emailAddress),
      IdentifierMode.phone => ('Phone number', TextInputType.phone),
      IdentifierMode.namePassword => ('Username', TextInputType.text),
      IdentifierMode.social => ('Identifier', TextInputType.text),
    };
    return TextFormField(
      key: const Key('auth.identifier'),
      controller: controller,
      keyboardType: keyboard,
      decoration: InputDecoration(labelText: label),
      validator: (value) => validate(mode, value),
    );
  }
}

/// Shared password field with visibility toggle.
class AuthPasswordField extends StatefulWidget {
  const AuthPasswordField({
    super.key,
    required this.fieldKey,
    required this.controller,
    this.labelText = 'Password',
    this.validator,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String labelText;
  final String? Function(String?)? validator;

  static String? validatePassword(String? value) {
    if ((value ?? '').isEmpty) return 'Password is required';
    if ((value ?? '').length < 8) return 'At least 8 characters';
    return null;
  }

  @override
  State<AuthPasswordField> createState() => _AuthPasswordFieldState();
}

class _AuthPasswordFieldState extends State<AuthPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: widget.fieldKey,
      controller: widget.controller,
      obscureText: _obscure,
      decoration: InputDecoration(
        labelText: widget.labelText,
        suffixIcon: IconButton(
          icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      ),
      validator: widget.validator ?? AuthPasswordField.validatePassword,
    );
  }
}

/// Full-width submit button that shows a spinner while [submitting].
class AuthSubmitButton extends StatelessWidget {
  const AuthSubmitButton({
    super.key,
    required this.label,
    required this.submitting,
    required this.onPressed,
  });

  final String label;
  final bool submitting;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      key: const Key('auth.submit'),
      onPressed: submitting ? null : onPressed,
      child: submitting
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(label),
    );
  }
}

/// Social sign-in buttons. Shown only when the mounted config enables
/// social login; wiring them to a provider is a backend milestone, so for
/// now [onPressed] receives the tap and the screen explains the state.
class SocialSignInSection extends StatelessWidget {
  const SocialSignInSection({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('auth.socialSection'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          key: const Key('auth.social.google'),
          onPressed: onPressed,
          icon: const Icon(Icons.g_mobiledata),
          label: const Text('Continue with Google'),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          key: const Key('auth.social.apple'),
          onPressed: onPressed,
          icon: const Icon(Icons.apple),
          label: const Text('Continue with Apple'),
        ),
      ],
    );
  }
}

/// Inline error banner shown after a failed attempt.
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Text(
        message,
        key: const Key('auth.error'),
        style: const TextStyle(color: AppColors.error),
      ),
    );
  }
}
