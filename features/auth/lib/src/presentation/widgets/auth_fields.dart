import 'package:app_core/app_core.dart';
import 'package:flutter/services.dart'
    show LengthLimitingTextInputFormatter, TextInputFormatter;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import 'dial_codes.dart';

import '../../auth_config.dart';
import '../../domain/digits.dart';
import '../../auth_strings.dart';

/// The auth screens belong to the app, not to the platform: they read the
/// Atelier tokens in [Midnight] the way every other app screen does - the
/// owner's accent, hairlines, square corners - and they follow the app's own
/// light/dark setting. No gradient, no glow, no shadow, no card.

/// The app's mark on the auth screens: the first letter of its name in a
/// hairline circle, so a new app never shows a placeholder glyph the owner did
/// not choose. The mark appears once per screen - the heading carries it, and
/// the header carries the name - because the same square twice read as a
/// placeholder repeated.
class AuthMark extends StatelessWidget {
  const AuthMark({super.key, this.size = 40, this.appName});

  final double size;
  final String? appName;

  @override
  Widget build(BuildContext context) {
    final name = (appName ?? '').trim();
    final s = AuthStrings.forAppLanguage;
    final initial = name.isEmpty
        ? s.initialFallback
        : name.substring(0, 1).toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Midnight.line),
      ),
      child: Text(
        initial,
        style: TextStyle(
          color: Midnight.ink,
          fontSize: size * .42,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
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
                    children: [Flexible(child: _AuthBrandName(name: appName))],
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
  const AuthHeading({
    super.key,
    required this.title,
    required this.subtitle,
    this.appName,
  });

  final String title;
  final String subtitle;
  final String? appName;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AuthMark(size: 54, appName: appName),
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
    final s = AuthStrings.forAppLanguage;
    final v = value?.trim() ?? '';
    return switch (mode) {
      IdentifierMode.email =>
        v.isEmpty
            ? s.emailRequired
            : (!v.contains('@') ? s.emailInvalid : null),
      // E.164: a country key, then 8 to 15 digits. The key sits in the field,
      // so a bare local number never submits.
      IdentifierMode.phone =>
        !RegExp(r'^\+[1-9][0-9]{7,14}$').hasMatch(normalizeDigits(v))
            ? s.phoneInvalid
            : null,
      IdentifierMode.namePassword => v.length < 3 ? s.atLeast3 : null,
      IdentifierMode.social => null,
    };
  }

  @override
  State<AuthIdentifierField> createState() => _AuthIdentifierFieldState();
}

OutlineInputBorder _authBorder(Color c) => OutlineInputBorder(
  borderRadius: BorderRadius.circular(2),
  borderSide: BorderSide(color: c),
);

class _AuthIdentifierFieldState extends State<AuthIdentifierField> {
  String _dialCode = defaultDialCode;

  /// What the field shows: the national number on its own, grouped. The
  /// country key is not typed into it: it sits in the field's own start, so
  /// the number the user reads is only their number.
  final TextEditingController _display = TextEditingController();

  /// True while this widget writes [AuthIdentifierField.controller], so its
  /// own write does not read back as the user typing.
  bool _writing = false;

  @override
  void initState() {
    super.initState();
    _seedKey();
    _display.addListener(_onTyped);
  }

  @override
  void dispose() {
    _display.removeListener(_onTyped);
    _display.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant AuthIdentifierField old) {
    super.didUpdateWidget(old);
    if (old.mode == widget.mode) return;
    if (widget.mode != IdentifierMode.phone) {
      // Leaving phone mode: a country key is neither an email nor a username.
      if (dialCodeOf(widget.controller.text) != null) {
        widget.controller.text = '';
      }
      _display.clear();
      return;
    }
    _seedKey();
  }

  /// A phone field starts on its country key, and comes back to it when the
  /// user switches from email: a number is never typed without one.
  void _seedKey() {
    if (widget.mode != IdentifierMode.phone) return;
    final known = dialCodeOf(widget.controller.text) ?? defaultDialCode;
    _dialCode = known;
    _display.text = _group(_digitsOf(widget.controller.text, known));
    _write();
  }

  /// The digits of [text] once [code] is taken off it.
  static String _digitsOf(String text, String code) {
    var t = normalizeDigits(text).replaceAll(RegExp(r'[^0-9+]'), '');
    if (t.startsWith(code)) t = t.substring(code.length);
    return t.replaceAll(RegExp(r'[^0-9]'), '');
  }

  /// How many digits the whole number may hold: E.164 allows 15, and the
  /// country key is part of them.
  int get _maxDigits => 15 - _dialCode.replaceAll('+', '').length;

  /// The national number as it is read: Egypt groups 3-4-4 (010 1234 5678),
  /// anywhere else in threes from the right.
  static String _group(String digits) {
    if (digits.isEmpty) return '';
    // A left-to-right mark: the digits keep their order inside the right to
    // left field, so 010 1234 5678 never reads 5678 1234 010.
    const lrm = '\u200E';
    if (digits.length == 11 && digits.startsWith('01')) {
      return '$lrm${digits.substring(0, 3)} ${digits.substring(3, 7)} '
          '${digits.substring(7)}';
    }
    final out = <String>[];
    var end = digits.length;
    while (end > 0) {
      final start = end - 3 < 0 ? 0 : end - 3;
      out.insert(0, digits.substring(start, end));
      end = start;
    }
    return '$lrm${out.join(' ')}';
  }

