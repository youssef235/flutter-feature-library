import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth_config.dart';

/// The auth screens belong to the app, not to the platform: they read the
/// Atelier tokens in [Midnight] the way every other app screen does - the
/// owner's accent, hairlines, square corners - and they follow the app's own
/// light/dark setting. No gradient, no glow, no shadow, no card.

/// The app's glyph in a hairline square: the mark every app screen uses.
class AuthMark extends StatelessWidget {
  const AuthMark({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(2),
      border: Border.all(color: Midnight.line),
    ),
    child: Icon(Icons.terminal, size: size * .5, color: Midnight.ink),
  );
}

/// Page frame: the app's glyph and name on the right, the switch link on the
/// left, one hairline under the header, and the form straight on the canvas.
/// Trust notes sit at the bottom on wide screens.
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
      tint: MidnightTint.violet,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(hPad, 18, hPad, 16),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const AuthMark(),
                      const SizedBox(width: 10),
                      Flexible(child: _AuthBrandName(name: appName)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // The single call to the other screen lives here, once.
                GestureDetector(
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
                            color: Midnight.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    style: const TextStyle(fontSize: 12.5),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: Midnight.line),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20, 28, 20, wide ? 60 : 32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: child,
                ),
              ),
            ),
          ),
          if (wide && notes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(56, 0, 56, 26),
              child: Row(
                children: [
                  for (final n in notes) ...[
                    Icon(n.$1, size: 14, color: Midnight.accent),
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

/// A generated app shows its own name and no platform tagline. Null keeps
/// the platform name and tagline, for the platform's own auth screens.
class _AuthBrandName extends StatelessWidget {
  const _AuthBrandName({this.name});

  final String? name;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        name ?? 'بَنّاء',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: MidnightType.brand.copyWith(fontSize: 20, color: Midnight.ink),
      ),
      if (name == null) ...[
        const SizedBox(height: 2),
        Text(
          'منصة توليد التطبيقات',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: MidnightType.link.copyWith(color: Midnight.muted),
        ),
      ],
    ],
  );
}

/// Card title: the mark, one headline in the app's display face, then the
/// subtitle.
class AuthHeading extends StatelessWidget {
  const AuthHeading({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AuthMark(size: 54),
        const SizedBox(height: 18),
        Text(
          title,
          textAlign: TextAlign.center,
          style: MidnightType.displayXl.copyWith(color: Midnight.ink),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(color: Midnight.muted, fontSize: 12.5, height: 1.7),
        ),
        const SizedBox(height: 26),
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

/// The screen's one primary action: a flat accent block, square, the same
/// shape as the cart's checkout button. Shows a spinner while [submitting].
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
        child: Material(
          color: submitting
              ? Midnight.accent.withValues(alpha: .55)
              : Midnight.accent,
          child: InkWell(
            onTap: submitting ? null : onPressed,
            child: SizedBox(
              height: 50,
              child: Center(
                child: submitting
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Midnight.bg,
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            label,
                            maxLines: 1,
                            style: MidnightType.section.copyWith(
                              color: Midnight.bg,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ),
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
        style: TextStyle(color: Midnight.danger, fontSize: 12.5),
      ),
    );
  }
}
