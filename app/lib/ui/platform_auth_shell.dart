import 'package:material_ui/material_ui.dart';

import 'platform_auth_language.dart';

import '../auth/google_sign_in.dart';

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
///
/// Read from the page's own store, so a switch survives the reload it does
/// to redraw Google's button in the new language.
final ValueNotifier<bool> platformAuthEnglish = ValueNotifier<bool>(
  platformAuthLanguage.read(),
);

/// Bilingual copy of the auth pages. `ar` is the default.
class AuthCopy {
  const AuthCopy(this.arabic);

  final bool arabic;

  String _s(String ar, String en) => arabic ? ar : en;

  String get greetingLogin => _s('أهلًا بعودتك', 'Welcome back');
  String get greetingRegister => _s('أهلًا بك في بَنّاء', 'Welcome to Banna');
  String get titleLogin => _s('تسجيل الدخول', 'Sign in');
  String get titleRegister => _s('إنشاء حساب', 'Create your account');
  String get subtitleLogin => _s(
    'كمّل بناء تطبيقاتك من حيث توقفت.',
    'Pick up your apps where you left off.',
  );

  /// The one line a visitor sees when the page he asked for needs a session.
  /// 23 Dec 2026: a dashboard deep link with no session drew an empty page, so
  /// the sign-in page is what he gets, and it has to say why it is there.
  String get noticeSignInToOpen => _s(
    'سجّل الدخول الأول عشان تفتح الصفحة دي.',
    'Sign in first to open this page.',
  );

  /// The same, when he had a session and it ended under him.
  String get noticeSessionExpired => _s(
    'جلستك انتهت، سجّل الدخول تاني.',
    'Your session ended. Sign in again.',
  );
  String get subtitleRegister => _s(
    'دقيقة واحدة وتبدأ تبني أول تطبيق — بدون بطاقة ائتمان.',
    'One minute and you start building your first app — no credit card.',
  );
  String get google => _s('المتابعة بحساب Google', 'Continue with Google');

  /// The wording Google's own rendered button uses, for the button we draw on
  /// iOS (see [GoogleContinueButton]). The look has to be Google's, so the
  /// words are Google's too.
  String get googleContinueWith =>
      _s('المواصلة باستخدام Google', 'Continue with Google');
  String get orEmail => _s('أو بالبريد الإلكتروني', 'or with your email');
  String get orSeparator => _s('أو', 'or');
  String get email => _s('البريد الإلكتروني', 'Email');
  String get password => _s('كلمة المرور', 'Password');
  String get name => _s('الاسم', 'Name');
  String get forgot => _s('نسيت كلمة المرور؟', 'Forgot password?');
  String get submitLogin => _s('دخول', 'Sign in');
  String get submitRegister => _s('إنشاء الحساب', 'Create account');
  String get toRegister =>
      _s('ليس لديك حساب؟ إنشاء حساب', 'No account yet? Create one');
  String get toLogin =>
      _s('لديك حساب بالفعل؟ تسجيل الدخول', 'Already have an account? Sign in');
  String get googleSoon => _s(
    'الدخول بحساب Google قريبًا — سجّل ببريدك الإلكتروني دلوقتي.',
    'Google sign-in is coming soon — use your email for now.',
  );
  String get googleNotConfigured => _s(
    'الدخول بحساب Google غير مضبوط في هذا البناء بعد.',
    'Google sign-in is not configured in this build yet.',
  );
  String get googleUnauthorizedOrigin => _s(
    'عنوان الصفحة غير مسجّل في Authorized JavaScript origins عند Google. أبلغنا بالمشكلة.',
    'This page origin is not listed in Authorized JavaScript origins at Google. Please report it.',
  );
  String get googleDismissed => _s(
    'أُغلق اختيار الحساب قبل اختيار حساب Google.',
    'The account chooser was closed before an account was picked.',
  );
  String get googleNetwork => _s(
    'تعذّر الوصول إلى Google. تحقّق من الشبكة وجرّب تاني.',
    'Google could not be reached. Check your connection and try again.',
  );

  String get googleWorking => _s('بندخل…', 'Signing you in…');
  String get googleRetry => _s('جرّب تاني', 'Try again');
  String get googleTimeout => _s(
    'خد وقت أطول من المتوقع. جرّب تاني.',
    'This is taking longer than it should. Try again.',
  );
  String get googleButtonUnavailable => _s(
    "تعذّر تحميل زر Google. حدّث الصفحة، ولو تكرر ابعتلنا التفاصيل اللي تحت.",
    "Google's button could not be loaded. Reload the page; if it repeats, send us the details below.",
  );

