import 'package:material_ui/material_ui.dart';

/// Per-template tint of the midnight-glass design system (design/README,
/// assets/mobile.css). Switching the tint never changes structure.
final class MidnightTint {
  const MidnightTint({
    required this.acc,
    required this.acc2,
    required this.ink,
    required this.glow,
    this.glow2 = const Color(0xFF3A2273),
    this.bg = const Color(0xFF121110),
    this.large = false,
  });

  /// Platform (web) tint: teal to violet, as in design/platform.
  static const platformBase = MidnightTint(
    acc: Color(0xFF2DD4BF),
    acc2: Color(0xFF8B5CF6),
    ink: Color(0xFF06121A),
    glow: Color(0xFF0E7C72),
    glow2: Color(0xFF4C2A9E),
    bg: Color(0xFF070B16),
    large: true,
  );

  final Color glow2;
  final Color bg;

  /// Large ambient glows (desktop web screens).
  final bool large;

  /// Restaurant / shared-core reference tint (amber).
  static const amberBase = MidnightTint(
    acc: Color(0xFFFBBF24),
    acc2: Color(0xFFF97316),
    ink: Color(0xFF2A1300),
    glow: Color(0xFF7C4A10),
  );

  /// Bookings tint (sky).
  static const skyBase = MidnightTint(
    acc: Color(0xFF38BDF8),
    acc2: Color(0xFF0EA5E9),
    ink: Color(0xFF082F49),
    glow: Color(0xFF075985),
  );

  /// Store tint (violet), design/store.
  static const violetBase = MidnightTint(
    acc: Color(0xFFA78BFA),
    acc2: Color(0xFF8B5CF6),
    ink: Color(0xFF1E1040),
    glow: Color(0xFF5B34B8),
    glow2: Color(0xFF3A2273),
  );

  static MidnightTint get platform => platformBase.themed();
  static MidnightTint get amber => amberBase.themed();
  static MidnightTint get sky => skyBase.themed();
  static MidnightTint get violet => violetBase.themed();

  final Color acc;
  final Color acc2;
  final Color ink;
  final Color glow;

  /// This tint with the app's own colors applied (see [MidnightThemeConfig]).
  /// Unchanged when the app has not picked colors.
  MidnightTint themed() {
    final p = MidnightThemeConfig.primary;
    final s = MidnightThemeConfig.secondary;
    final light = MidnightThemeConfig.light;
    final bgOverride = MidnightThemeConfig.background;
    if (p == null && s == null && !light && bgOverride == null) return this;
    final a = p ?? acc;
    final b = s ?? (p ?? acc2);
    Color deep(Color c) => HSLColor.fromColor(c)
        .withLightness(
          (HSLColor.fromColor(c).lightness * .55).clamp(0.12, 0.45),
        )
        .toColor();
    return MidnightTint(
      acc: a,
      acc2: b,
      ink: a.computeLuminance() > .45
          ? const Color(0xFF111827)
          : const Color(0xFFFFFFFF),
      glow: deep(a),
      glow2: deep(b),
      bg: bgOverride ?? (light ? const Color(0xFFF6F2EA) : bg),
      large: large,
    );
  }

  LinearGradient get gradient => LinearGradient(
    begin: large ? Alignment.centerLeft : Alignment.topLeft,
    end: large ? Alignment.centerRight : Alignment.bottomRight,
    colors: [acc, acc2],
  );
  Color get soft => acc.withValues(alpha: .14);
}

/// Per-app color choices (`settings.theme.primaryColor` / `secondaryColor`).
/// Set once before the app or a preview builds; every feature reads its tint
/// through [MidnightTint], so one call re-colors all components.
abstract final class MidnightThemeConfig {
  /// Generated apps default to a light, neutral look; the platform stays dark.
  static bool light = false;
  static Color? primary;
  static Color? secondary;

  /// A card surface the owner picked, else the mode's own glass surface.
  static Color? card;

  /// A background the owner picked, else the mode's own background.
  static Color? background;

  /// Parses `#RRGGBB` (or `RRGGBB`). Returns null when invalid.
  static Color? parseHex(String? hex) {
    if (hex == null) return null;
    final h = hex.trim().replaceFirst('#', '');
    if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(h)) return null;
    return Color(0xFF000000 | int.parse(h, radix: 16));
  }

  /// Applies a theme config map such as `{primaryColor: '#0D9488', ...}`.
  static void apply(Map<String, dynamic>? theme) {
    primary = parseHex(theme?['primaryColor'] as String?);
    secondary = parseHex(theme?['secondaryColor'] as String?);
    card = parseHex(theme?['cardColor'] as String?);
    background = parseHex(theme?['backgroundColor'] as String?);
  }

  static void reset() {
    light = false;
    primary = null;
    secondary = null;
    card = null;
    background = null;
  }
}

