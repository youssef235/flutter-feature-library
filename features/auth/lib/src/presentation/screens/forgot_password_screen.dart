import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth_config.dart';
import '../../domain/digits.dart';
import '../../domain/repositories/auth_repository.dart';
import '../widgets/auth_fields.dart';
import '../../auth_strings.dart';

/// The customer's half of a password reset, in the two steps the backend
/// asks for:
///
///  1. `reset-request` — the address only. The server answers 202 whether or
///     not it has an account, so the screen says «لو الإيميل مسجّل» and never
///     turns into a way to find out who has an account here.
///  2. `reset-confirm` — the code the app's owner issues from the dashboard
///     plus the new password. The owner is the one who reads the code out,
///     because the platform sends no mail; the server kills every older
///     session of the account, so the customer signs in again.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    required this.repository,
    this.config = const AuthConfig(),
  });

  final AuthRepository repository;
  final AuthConfig config;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();

  /// 1: the address, 2: the code and the new password, 3: done.
  int _step = 1;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.repository.requestPasswordReset(email: _email.text);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _step = 2;
      });
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = authFailureText(e);
      });
    }
  }

  Future<void> _confirm() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.repository.confirmPasswordReset(
        email: normalizeDigits(_email.text.trim()),
        code: normalizeDigits(_code.text.trim()),
        newPassword: _password.text,
      );
      if (!mounted) return;
      setState(() {
        _busy = false;
        _step = 3;
      });
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = authFailureText(e);
      });
    }
  }

  void _backToLogin() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AuthStrings.forAppLanguage;
    return AuthShell(
      appName: widget.config.appName,
      switchPrompt: s.forgotSwitchPrompt,
      switchAction: s.forgotSwitchAction,
      onSwitch: _backToLogin,
      notes: [(Icons.shield_outlined, s.secureNote)],
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_step == 1) ...[
              AuthHeading(title: s.forgotTitle, subtitle: s.forgotSubtitle),
              AuthIdentifierField(
                mode: IdentifierMode.email,
                controller: _email,
              ),
            ] else if (_step == 2) ...[
              AuthHeading(
                title: s.codeTitle,
                subtitle: s.codeBody(_email.text.trim()),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  s.requestSent,
                  key: const Key('auth.forgot.sent'),
                  style: TextStyle(
                    color: Midnight.action,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                  ),
                ),
              ),
              GlassField(
                roomy: true,
                fieldKey: const Key('auth.forgot.code'),
                label: s.codeLabel,
                hint: s.codeHint,
                icon: Icons.pin_outlined,
                controller: _code,
                keyboardType: TextInputType.number,
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? s.codeRequired : null,
              ),
              AuthPasswordField(
                fieldKey: const Key('auth.forgot.password'),
                controller: _password,
                labelText: s.newPassword,
              ),
            ] else ...[
              AuthHeading(title: s.doneTitle, subtitle: s.doneBody),
            ],
            if (_error != null) AuthErrorBanner(message: _error!),
            const SizedBox(height: 14),
            if (_step == 1)
              AuthSubmitButton(
                label: s.sendCode,
                submitting: _busy,
                onPressed: _sendCode,
              )
            else if (_step == 2)
              AuthSubmitButton(
                label: s.changePassword,
                submitting: _busy,
                onPressed: _confirm,
              )
            else
              AuthSubmitButton(
                label: s.backToLogin,
                submitting: false,
                onPressed: _backToLogin,
              ),
          ],
        ),
      ),
    );
  }
}