  /// The truth about a failed Google sign-in, including Firebase's own code
  /// when the reason is not one we can name.
  String googleFailure(GoogleSignInFailure failure) =>
      switch (failure.problem) {
        GoogleSignInProblem.notConfigured => googleNotConfigured,
        GoogleSignInProblem.unauthorizedOrigin => googleUnauthorizedOrigin,
        GoogleSignInProblem.dismissed => googleDismissed,
        GoogleSignInProblem.network => googleNetwork,
        GoogleSignInProblem.timeout => googleTimeout,
        GoogleSignInProblem.unknown when failure.code == 'client/init' =>
          googleButtonUnavailable,
        GoogleSignInProblem.unknown => _s(
          'تعذّر الدخول بحساب Google (${failure.code}).',
          'Google sign-in failed (${failure.code}).',
        ),
      };

  /// The whole truth, for a report: what we can name, plus Firebase's own code
  /// and message when it sent one.
  String googleFailureDetail(GoogleSignInFailure failure) {
    final parts = [googleFailure(failure)];
    if (failure.code.isNotEmpty) parts.add('(${failure.code})');
    if (failure.detail.isNotEmpty) parts.add(failure.detail);
    return parts.join(' ');
  }

  String get googleFailed => _s(
    'تعذّر الدخول بحساب Google. جرّب تاني.',
    'Google sign-in did not work. Try again.',
  );
  String get forgotSoon => _s(
    'استعادة كلمة المرور قريبًا — لو نسيتها، أنشئ حسابًا جديدًا ببريد آخر.',
    'Password recovery is coming soon.',
  );
  String get emailRequired => _s('اكتب بريدك الإلكتروني.', 'Enter your email.');
  String get emailInvalid =>
      _s('البريد ده شكله غلط.', 'That email looks wrong.');
  String get passwordRequired =>
      _s('اكتب كلمة المرور.', 'Enter your password.');
  String get passwordShort => _s('٨ حروف على الأقل.', 'At least 8 characters.');
  String get nameRequired => _s('الاسم مطلوب.', 'Name is required.');

