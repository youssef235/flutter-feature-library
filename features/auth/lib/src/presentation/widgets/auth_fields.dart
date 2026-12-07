import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth_config.dart';

/// Platform tint shared by the auth screens (design/platform 06/07).
MidnightTint get authTint => MidnightTint.platform;

/// Page frame of design/platform 06-signup and 07-login: brand on the
/// right, the switch link on the left, one centered glass card, and the
/// trust notes at the bottom on wide screens.
class AuthShell extends StatelessWidget {
  const AuthShell({
    super.key,
    required this.child,
    required this.switchPrompt,
    required this.switchAction,
    required this.onSwitch,
    this.notes = const [],
    this.switchKey,
    this.appName,
  });

  final String? appName;
  final Widget child;
  final String switchPrompt;
  final String switchAction;
  final VoidCallback onSwitch;
  final List<(IconData, String)> notes;
  final Key? switchKey;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final hPad = wide ? 56.0 : 20.0;
    return MidnightScaffold(
      tint: authTint,
      child: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(hPad, 22, hPad, 0),
                child: Row(
                  children: [
                    // Both ends shrink: a long app name or a long prompt
                    // shortens instead of overflowing the header row.
                    Flexible(child: PlatformBrand(name: appName)),
                    const SizedBox(width: 12),
                    Flexible(
                      child: GestureDetector(
                        key: switchKey,
                        onTap: onSwitch,
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '$switchPrompt ',
                                style: TextStyle(color: Midnight.muted),
                              ),
                              TextSpan(
                                text: switchAction,
                                style: TextStyle(
                                  color: authTint.acc,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, wide ? 60 : 24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 432),
                      child: GlassCard(
                        radius: 26,
                        padding: const EdgeInsets.fromLTRB(38, 34, 38, 30),
                        color: const Color(0x0DFFFFFF),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (wide && notes.isNotEmpty)
            Positioned(
              bottom: 26,
              right: 56,
              child: Row(
                children: [
                  for (final n in notes) ...[
                    Icon(n.$1, size: 14, color: authTint.acc),
                    const SizedBox(width: 6),
                    Text(
                      n.$2,
                      style: TextStyle(color: Midnight.muted, fontSize: 11.5),
                    ),
                    const SizedBox(width: 18),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Card title: bold line with one gradient word, then the subtitle.
class AuthHeading extends StatelessWidget {
  const AuthHeading({
    super.key,
    required this.title,
    this.gradientWord,
    required this.subtitle,
  });

  final String title;
  final String? gradientWord;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: Midnight.ink,
      fontSize: 27,
      fontWeight: FontWeight.w800,
    );
    return Column(
      children: [
        Container(
          width: 54,
          height: 54,
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            gradient: authTint.gradient,
            borderRadius: BorderRadius.circular(17),
            boxShadow: [
              BoxShadow(
                color: authTint.acc.withValues(alpha: .3),
                blurRadius: 24,
              ),
            ],
          ),
          child: Icon(Icons.terminal, size: 26, color: authTint.ink),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            Text(title, style: style),
            if (gradientWord != null)
              GradientText(gradientWord!, tint: authTint, style: style),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(color: Midnight.muted, fontSize: 13.5),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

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
      IdentifierMode.email =>
        v.isEmpty
            ? 'الإيميل مطلوب'
            : (!v.contains('@') ? 'اكتب إيميل صحيح' : null),
      IdentifierMode.phone =>
        !RegExp(r'^\+?[0-9]{7,15}$').hasMatch(v)
            ? 'اكتب رقم موبايل صحيح'
            : null,
      IdentifierMode.namePassword => v.length < 3 ? '٣ حروف على الأقل' : null,
      IdentifierMode.social => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final (
      String label,
      TextInputType keyboard,
      String hint,
      IconData icon,
    ) = switch (mode) {
      IdentifierMode.email => (
        'الإيميل',
        TextInputType.emailAddress,
        'name@email.com',
        Icons.mail_outline,
      ),
      IdentifierMode.phone => (
        'رقم الموبايل',
        TextInputType.phone,
        '01012345678',
        Icons.phone_outlined,
      ),
      IdentifierMode.namePassword => (
        'اسم المستخدم',
        TextInputType.text,
        'username',
        Icons.person_outline,
      ),
      IdentifierMode.social => (
        'المعرّف',
        TextInputType.text,
        '',
        Icons.person_outline,
      ),
    };
    return GlassField(
      roomy: true,
      fieldKey: const Key('auth.identifier'),
      label: label,
      hint: hint,
      icon: icon,
      controller: controller,
      keyboardType: keyboard,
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
    this.labelText = 'كلمة المرور',
    this.validator,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String labelText;
  final String? Function(String?)? validator;

  static String? validatePassword(String? value) {
    if ((value ?? '').isEmpty) return 'كلمة المرور مطلوبة';
    if ((value ?? '').length < 8) return '٨ حروف على الأقل';
    return null;
  }

  @override
  State<AuthPasswordField> createState() => _AuthPasswordFieldState();
}

class _AuthPasswordFieldState extends State<AuthPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return GlassField(
      roomy: true,
      fieldKey: widget.fieldKey,
      label: widget.labelText,
      hint: '••••••••••',
      icon: Icons.lock_outline,
      controller: widget.controller,
      obscure: _obscure,
      trailing: IconButton(
        icon: Icon(
          _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          size: 18,
          color: Midnight.muted,
        ),
        onPressed: () => setState(() => _obscure = !_obscure),
      ),
      validator: widget.validator ?? AuthPasswordField.validatePassword,
    );
  }
}

/// Full-width gradient submit button that shows a spinner while
/// [submitting].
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
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: KeyedSubtree(
        key: const Key('auth.submit'),
        child: GradientButton(
          roomy: true,
          tint: authTint,
          label: label,
          loading: submitting,
          onPressed: submitting ? null : onPressed,
        ),
      ),
    );
  }
}

/// Google / Apple buttons under "أو تابع بـ". Shown only when the mounted
/// config enables social login; wiring them to a provider is a backend
/// milestone, so [onPressed] receives the tap and the screen explains it.
class SocialSignInSection extends StatelessWidget {
  const SocialSignInSection({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('auth.socialSection'),
      children: [
        const OrDivider('أو تابع بـ'),
        Row(
          children: [
            Expanded(
              child: KeyedSubtree(
                key: const Key('auth.social.google'),
                child: SocialButton(
                  label: 'Google',
                  onTap: onPressed,
                  icon: const Text(
                    'G',
                    style: TextStyle(
                      color: Color(0xFF4285F4),
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: KeyedSubtree(
                key: const Key('auth.social.apple'),
                child: SocialButton(
                  label: 'Apple',
                  onTap: onPressed,
                  icon: Icon(Icons.apple, size: 18, color: Midnight.ink),
                ),
              ),
            ),
          ],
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
      padding: const EdgeInsets.only(top: 4, bottom: 6),
      child: Text(
        message,
        key: const Key('auth.error'),
        textAlign: TextAlign.start,
        style: const TextStyle(color: SemanticColors.danger, fontSize: 12.5),
      ),
    );
  }
}
