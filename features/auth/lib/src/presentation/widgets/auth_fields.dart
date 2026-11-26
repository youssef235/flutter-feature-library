import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

/// Shared email field with validation, used by both auth screens.
class AuthEmailField extends StatelessWidget {
  const AuthEmailField({super.key, required this.controller});

  final TextEditingController controller;

  static String? validate(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required';
    if (!v.contains('@')) return 'Enter a valid email';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: const Key('auth.email'),
      controller: controller,
      keyboardType: TextInputType.emailAddress,
      decoration: const InputDecoration(labelText: 'Email'),
      validator: validate,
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