/// Midnight-glass color tokens.
/// The Atelier colour roles: warm editorial retail, one accent, hairlines
/// instead of cards. Values are the approved store-home token spec
/// (direction A, "أتيليه"), light and dark.
abstract final class Midnight {
  /// Text on always-dark media (maps, photo headers): same in both modes.
  static const Color onDark = Color(0xFFF4EFE4);
  static const Color onDarkMuted = Color(0xFFB4AB9C);

  static bool get _l => MidnightThemeConfig.light;

  /// Page canvas.
  static Color get bg =>
      MidnightThemeConfig.background ??
      (_l ? const Color(0xFFF6F2EA) : const Color(0xFF121110));

  /// Primary text.
  static Color get ink =>
      _l ? const Color(0xFF17150F) : const Color(0xFFF4EFE4);

  /// Secondary text.
  static Color get muted =>
      _l ? const Color(0xFF7C7365) : const Color(0xFF9C9385);

  /// One step stronger than [muted], still below [ink].
  static Color get label =>
      _l ? const Color(0xFF4A4437) : const Color(0xFFCFC7B8);

  /// 1px rules at 13% ink.
  static Color get line =>
      _l ? const Color(0x2117150F) : const Color(0x26F4EFE4);

  /// The single accent: active state, badge, primary action. The app's own
  /// colour when its owner picked one (see [MidnightThemeConfig]); the
  /// Atelier rust otherwise.
  static Color get accent =>
      MidnightThemeConfig.primary ??
      (_l ? const Color(0xFF8C3B23) : const Color(0xFFD3775A));

  /// Errors and destructive actions: a warm brick from the same family as the
  /// accent, not a system red from outside the palette.
  static Color get danger =>
      _l ? const Color(0xFF8E2F26) : const Color(0xFFE08D80);

  /// Presence and confirmation ("متاحة الآن"): a muted olive from the same
  /// warm family as the accent, not a system green from outside the palette.
  static Color get positive =>
      _l ? const Color(0xFF4A6B3F) : const Color(0xFF9DBE8A);

  /// Behind a photo that has not loaded yet.
  static Color get placeholder =>
      _l ? const Color(0xFFE7E0D4) : const Color(0xFF1D1B18);

  /// Bottom navigation: a 95% fill over the canvas, plus a 1px top rule.
  static Color get navSurface =>
      _l ? const Color(0xF2F6F2EA) : const Color(0xF2121110);

  /// A surface that has to sit above the page (sheets, dialogs, fields): the
  /// canvas one step off it. There are no cards in this language.
  static Color get glass =>
      MidnightThemeConfig.card ??
      (_l ? const Color(0xFFFDFBF6) : const Color(0xFF1A1917));

  static Color get glass2 =>
      _l ? const Color(0xFFEFE9DE) : const Color(0xFF232120);

  /// The hero scrim: 96% black at the bottom, where the type sits, fading to
  /// 4% at the top in five stops, so the photo stays readable over any shot.
  static List<Color> get heroScrim => const [
    Color(0x0A000000),
    Color(0x3D000000),
    Color(0x7A000000),
    Color(0xB8000000),
    Color(0xF5000000),
  ];

  static const String font = 'IBMPlexSansArabic';

  static ThemeData theme(MidnightTint tint) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: MidnightThemeConfig.light
          ? Brightness.light
          : Brightness.dark,
      fontFamily: font,
      scaffoldBackgroundColor: tint.bg,
      colorScheme: (MidnightThemeConfig.light
          ? ColorScheme.light(
              primary: tint.acc,
              secondary: tint.acc2,
              surface: Midnight.bg,
            )
          : ColorScheme.dark(
              primary: tint.acc,
              secondary: tint.acc2,
              surface: Midnight.bg,
            )),
    );
    return base;
  }
}

/// The Atelier type scale (mobile): the approved spec sizes, line heights,
/// weights and tracking, set in the two families it names.
abstract final class MidnightType {
  static const String displayFamily = 'Alexandria';
  static const String textFamily = 'IBMPlexSansArabic';

