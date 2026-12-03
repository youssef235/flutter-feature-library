import 'package:material_ui/material_ui.dart';

/// Shared shell of the builder platform's auth pages (sign-in and register),
/// built to the owner's approved mockup: a light split screen. One side shows
/// a static, designed screen of the platform itself inside a phone frame (a
/// picture of the product, not a running app: nothing is tappable and nothing
/// loads) with honest product-fact chips under it; the other carries the form card with
/// the logo, an Arabic/English toggle, a Google button (provider wiring is a
/// backend milestone, so it answers honestly for now), and the email form.
///
/// The toggle switches the copy of these two pages only; the rest of the
/// platform is Arabic-first and has no English strings yet.
abstract final class AuthPalette {
  static const Color blue = Color(0xFF2F6BEF);
  static const Color blueDeep = Color(0xFF1D4ED8);
  static const Color ink = Color(0xFF101828);
  static const Color body = Color(0xFF667085);
  static const Color panel = Color(0xFFF2F3F6);
  static const Color field = Color(0xFFF6F7F9);
  static const Color line = Color(0xFFE4E7EC);
  static const String font = 'Cairo';
}

/// Session-scoped language of the platform auth pages. False = Arabic.
final ValueNotifier<bool> platformAuthEnglish = ValueNotifier<bool>(false);

/// Bilingual copy of the auth pages. `ar` is the default.
class AuthCopy {
  const AuthCopy(this.arabic);

  final bool arabic;

  String _s(String ar, String en) => arabic ? ar : en;

  String get greetingLogin => _s('أهلًا بعودتك', 'Welcome back');
  String get greetingRegister => _s('أهلًا بك في بَنّاء', 'Welcome to Banna');
  String get titleLogin => _s('تسجيل الدخول', 'Sign in');
  String get titleRegister => _s('إنشاء حساب', 'Create your account');
  String get subtitleLogin =>
      _s('كمّل بناء تطبيقاتك من حيث توقفت.', 'Pick up your apps where you left off.');
  String get subtitleRegister => _s(
        'دقيقة واحدة وتبدأ تبني أول تطبيق — بدون بطاقة ائتمان.',
        'One minute and you start building your first app — no credit card.',
      );
  String get google => _s('المتابعة بحساب Google', 'Continue with Google');
  String get orEmail => _s('أو بالبريد الإلكتروني', 'or with your email');
  String get email => _s('البريد الإلكتروني', 'Email');
  String get password => _s('كلمة المرور', 'Password');
  String get name => _s('الاسم', 'Name');
  String get forgot => _s('نسيت كلمة المرور؟', 'Forgot password?');
  String get submitLogin => _s('دخول', 'Sign in');
  String get submitRegister => _s('إنشاء الحساب', 'Create account');
  String get toRegister => _s('ليس لديك حساب؟ إنشاء حساب', 'No account yet? Create one');
  String get toLogin =>
      _s('لديك حساب بالفعل؟ تسجيل الدخول', 'Already have an account? Sign in');
  String get googleSoon => _s(
        'الدخول بحساب Google قريبًا — سجّل ببريدك الإلكتروني دلوقتي.',
        'Google sign-in is coming soon — use your email for now.',
      );
  String get forgotSoon => _s(
        'استعادة كلمة المرور قريبًا — لو نسيتها، أنشئ حسابًا جديدًا ببريد آخر.',
        'Password recovery is coming soon.',
      );
  String get emailRequired => _s('اكتب بريدك الإلكتروني.', 'Enter your email.');
  String get emailInvalid => _s('البريد ده شكله غلط.', 'That email looks wrong.');
  String get passwordRequired => _s('اكتب كلمة المرور.', 'Enter your password.');
  String get passwordShort => _s('٨ حروف على الأقل.', 'At least 8 characters.');
  String get nameRequired => _s('الاسم مطلوب.', 'Name is required.');

  /// Real product facts, shown as chips under the live preview.
  List<String> get chips => arabic
      ? const ['بدون برمجة', 'معاينة حية فورية', 'تحميل APK و AAB', 'تصدير كود Flutter']
      : const ['No code', 'Instant live preview', 'APK & AAB download', 'Flutter code export'];
}

