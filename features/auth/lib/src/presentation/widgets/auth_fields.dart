import 'package:app_core/app_core.dart';
import 'package:flutter/services.dart'
    show LengthLimitingTextInputFormatter, TextInputFormatter;
import 'package:material_ui/material_ui.dart';

import '../../auth_config.dart';
import '../../domain/digits.dart';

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
      tint: MidnightTint.app,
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
                            color: Midnight.action,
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
                    Icon(n.$1, size: 14, color: Midnight.action),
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

/// A generated app shows its own name. There is no fallback: an app without a
/// brand shows no name at all, never the platform's — the platform's own auth
/// screens pass their name in explicitly.
class _AuthBrandName extends StatelessWidget {
  const _AuthBrandName({this.name});

  final String? name;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      if (name != null && name!.isNotEmpty)
        Text(
          name!,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: MidnightType.brand.copyWith(fontSize: 20, color: Midnight.ink),
        ),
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

/// The country keys the phone field offers, Egypt first: the platform's own
/// market. An app may run anywhere, so the key is a choice, not a constant.
const List<({String code, String name})> dialCodes = [
  (code: '+20', name: 'مصر'),
  (code: '+966', name: 'السعودية'),
  (code: '+971', name: 'الإمارات'),
  (code: '+965', name: 'الكويت'),
  (code: '+974', name: 'قطر'),
  (code: '+973', name: 'البحرين'),
  (code: '+968', name: 'عمان'),
  (code: '+962', name: 'الأردن'),
  (code: '+961', name: 'لبنان'),
  (code: '+964', name: 'العراق'),
  (code: '+970', name: 'فلسطين'),
  (code: '+963', name: 'سوريا'),
  (code: '+249', name: 'السودان'),
  (code: '+967', name: 'اليمن'),
  (code: '+212', name: 'المغرب'),
  (code: '+213', name: 'الجزائر'),
  (code: '+216', name: 'تونس'),
  (code: '+218', name: 'ليبيا'),
  (code: '+90', name: 'تركيا'),
  (code: '+1', name: 'أمريكا'),
  (code: '+44', name: 'بريطانيا'),
];

/// The key a phone field starts on.
const String defaultDialCode = '+20';

/// What a phone field accepts as it is typed: Arabic-Indic digits (an Arabic
/// keyboard) become ASCII, everything that is not a digit goes, and a `+` may
/// only open the number. The field caps the length as well, so 23 digits can
/// never be typed (Ahmed, 14 Dec 2026).
class PhoneDigitsFormatter extends TextInputFormatter {
  const PhoneDigitsFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final normalized = normalizeDigits(newValue.text);
    final plus = normalized.startsWith('+');
    final digits = normalized.replaceAll(RegExp(r'[^0-9]'), '');
    final text = plus ? '+$digits' : digits;
    if (text == newValue.text) return newValue;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// The identifier field both auth screens collect, shaped by the mounted
/// [IdentifierMode]: label, keyboard and validation follow the config, so a
/// host switches modes without touching feature code.
///
/// In phone mode the field carries its country key: it starts on
/// [defaultDialCode], the key is picked beside the number, only digits go in,
/// the length is capped at E.164's 15 digits, and the value the screens submit
/// is the whole `+20…` number.
class AuthIdentifierField extends StatefulWidget {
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
      // E.164: a country key, then 8 to 15 digits. The key sits in the field,
      // so a bare local number never submits.
      IdentifierMode.phone =>
        !RegExp(r'^\+[1-9][0-9]{7,14}$').hasMatch(normalizeDigits(v))
            ? 'اكتب رقم موبايل صحيح'
            : null,
      IdentifierMode.namePassword => v.length < 3 ? '٣ حروف على الأقل' : null,
      IdentifierMode.social => null,
    };
  }

  @override
  State<AuthIdentifierField> createState() => _AuthIdentifierFieldState();
}

class _AuthIdentifierFieldState extends State<AuthIdentifierField> {
  String _dialCode = defaultDialCode;

  @override
  void initState() {
    super.initState();
    _seedKey();
  }

  @override
  void didUpdateWidget(covariant AuthIdentifierField old) {
    super.didUpdateWidget(old);
    if (old.mode == widget.mode) return;
    if (widget.mode != IdentifierMode.phone) {
      // Leaving phone mode: a country key is neither an email nor a username.
      if (_keyOf(widget.controller.text) != null) widget.controller.text = '';
      return;
    }
    _seedKey();
  }

  /// A phone field starts on its country key, and comes back to it when the
  /// user switches from email: a number is never typed without one.
  void _seedKey() {
    if (widget.mode != IdentifierMode.phone) return;
    final known = _keyOf(widget.controller.text);
    if (known != null) {
      _dialCode = known;
      return;
    }
    _dialCode = defaultDialCode;
    widget.controller.text = defaultDialCode;
  }

  /// The known key [text] opens with, longest first so +212 never reads +2.
  static String? _keyOf(String text) {
    final t = normalizeDigits(text.trim());
    final codes = [for (final d in dialCodes) d.code]
      ..sort((a, b) => b.length.compareTo(a.length));
    for (final c in codes) {
      if (t.startsWith(c)) return c;
    }
    return null;
  }

  void _pickKey(String code) {
    final key = _keyOf(widget.controller.text);
    var rest = normalizeDigits(widget.controller.text);
    if (key != null) rest = rest.substring(key.length);
    rest = rest.replaceAll(RegExp(r'[^0-9]'), '');
    setState(() => _dialCode = code);
    widget.controller.text = '$code$rest';
  }

  @override
  Widget build(BuildContext context) {
    final mode = widget.mode;
    final phone = mode == IdentifierMode.phone;
    final (String label, TextInputType keyboard, String hint, IconData icon) =
        switch (mode) {
          IdentifierMode.email => (
            'الإيميل',
            TextInputType.emailAddress,
            'name@email.com',
            Icons.mail_outline,
          ),
          IdentifierMode.phone => (
            'رقم الموبايل',
            TextInputType.phone,
            '1012345678',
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
      controller: widget.controller,
      keyboardType: keyboard,
      validator: (value) => AuthIdentifierField.validate(mode, value),
      inputFormatters: phone
          ? const [
              PhoneDigitsFormatter(),
              LengthLimitingTextInputFormatter(16),
            ]
          : null,
      maxLength: phone ? 16 : null,
      trailing: phone
          ? _DialKeyPicker(value: _dialCode, onChanged: _pickKey)
          : null,
    );
  }
}

/// The country key beside a phone field. Compact on purpose: the number stays
/// the thing the screen is about.
class _DialKeyPicker extends StatelessWidget {
  const _DialKeyPicker({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 4),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          key: const Key('auth.dialCode'),
          value: value,
          isDense: true,
          isExpanded: true,
          borderRadius: BorderRadius.circular(12),
          dropdownColor: Midnight.glass,
          style: TextStyle(
            color: Midnight.ink,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
          icon: Icon(Icons.expand_more, size: 16, color: Midnight.muted),
          items: [
            for (final d in dialCodes)
              DropdownMenuItem<String>(
                value: d.code,
                child: Text('${d.code}', textDirection: TextDirection.ltr),
              ),
          ],
          onChanged: (v) {
            if (v != null && v != value) onChanged(v);
          },
        ),
      ),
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
        child: PrimaryButton(
          label: label,
          loading: submitting,
          onPressed: submitting ? null : onPressed,
          height: 50,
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