  void _onTyped() {
    if (_writing) return;
    final typed = _display.text;
    var digits = normalizeDigits(typed).replaceAll(RegExp(r'[^0-9+]'), '');
    // A pasted whole number carries its own key: take it off instead of
    // leaving it in the national part.
    final codeDigits = _dialCode.replaceAll('+', '');
    if (digits.startsWith('+$codeDigits')) {
      digits = digits.substring(codeDigits.length + 1);
    } else if (digits.startsWith(codeDigits) && digits.length > _maxDigits) {
      digits = digits.substring(codeDigits.length);
    }
    digits = digits.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > _maxDigits) digits = digits.substring(0, _maxDigits);
    final grouped = _group(digits);
    if (grouped != typed) {
      _display.value = TextEditingValue(
        text: grouped,
        selection: TextSelection.collapsed(offset: grouped.length),
      );
    }
    _write();
  }

  /// The number the screens submit: the key and the digits together.
  void _write() {
    final digits = _digitsOf(_display.text, _dialCode);
    _writing = true;
    widget.controller.text = '$_dialCode$digits';
    _writing = false;
  }

  void _pickKey(String code) {
    final digits = _digitsOf(_display.text, _dialCode);
    setState(() => _dialCode = code);
    _display.text = _group(digits);
    _write();
  }

  @override
  Widget build(BuildContext context) {
    final mode = widget.mode;
    final phone = mode == IdentifierMode.phone;
    final (
      String label,
      TextInputType keyboard,
      String hint,
      IconData icon,
    ) = switch (mode) {
      IdentifierMode.email => (
        AuthStrings.forAppLanguage.emailLabel,
        TextInputType.emailAddress,
        'name@email.com',
        Icons.mail_outline,
      ),
      IdentifierMode.phone => (
        AuthStrings.forAppLanguage.phoneLabel,
        TextInputType.phone,
        // A whole example, spaced the way the field spaces it, so an
        // empty field never reads as one that already holds a number.
        '\u200E010 1234 5678',
        Icons.phone_outlined,
      ),
      IdentifierMode.namePassword => (
        AuthStrings.forAppLanguage.usernameLabel,
        TextInputType.text,
        'username',
        Icons.person_outline,
      ),
      IdentifierMode.social => (
        AuthStrings.forAppLanguage.identifierLabel,
        TextInputType.text,
        '',
        Icons.person_outline,
      ),
    };
    if (phone) {
      // One box, one height: the key at the start of the line (the right in
      // Arabic), a hairline, then the number. Laid out by hand because the
      // key must open the line in Arabic, which the field's own decoration
      // places on the other side.
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Text(
                label,
                style: TextStyle(
                  color: Midnight.label,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Directionality(
              textDirection: AppMoney.language.isArabic
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: TextFormField(
                key: const Key('auth.identifier'),
                controller: _display,
                keyboardType: keyboard,
                validator: (value) =>
                    AuthIdentifierField.validate(mode, widget.controller.text),
                inputFormatters: [
                  const PhoneDigitsFormatter(),
                  LengthLimitingTextInputFormatter(20),
                ],
                textAlign: TextAlign.right,
                style: TextStyle(color: Midnight.ink, fontSize: 15),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: TextStyle(color: Midnight.muted, fontSize: 13.5),
                  filled: true,
                  fillColor: Midnight.glass,
                  prefixIcon: _CountryChip(
                    entry: dialCodeEntry(_dialCode),
                    onPick: _pickKey,
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 0,
                    minHeight: 0,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 20.5,
                  ),
                  errorStyle: TextStyle(color: Midnight.danger, fontSize: 11.5),
                  border: _authBorder(Midnight.line),
                  enabledBorder: _authBorder(Midnight.line),
                  focusedBorder: _authBorder(Midnight.accent),
                  errorBorder: _authBorder(Midnight.danger),
                  focusedErrorBorder: _authBorder(Midnight.danger),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return GlassField(
      roomy: true,
      fieldKey: const Key('auth.identifier'),
      label: label,
      hint: hint,
      icon: icon,
      controller: widget.controller,
      keyboardType: keyboard,
      validator: (value) => AuthIdentifierField.validate(mode, value),
    );
  }
}

/// The country's mark: the emoji flag where the platform draws one, and a
/// small ISO badge in a browser, where emoji flags render as nothing at all.
Widget _dialFlag(DialCode entry, {double size = 16, double? height}) {
  if (!kIsWeb) {
    // Size and line height are the caller's, and they stay exactly what the
    // chip and the list drew before: the goldens are drawn with the emoji
    // the platform really renders, so a stray height moves pixels.
    return Text(
      entry.flag,
      style: TextStyle(fontSize: size, height: height),
    );
  }
  return DialFlagBadge(entry: entry);
}

/// The ISO badge a browser gets instead of an emoji flag. Public so a test
/// can prove it without pretending to be the web.
class DialFlagBadge extends StatelessWidget {
  const DialFlagBadge({super.key, required this.entry});

  final DialCode entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('auth.dialFlagBadge'),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: Midnight.glass2,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Midnight.line),
      ),
      child: Text(
        entry.iso,
        textDirection: TextDirection.ltr,
        style: TextStyle(
          color: Midnight.ink,
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          height: 1.2,
        ),
      ),
    );
  }
}