  /// Hero headline: 27 / 34, 700, -0.02em.
  static const TextStyle displayXl = TextStyle(
    fontFamily: displayFamily,
    fontSize: 27,
    height: 34 / 27,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.54,
  );

  /// The store's own name in the app bar: 24, 700, -0.02em.
  static const TextStyle brand = TextStyle(
    fontFamily: displayFamily,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.48,
  );

  /// Section heading: 14.5 / 22, 600, -0.01em.
  static const TextStyle section = TextStyle(
    fontFamily: textFamily,
    fontSize: 14.5,
    height: 22 / 14.5,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.145,
  );

  /// A product name or row title: 12.5 / 18, 600.
  static const TextStyle bodyStrong = TextStyle(
    fontFamily: textFamily,
    fontSize: 12.5,
    height: 18 / 12.5,
    fontWeight: FontWeight.w600,
  );

  /// Running text: 12 / 17, 500.
  static const TextStyle body = TextStyle(
    fontFamily: textFamily,
    fontSize: 12,
    height: 17 / 12,
    fontWeight: FontWeight.w500,
  );

  /// Inline links ("عرض الكل"): 11.5, 500.
  static const TextStyle link = TextStyle(
    fontFamily: textFamily,
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
  );

  /// Field and nav labels: 10 / 14, 400.
  static const TextStyle label = TextStyle(
    fontFamily: textFamily,
    fontSize: 10,
    height: 14 / 10,
    fontWeight: FontWeight.w400,
  );

  /// Kickers above a headline: 9.5 / 13, 500.
  ///
  /// No tracking: Arabic joins its letters, and a Latin brand name inside an
  /// Arabic line inherited the tracking and read as "P a y m o b".
  static const TextStyle micro = TextStyle(
    fontFamily: textFamily,
    fontSize: 9.5,
    height: 13 / 9.5,
    fontWeight: FontWeight.w500,
  );

  /// Prices and counters that must not jitter: tabular figures.
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];
}

/// The 4pt spacing scale, the screen gutter and the section gap.
abstract final class MidnightSpace {
  static const double x1 = 4;
  static const double x2 = 8;
  static const double x3 = 12;
  static const double x4 = 16;
  static const double x5 = 20;
  static const double x6 = 24;
  static const double x8 = 32;

  /// Screen gutter.
  static const double gutter = 20;

  /// Between two sections.
  static const double section = 20;
}

/// Radii. Images and badges are square; only swatches and the cart count are
/// circles.
abstract final class MidnightRadius {
  static const double image = 0;
  static const double badge = 0;
  static const double circle = 999;

  /// The hero scrim and the nav bar need no radius either.
  static const double none = 0;
}

/// There is no elevation in this language: depth comes from photography, the
/// hero scrim and 1px hairlines.
abstract final class MidnightElevation {
  static const double flat = 0;
  static const List<BoxShadow> none = <BoxShadow>[];
}

/// Motion: quick and quiet, never bouncy.
abstract final class MidnightMotion {
  /// Tap feedback: opacity .6 + scale .985.
  static const Duration press = Duration(milliseconds: 180);
  static const Curve pressCurve = Curves.easeOut;

  /// Nav and sheet transitions.
  static const Duration sheet = Duration(milliseconds: 260);
  static const Curve sheetCurve = Cubic(.2, .7, .2, 1);

  /// Hero slide: cross-fade plus a small parallax.
  static const Duration hero = Duration(milliseconds: 320);

  /// The cart badge ticks, nothing else moves.
  static const Duration addToCart = Duration(milliseconds: 240);
}

/// Component sizes from the same spec, so a screen and its test agree.
abstract final class MidnightSize {
  static const double appBar = 52;
  static const double hero = 252;
  static const double serviceStrip = 36;
  static const double categoryRow = 40;
  static const double railCard = 172;
  static const double railImage = 180;
  static const double navBar = 74;
  static const double safeArea = 34;
}

/// Full-screen canvas. The old gradient and glows are gone: the page is one
/// flat colour and the content carries it.
class MidnightScaffold extends StatelessWidget {
  const MidnightScaffold({
    super.key,
    required this.child,
    MidnightTint tint = MidnightTint.amberBase,
    this.bottom,
  }) : _tint = tint;

  final Widget child;
  final MidnightTint _tint;
  MidnightTint get tint => _tint.themed();