/// The split-screen scaffold: preview panel + form pane + language toggle.
class PlatformAuthShell extends StatelessWidget {
  const PlatformAuthShell({super.key, required this.formBuilder});

  /// Builds the form column for the current language.
  final Widget Function(BuildContext context, AuthCopy copy) formBuilder;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: platformAuthEnglish,
      builder: (context, english, _) {
        final copy = AuthCopy(!english);
        return Directionality(
          textDirection: english ? TextDirection.ltr : TextDirection.rtl,
          child: Theme(
            data: ThemeData(
              useMaterial3: true,
              fontFamily: AuthPalette.font,
              colorScheme: const ColorScheme.light(primary: AuthPalette.blue),
            ),
            child: Scaffold(
              backgroundColor: Colors.white,
              body: SafeArea(
                child: LayoutBuilder(
                  builder: (context, viewport) {
                    final wide = viewport.maxWidth >= 980;
                    final form = _FormPane(copy: copy, formBuilder: formBuilder);
                    if (!wide) return form;
                    // RTL (Arabic) puts the first child at the right, so the
                    // form sits on the right and the preview on the left, as
                    // in the mockup.
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 10, child: form),
                        Expanded(flex: 11, child: _PreviewPanel(copy: copy)),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FormPane extends StatelessWidget {
  const _FormPane({required this.copy, required this.formBuilder});

  final AuthCopy copy;
  final Widget Function(BuildContext context, AuthCopy copy) formBuilder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, viewport) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: viewport.maxHeight - 40),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [_BrandMark(), _LanguagePill()],
                  ),
                  const SizedBox(height: 36),
                  formBuilder(context, copy),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.widgets_rounded, color: AuthPalette.blue, size: 26),
        SizedBox(width: 8),
        Text(
          'منصة بَنّاء',
          style: TextStyle(
            color: AuthPalette.blue,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _LanguagePill extends StatelessWidget {
  const _LanguagePill();

  @override
  Widget build(BuildContext context) {
    final english = platformAuthEnglish.value;
    Widget seg(String label, bool active, bool pickEnglish) {
      return GestureDetector(
        onTap: () => platformAuthEnglish.value = pickEnglish,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: active ? AuthPalette.blue : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : AuthPalette.body,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AuthPalette.panel,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AuthPalette.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [seg('العربية', !english, false), seg('EN', english, true)],
      ),
    );
  }
}

class _PreviewPanel extends StatelessWidget {
  const _PreviewPanel({required this.copy});

  final AuthCopy copy;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AuthPalette.panel,
      child: Stack(
        children: [
          Positioned.fill(
            child: Transform.rotate(
              angle: -0.1745,
              child: const Padding(
                padding: EdgeInsets.only(bottom: 56),
                child: AuthStaticPreview(),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 22,
            child: Center(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final fact in copy.chips) _FactChip(label: fact),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The picture on the auth pages: a designed screen of the platform inside a
/// phone frame. It is a picture, not a running app - nothing here is tappable,
/// nothing loads, and it shows no customer's data or name.
class AuthStaticPreview extends StatelessWidget {
  const AuthStaticPreview({super.key});

  static const Key previewKey = Key('auth_static_preview');

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Center(
          child: Container(
            key: previewKey,
            constraints: const BoxConstraints(maxWidth: 320, maxHeight: 560),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(34),
              border: Border.all(color: AuthPalette.line, width: 6),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1A101828),
                  blurRadius: 40,
                  offset: Offset(0, 18),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _StaticNotch(),
                _StaticAppBar(),
                Expanded(child: _StaticBody()),
                _StaticNavBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StaticNotch extends StatelessWidget {
  const _StaticNotch();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 26,
      alignment: Alignment.center,
      child: Container(
        width: 92,
        height: 8,
        decoration: BoxDecoration(
          color: AuthPalette.panel,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }
}

class _StaticAppBar extends StatelessWidget {
  const _StaticAppBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AuthPalette.blue,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'ب',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'بَنّاء',
              style: TextStyle(
                color: AuthPalette.ink,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: AuthPalette.panel,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

class _StaticBody extends StatelessWidget {
  const _StaticBody();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AuthPalette.blue, AuthPalette.blueDeep],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تطبيقك من مكوّنات جاهزة',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'اختار، راجع، وانشر',
                  style: TextStyle(color: Color(0xCCFFFFFF), fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Row(
            children: [
              Expanded(child: _StaticTile()),
              SizedBox(width: 10),
              Expanded(child: _StaticTile()),
              SizedBox(width: 10),
              Expanded(child: _StaticTile()),
            ],
          ),
          const SizedBox(height: 16),
          const _StaticLine(width: 110, height: 10),
          const SizedBox(height: 10),
          const _StaticRow(),
          const SizedBox(height: 8),
          const _StaticRow(),
          const SizedBox(height: 8),
          const _StaticRow(),
        ],
      ),
    );
  }
}

class _StaticTile extends StatelessWidget {
  const _StaticTile();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: AuthPalette.field,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AuthPalette.line),
      ),
      child: Center(
        child: Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: AuthPalette.line,
            borderRadius: BorderRadius.circular(7),
          ),
        ),
      ),
    );
  }
}

class _StaticRow extends StatelessWidget {
  const _StaticRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AuthPalette.field,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: AuthPalette.line),
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StaticLine(width: 120, height: 9),
              SizedBox(height: 6),
              _StaticLine(width: 70, height: 8),
            ],
          ),
        ),
      ],
    );
  }
}