/// The country key at the start of a phone field: flag, key and a chevron,
/// in one box the height of the field. Tapping it opens the list.
class _CountryChip extends StatelessWidget {
  const _CountryChip({required this.entry, required this.onPick});

  final DialCode entry;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 6, end: 10),
      child: InkWell(
        key: const Key('auth.dialCode'),
        borderRadius: BorderRadius.circular(8),
        onTap: () async {
          final picked = await showModalBottomSheet<String>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Midnight.bg,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
            ),
            builder: (_) => _CountrySheet(selected: entry.code),
          );
          if (picked != null && picked != entry.code) onPick(picked);
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _dialFlag(entry, height: 1.1),
            const SizedBox(width: 6),
            Text(
              entry.code,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                color: Midnight.ink,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 2),
            Icon(Icons.expand_more, size: 18, color: Midnight.muted),
            Container(
              width: 1,
              height: 22,
              margin: const EdgeInsetsDirectional.only(start: 10),
              color: Midnight.line,
            ),
          ],
        ),
      ),
    );
  }
}

/// The country list: a search field, the Arabic name, the key, and a tick on
/// the one in use. Egypt is at the top, so the common case is one tap.
class _CountrySheet extends StatefulWidget {
  const _CountrySheet({required this.selected});

  final String selected;

  @override
  State<_CountrySheet> createState() => _CountrySheetState();
}

class _CountrySheetState extends State<_CountrySheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim();
    final shown = q.isEmpty
        ? dialCodes
        : [
            for (final d in dialCodes)
              // The search reads both names, so a customer typing either
              // language finds the country.
              if (d.name.contains(q) ||
                  d.english.toLowerCase().contains(q.toLowerCase()) ||
                  d.code.replaceAll('+', '').contains(q.replaceAll('+', '')) ||
                  d.iso.toLowerCase() == q.toLowerCase())
                d,
          ];
    return Directionality(
      textDirection: AppMoney.language.isArabic
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.72,
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 10, bottom: 12),
                decoration: BoxDecoration(
                  color: Midnight.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                child: Row(
                  children: [
                    Text(
                      AuthStrings.forAppLanguage.countryCode,
                      style: TextStyle(
                        color: Midnight.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      AuthStrings.forAppLanguage.countries(
                        '${dialCodes.length}',
                      ),
                      style: TextStyle(color: Midnight.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                child: TextField(
                  key: const Key('auth.countrySearch'),
                  autofocus: false,
                  onChanged: (v) => setState(() => _query = v),
                  style: TextStyle(color: Midnight.ink, fontSize: 14),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: AuthStrings.forAppLanguage.countrySearchHint,
                    hintStyle: TextStyle(color: Midnight.muted, fontSize: 13),
                    prefixIcon: Icon(
                      Icons.search,
                      size: 18,
                      color: Midnight.muted,
                    ),
                    filled: true,
                    fillColor: Midnight.glass,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Midnight.line),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Midnight.line),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Midnight.accent),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: shown.isEmpty
                    ? Center(
                        child: Text(
                          AuthStrings.forAppLanguage.noCountry,
                          style: TextStyle(color: Midnight.muted, fontSize: 13),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 20),
                        itemCount: shown.length,
                        itemBuilder: (_, i) {
                          final d = shown[i];
                          final on =
                              d.code == widget.selected &&
                              d.iso == dialCodeEntry(widget.selected).iso;
                          return InkWell(
                            key: Key('auth.country.${d.iso}'),
                            onTap: () => Navigator.of(context).pop(d.code),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  _dialFlag(d, size: 20),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      d.label,
                                      style: TextStyle(
                                        color: Midnight.ink,
                                        fontSize: 14,
                                        fontWeight: on
                                            ? FontWeight.w800
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    d.code,
                                    textDirection: TextDirection.ltr,
                                    style: TextStyle(
                                      color: on
                                          ? Midnight.accent
                                          : Midnight.muted,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  SizedBox(
                                    width: 20,
                                    child: on
                                        ? Icon(
                                            Icons.check_circle,
                                            size: 18,
                                            color: Midnight.accent,
                                          )
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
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
    this.labelText,
    this.validator,
  });

  final Key fieldKey;
  final TextEditingController controller;

  /// Null reads the app's own language.
  final String? labelText;
  final String? Function(String?)? validator;

  static String? validatePassword(String? value) {
    final s = AuthStrings.forAppLanguage;
    if ((value ?? '').isEmpty) return s.passwordRequired;
    if ((value ?? '').length < 8) return s.atLeast8;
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
      label: widget.labelText ?? AuthStrings.forAppLanguage.passwordLabel,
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
        OrDivider(AuthStrings.forAppLanguage.orContinueWith),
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