  /// Pinned below the body (CTA bars).
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Theme(
        data: Midnight.theme(tint),
        child: Scaffold(
          // Flat canvas: this language has no gradient, no glow and no
          // shadow. Depth comes from photography and hairlines.
          backgroundColor: Midnight.bg,
          body: SafeArea(
            child: Column(
              children: [
                Expanded(child: child),
                if (bottom != null) bottom!,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Frosted card (.m-card).
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.radius = 17,
    this.onTap,
    this.borderColor,
    this.color,
    this.gradient,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? borderColor;
  final Color? color;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? Midnight.glass) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? Midnight.line),
      ),
      child: child,
    );
    if (onTap == null) return box;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: box,
    );
  }
}

/// Primary gradient button (.m-btn.pri) or ghost button (.m-btn.ghost).
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    MidnightTint tint = MidnightTint.amberBase,
    this.ghost = false,
    this.loading = false,
    this.icon,
    this.roomy = false,
  }) : _tint = tint;

  /// Taller variant used by the web platform screens (design/platform).
  final bool roomy;

  final String label;
  final VoidCallback? onPressed;
  final MidnightTint _tint;
  MidnightTint get tint => _tint.themed();
  final bool ghost;
  final bool loading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final fg = ghost ? Midnight.ink : tint.ink;
    return Opacity(
      opacity: enabled || loading ? 1 : .5,
      child: GestureDetector(
        onTap: enabled ? onPressed : null,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: roomy ? 18 : 15),
          decoration: BoxDecoration(
            gradient: ghost ? null : tint.gradient,
            color: ghost ? Midnight.glass2 : null,
            borderRadius: BorderRadius.circular(15),
            border: ghost ? Border.all(color: Midnight.line) : null,
            boxShadow: ghost
                ? null
                : [
                    BoxShadow(
                      color: tint.acc2.withValues(alpha: .35),
                      blurRadius: 26,
                      offset: const Offset(0, 8),
                    ),
                  ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (loading)
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                )
              else ...[
                if (icon != null) ...[
                  Icon(icon, size: 18, color: fg),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: fg,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The Atelier primary action: a flat accent block, square, the label in the
/// canvas colour - the same shape as the cart's checkout button. One per
/// screen; [GhostButton] is the secondary action beside it.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.height = 48,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) => _AtelierButton(
    label: label,
    onPressed: onPressed,
    loading: loading,
    icon: icon,
    height: height,
    filled: true,
  );
}

/// The secondary action: the same block, a hairline frame instead of the
/// accent fill.
class GhostButton extends StatelessWidget {
  const GhostButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.height = 48,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) => _AtelierButton(
    label: label,
    onPressed: onPressed,
    loading: loading,
    icon: icon,
    height: height,
    filled: false,
  );
}

class _AtelierButton extends StatelessWidget {
  const _AtelierButton({
    required this.label,
    required this.onPressed,
    required this.loading,
    required this.icon,
    required this.height,
    required this.filled,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final double height;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final fg = filled ? Midnight.bg : Midnight.ink;
    return Opacity(
      opacity: enabled || loading ? 1 : .45,
      child: Material(
        color: filled ? Midnight.accent : Colors.transparent,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          child: Container(
            width: double.infinity,
            height: height,
            decoration: filled
                ? null
                : BoxDecoration(border: Border.all(color: Midnight.line)),
            child: Center(
              child: loading
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: fg,
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (icon != null) ...[
                            Icon(icon, size: 18, color: fg),
                            const SizedBox(width: 8),
                          ],
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                label,
                                maxLines: 1,
                                style: MidnightType.section.copyWith(
                                  color: fg,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Labeled glass input (.m-field).
class GlassField extends StatelessWidget {
  const GlassField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.icon,
    this.obscure = false,
    this.keyboardType,
    this.validator,
    this.fieldKey,
    this.trailing,
    this.prefixText,
    this.roomy = false,
  });

  /// Taller variant used by the web platform screens (design/platform).
  final bool roomy;

  final String label;
  final TextEditingController controller;
  final String? hint;
  final IconData? icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final Key? fieldKey;
  final Widget? trailing;
  final String? prefixText;

  @override
  Widget build(BuildContext context) {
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
          TextFormField(
            key: fieldKey,
            controller: controller,
            obscureText: obscure,
            keyboardType: keyboardType,
            validator: validator,
            style: TextStyle(color: Midnight.ink, fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Midnight.muted, fontSize: 13.5),
              filled: true,
              fillColor: Midnight.glass,
              prefixText: prefixText,
              prefixIcon: icon == null
                  ? null
                  : Icon(icon, size: 18, color: Midnight.muted),
              suffixIcon: trailing,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: roomy ? 20.5 : 15,
              ),
              errorStyle: TextStyle(color: Midnight.danger, fontSize: 11.5),
              border: _border(Midnight.line),
              enabledBorder: _border(Midnight.line),
              focusedBorder: _border(Midnight.accent),
              errorBorder: _border(Midnight.danger),
              focusedErrorBorder: _border(Midnight.danger),
            ),
          ),
        ],
      ),
    );
  }

  static OutlineInputBorder _border(Color c) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(2),
    borderSide: BorderSide(color: c),
  );
}

/// Back button box + title row (.m-appbar).
class MidnightAppBar extends StatelessWidget {
  const MidnightAppBar({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
  });

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Row(
        children: [
          if (onBack != null || Navigator.of(context).canPop()) ...[
            GestureDetector(
              onTap: onBack ?? () => Navigator.of(context).maybePop(),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  border: Border.all(color: Midnight.line),
                ),
                child: Icon(Icons.chevron_right, size: 18, color: Midnight.ink),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: Midnight.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Section header: bold title with an optional accent "الكل" link.
class SectionHeader extends StatelessWidget {
  const SectionHeader(
    this.title, {
    super.key,
    this.action,
    this.onAction,
    MidnightTint tint = MidnightTint.amberBase,
  }) : _tint = tint;

  final String title;
  final String? action;
  final VoidCallback? onAction;
  final MidnightTint _tint;
  MidnightTint get tint => _tint.themed();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: Midnight.ink,
              fontSize: 15.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              action!,
              style: TextStyle(
                color: tint.acc,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
      ],
    ),
  );
}

/// Gradient-filled text (the "مجانًا" word of the signup title).
class GradientText extends StatelessWidget {
  const GradientText(
    this.text, {
    super.key,
    required this.tint,
    required this.style,
  });

  final String text;
  final MidnightTint tint;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => ShaderMask(
    shaderCallback: (r) => tint.gradient.createShader(r),
    blendMode: BlendMode.srcIn,
    child: Text(text, style: style.copyWith(color: Colors.white)),
  );
}

/// بَنّاء brand block: gradient mark plus name and subtitle.
class PlatformBrand extends StatelessWidget {
  const PlatformBrand({
    super.key,
    MidnightTint tint = MidnightTint.platformBase,
    this.name,
  }) : _tint = tint;

  /// A generated app shows its own name and no platform tagline. Null keeps
  /// the platform name and tagline.
  final String? name;

  final MidnightTint _tint;
  MidnightTint get tint => _tint.themed();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          gradient: tint.gradient,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: tint.acc.withValues(alpha: .25), blurRadius: 18),
          ],
        ),
        child: Icon(Icons.terminal, size: 20, color: tint.ink),
      ),
      const SizedBox(width: 12),
      // The name can be a long store name: it takes the room that is left
      // and shortens instead of pushing the row past the screen.
      Flexible(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              name ?? 'بَنّاء',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Midnight.ink,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
            if (name == null)
              Text(
                'منصة توليد التطبيقات',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Midnight.muted, fontSize: 10.5),
              ),
          ],
        ),
      ),
    ],
  );
}