  /// Real product facts, shown as chips under the live preview.
  List<String> get chips => arabic
      ? const [
          'بدون برمجة',
          'معاينة حية فورية',
          'تحميل APK و AAB',
          'تصدير كود Flutter',
        ]
      : const [
          'No code',
          'Instant live preview',
          'APK & AAB download',
          'Flutter code export',
        ];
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
        // Google's button follows the document's language, so the page says
        // which one it is in before that button is drawn.
        platformAuthLanguage.apply(english);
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
                    final form = _FormPane(
                      copy: copy,
                      formBuilder: formBuilder,
                    );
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/brand/monogram.png',
          width: 26,
          height: 26,
          filterQuality: FilterQuality.high,
        ),
        const SizedBox(width: 8),
        const Text(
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
        onTap: () {
          if (platformAuthEnglish.value == pickEnglish) return;
          platformAuthEnglish.value = pickEnglish;
          platformAuthLanguage.write(pickEnglish);
          platformAuthLanguage.apply(pickEnglish);
          // Google's button keeps the drawing it made, so the page is drawn
          // again in the language just picked.
          platformAuthLanguage.reload();
        },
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
      color: const Color(0xFFE9EEF5),
      child: Stack(
        children: [
          const Positioned.fill(child: _DotPattern()),
          const Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(top: 14, bottom: 100),
              child: AuthStaticPreview(),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 28,
            child: Center(
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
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

/// A soft dotted grid behind the phone.
class _DotPattern extends StatelessWidget {
  const _DotPattern();

  @override
  Widget build(BuildContext context) =>
      const IgnorePointer(child: CustomPaint(painter: _DotPainter()));
}

class _DotPainter extends CustomPainter {
  const _DotPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFC9D2E0);
    final w = size.width * 0.78;
    final h = size.height * 0.62;
    final left = (size.width - w) / 2;
    final top = (size.height - 120 - h) / 2 + 10;
    for (double y = top; y < top + h; y += 22) {
      for (double x = left; x < left + w; x += 22) {
        canvas.drawCircle(Offset(x, y), 1.4, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotPainter old) => false;
}

/// The picture on the auth pages: ONE finished image of a phone (metal body,
/// dynamic island, side buttons, thickness, soft shadow) with the platform
/// screen on it, drawn in a single perspective so frame and screen are one
/// object. It is a picture, not a running app: nothing here is tappable,
/// nothing loads, and it shows no customer's data or name.
class AuthStaticPreview extends StatelessWidget {
  const AuthStaticPreview({super.key});

  static const Key previewKey = Key('auth_static_preview');
  static const String imageAsset = 'assets/auth_preview/phone_gemini.webp';

  /// Width / height of the picture (664 x 1280), so it is never cropped.
  static const double imageRatio = 664 / 1280;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, c) {
            final h = (c.maxHeight.isFinite ? c.maxHeight : 620.0).clamp(
              300.0,
              640.0,
            );
            return Center(
              child: SizedBox(
                key: previewKey,
                height: h,
                width: h * imageRatio,
                child: Image.asset(
                  imageAsset,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                  gaplessPlayback: true,
                ),
              ),
            );
          },
        ),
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
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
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

/// The outlined Google button for platforms where Google lets our own button
/// start sign-in: as wide as the sign-in button, soft corners, the logo on the
/// left and the label centred. The web draws Google's own button instead (see
/// [GoogleSignInPort.sdkButton]), because Google Identity Services only hands
/// out its ID tokens through a button it renders itself.
///
/// [onPressed] is the page's Google sign-in; without one the button says so
/// honestly instead of pretending, which is what a build without the client id
/// shows.
/// Google's own button, drawn by us.
///
/// On iOS Safari Google's rendered button opens a popup that never comes back,
/// so that button navigates the whole page instead — and it has to keep looking
/// exactly like Google's: 40px tall, 20px radius, #DADCE0 border, the
/// four-colour G on the left, the label centred, 14/w500 in #3C4043. Anything
/// else is a visible change to a screen he approved.
class GoogleContinueButton extends StatelessWidget {
  const GoogleContinueButton({
    super.key,
    required this.copy,
    this.onPressed,
    this.busy = false,
    this.width,
  });

  final AuthCopy copy;
  final VoidCallback? onPressed;
  final bool busy;
  final double? width;

  static const Color _ink = Color(0xFF3C4043);
  static const Color _border = Color(0xFFDADCE0);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      width: width ?? double.infinity,
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: _border),
        ),
        child: InkWell(
          key: const Key('auth.social.google.redirect'),
          onTap: busy ? null : onPressed,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (busy)
                Text(
                  copy.googleWorking,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                )
              else
                Text(
                  copy.googleContinueWith,
                  textAlign: TextAlign.center,
                  // Google's own button lays this line out right-to-left, so
                  // «Google» ends up at the left edge. Without this the Latin
                  // word leads and the line reads backwards.
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.25,
                  ),
                ),
              // Left, not start: Google draws its G on the left in every
              // locale, including Arabic, and the button has to look like
              // Google's.
              Positioned(
                left: 12,
                child: Image.asset(
                  'assets/brand/google_g.png',
                  width: 18,
                  height: 18,
                  filterQuality: FilterQuality.high,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({
    super.key,
    required this.copy,
    this.onPressed,
    this.busy = false,
  });

  final AuthCopy copy;
  final VoidCallback? onPressed;

  /// True from the press until the chooser returns and the session completes:
  /// the button says what is happening instead of looking dead.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      key: const Key('auth.social.google.platform'),
      onPressed: busy
          ? null
          : onPressed ??
                () {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(copy.googleSoon)));
                },
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        backgroundColor: Colors.white,
        side: const BorderSide(color: AuthPalette.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (busy)
            Row(
              key: const Key('auth.social.google.busy'),
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 10),
                Text(
                  copy.googleWorking,
                  style: const TextStyle(
                    color: AuthPalette.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            )
          else
            Text(
              copy.google,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AuthPalette.ink,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          if (!busy) const PositionedDirectional(start: 0, child: GoogleMark()),
        ],
      ),
    );
  }
}

/// The Google "G", as the button draws it beside the label.
class GoogleMark extends StatelessWidget {
  const GoogleMark({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text(
      'G',
      style: TextStyle(
        color: Color(0xFF4285F4),
        fontSize: 18,
        fontWeight: FontWeight.w900,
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
          style: const TextStyle(
            color: AuthPalette.body,
            fontSize: 13.5,
            height: 1.5,
          ),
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
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: Colors.white,
              ),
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