class _StaticLine extends StatelessWidget {
  const _StaticLine({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AuthPalette.line,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}

class _StaticNavBar extends StatelessWidget {
  const _StaticNavBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 22),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AuthPalette.line)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < 4; i++)
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: i == 0 ? AuthPalette.blue : AuthPalette.line,
                borderRadius: BorderRadius.circular(7),
              ),
            ),
        ],
      ),
    );
  }
}

class _FactChip extends StatelessWidget {
  const _FactChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AuthPalette.line),
        boxShadow: const [
          BoxShadow(color: Color(0x0A000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, color: AuthPalette.blue, size: 15),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AuthPalette.ink,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared field decoration for the auth pages.
InputDecoration authFieldDecoration(String label, {Widget? suffix}) =>
    InputDecoration(
      labelText: label,
      suffixIcon: suffix,
      filled: true,
      fillColor: AuthPalette.field,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AuthPalette.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AuthPalette.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AuthPalette.blue, width: 1.6),
      ),
    );

/// The outlined Google button. The provider itself is not wired yet (backend
/// milestone), so it says so honestly instead of pretending.
class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({super.key, required this.copy});

  final AuthCopy copy;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(copy.googleSoon)));
      },
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        side: const BorderSide(color: AuthPalette.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'G',
            style: TextStyle(
              color: Color(0xFF4285F4),
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            copy.google,
            style: const TextStyle(
              color: AuthPalette.ink,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// The "or with your email" divider.
class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AuthPalette.line)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            label,
            style: const TextStyle(color: AuthPalette.body, fontSize: 12.5),
          ),
        ),
        const Expanded(child: Divider(color: AuthPalette.line)),
      ],
    );
  }
}

/// Greeting + title + subtitle block above the form.
class AuthHeading extends StatelessWidget {
  const AuthHeading({
    super.key,
    required this.greeting,
    required this.title,
    required this.subtitle,
  });

  final String greeting;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          greeting,
          style: const TextStyle(
            color: AuthPalette.blue,
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: const TextStyle(
            color: AuthPalette.ink,
            fontSize: 27,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(color: AuthPalette.body, fontSize: 13.5, height: 1.5),
        ),
      ],
    );
  }
}

/// Blue submit button shared by both pages. Keyed `auth.submit` like the
/// feature screens.
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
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
      style: FilledButton.styleFrom(
        backgroundColor: AuthPalette.blue,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AuthPalette.blue.withValues(alpha: 0.55),
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontFamily: AuthPalette.font,
          fontWeight: FontWeight.w800,
          fontSize: 15,
        ),
      ),
      child: submitting
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
            )
          : Text(label),
    );
  }
}

/// Red error box, keyed `auth.error` like the feature screens.
class AuthErrorBox extends StatelessWidget {
  const AuthErrorBox({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('auth.error'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        style: const TextStyle(color: Color(0xFFB3261E), fontSize: 13),
      ),
    );
  }
}