/// Two-option segmented control (.seg).
class GlassSegmented extends StatelessWidget {
  const GlassSegmented({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
    this.roomy = false,
  });

  final bool roomy;

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    // Atelier: a hairline frame, square, and the chosen tab in the accent.
    decoration: BoxDecoration(border: Border.all(color: Midnight.line)),
    child: Row(
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: GestureDetector(
              key: Key('seg.$i'),
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(i),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: roomy ? 13 : 10),
                alignment: Alignment.center,
                color: i == index ? Midnight.accent : null,
                child: Text(
                  labels[i],
                  style: TextStyle(
                    color: i == index ? Midnight.bg : Midnight.muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// "أو تابع بـ" divider.
class OrDivider extends StatelessWidget {
  const OrDivider(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 18, 0, 14),
    child: Row(
      children: [
        Expanded(child: Divider(color: Midnight.line, height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            label,
            style: TextStyle(color: Midnight.muted, fontSize: 12),
          ),
        ),
        Expanded(child: Divider(color: Midnight.line, height: 1)),
      ],
    ),
  );
}

/// Google / Apple style glass social button (.soc).
class SocialButton extends StatelessWidget {
  const SocialButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final Widget icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: Midnight.line),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Midnight.ink,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 9),
          icon,
        ],
      ),
    ),
  );
}
