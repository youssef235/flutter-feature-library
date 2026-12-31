import 'dart:math' as math;

import 'package:flutter/services.dart' show TextInputFormatter;
import 'package:material_ui/material_ui.dart';

import '../format/app_money.dart';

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

  /// A tint built from the app's own accent ([Midnight.accent]), for a screen
  /// that only needs a [ThemeData] and must not import a template's colour.
  static MidnightTint get app => MidnightTint(
    acc: Midnight.accent,
    acc2: Midnight.accent,
    ink: Midnight.bg,
    glow: Midnight.accent,
  );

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
      bg: bgOverride ?? (light ? const Color(0xFFFFFFFF) : bg),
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

  /// The two families the app draws with, chosen by the owner in the dashboard
  /// and baked into the generated build.
  static String displayFont = 'Alexandria';

  /// How round the generated app's corners are. Banna's own dashboard draws
  /// with the locked [MidnightRadius] values; a generated app is its owner's
  /// identity, so it reads this scale instead.
  static double radiusScale = 1;
  static String textFont = 'IBMPlexSansArabic';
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
      (_l ? const Color(0xFFFFFFFF) : const Color(0xFF121110));

  /// Primary text.
  static Color get ink =>
      _l ? const Color(0xFF111111) : const Color(0xFFF4EFE4);

  /// Secondary text.
  static Color get muted =>
      _l ? const Color(0xFF5F5F5F) : const Color(0xFF9C9385);

  /// One step stronger than [muted], still below [ink].
  static Color get label =>
      _l ? const Color(0xFF3D3D3D) : const Color(0xFFCFC7B8);

  /// 1px rules at 13% ink.
  static Color get line =>
      _l ? const Color(0x21111111) : const Color(0x26F4EFE4);

  /// The single accent: active state, badge, primary action. The app's own
  /// colour when its owner picked one (see [MidnightThemeConfig]); the
  /// Atelier rust otherwise.
  static Color get accent =>
      MidnightThemeConfig.primary ??
      (_l ? const Color(0xFFB24A21) : const Color(0xFFD3775A));

  /// The colour you act with: the brand when the brand carries a colour of its
  /// own, and the Atelier rust when it does not. A black or white brand is a
  /// type colour - a button, a price and an active tab painted in it read as
  /// plain black text, which is what the app was doing.
  static Color get action {
    final c = accent;
    final hi = [c.r, c.g, c.b].reduce((a, b) => a > b ? a : b);
    final lo = [c.r, c.g, c.b].reduce((a, b) => a < b ? a : b);
    if (hi - lo >= 0.06) return c;
    return _l ? const Color(0xFFB24A21) : const Color(0xFFD3775A);
  }

  /// The app's one brand colour: the owner's own colour from the dashboard,
  /// darkened only while white type on it would fall under 4.5:1. That is the
  /// reference's rule, and it is the only colour a generated app may use.
  static Color get brand {
    var c = accent;
    for (var i = 0; i < 24 && _contrastOnWhite(c) < 4.5; i++) {
      c = _darken(c, .06);
    }
    return c;
  }

  /// Type and glyphs in the brand on a neutral surface: the brand itself in
  /// light mode, the brand lifted towards white in dark mode.
  static Color get brandText =>
      _l ? brand : _mix(brand, const Color(0xFFFFFFFF), .62);

  /// Anything printed on top of [brand].
  static Color get brandInk => const Color(0xFFFFFFFF);

  /// The brand at 10%: the active chip, the coupon strip, an add button disc.
  static Color get tint => brand.withValues(alpha: 0.10);

  /// A card's lift: two soft shadows, the near one tight and the far one wide.
  static List<BoxShadow> get cardShadow => _l
      ? const [
          BoxShadow(color: Color(0x0A111111), blurRadius: 2, offset: Offset(0, 1)),
          BoxShadow(color: Color(0x0F111111), blurRadius: 18, offset: Offset(0, 6)),
        ]
      : const [
          BoxShadow(color: Color(0x33000000), blurRadius: 18, offset: Offset(0, 6)),
        ];

  /// The app's canvas.
  static Color get pageBg =>
      _l ? const Color(0xFFFBF7F6) : const Color(0xFF121110);

  /// Cards, the search field and the bottom bar.
  static Color get surface =>
      _l ? const Color(0xFFFFFFFF) : const Color(0xFF1B1917);

  /// A circle or disc that holds an icon instead of a photo.
  static Color get field =>
      _l ? const Color(0xFFF2EDEC) : const Color(0xFF232120);

  /// Behind a photo that has not arrived.
  static Color get imgBg => field;

  /// Errors and destructive actions: a warm brick from the same family as the
  /// accent, not a system red from outside the palette.
  static Color get danger =>
      _l ? const Color(0xFFB3261E) : const Color(0xFFE08D80);

  /// Presence and confirmation ("متاحة الآن"): a muted olive from the same
  /// warm family as the accent, not a system green from outside the palette.
  static Color get positive =>
      _l ? const Color(0xFF1E7A3D) : const Color(0xFF9DBE8A);

  /// Behind a photo that has not loaded yet.
  static Color get placeholder =>
      _l ? const Color(0xFFF0F0F0) : const Color(0xFF1D1B18);

  /// Bottom navigation: a 95% fill over the canvas, plus a 1px top rule.
  static Color get navSurface =>
      _l ? const Color(0xF2FFFFFF) : const Color(0xF2121110);

  /// A surface that has to sit above the page (sheets, dialogs, fields): the
  /// canvas one step off it. There are no cards in this language.
  static Color get glass =>
      MidnightThemeConfig.card ??
      (_l ? const Color(0xFFFFFFFF) : const Color(0xFF1A1D22));

  static Color get glass2 =>
      _l ? const Color(0xFFF5F5F5) : const Color(0xFF23262B);

  /// The hero scrim: 96% black at the bottom, where the type sits, fading to
  /// 4% at the top in five stops, so the photo stays readable over any shot.
  static List<Color> get heroScrim => const [
    Color(0x0A000000),
    Color(0x3D000000),
    Color(0x7A000000),
    Color(0xB8000000),
    Color(0xF5000000),
  ];

  static double _channel(double v) =>
      v <= .03928 ? v / 12.92 : math.pow((v + .055) / 1.055, 2.4).toDouble();

  static double _luminance(Color c) =>
      .2126 * _channel(c.r) + .7152 * _channel(c.g) + .0722 * _channel(c.b);

  /// White on [c], the ratio the reference measures its brand against.
  static double _contrastOnWhite(Color c) => 1.05 / (_luminance(c) + .05);

  static Color _mix(Color a, Color b, double t) => Color.from(
    alpha: a.a + (b.a - a.a) * t,
    red: a.r + (b.r - a.r) * t,
    green: a.g + (b.g - a.g) * t,
    blue: a.b + (b.b - a.b) * t,
  );

  static Color _darken(Color c, double amount) =>
      _mix(c, const Color(0xFF000000), amount);

  static String get font => MidnightThemeConfig.textFont;

  static ThemeData theme(MidnightTint tint) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: MidnightThemeConfig.light
          ? Brightness.light
          : Brightness.dark,
      fontFamily: font,
      fontFamilyFallback: MidnightType.fallbackFor(font),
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
  /// Every family the build can bundle, widest coverage first.
  ///
  /// Noto Sans Arabic carries the most: Arabic presentation forms, Arabic
  /// Supplement and Extended-A, Latin Extended-A. The others are narrower, and
  /// the text a merchant types is not limited to what they carry — a Turkish
  /// "Ğ" or a presentation-form ligature in a product name has to draw
  /// something. So every style names the rest as fallbacks, and a glyph the
  /// chosen family lacks comes from the next one instead of coming out blank.
  /// The chain only ever supplies a glyph the primary family does not have, so
  /// a screen that draws today draws the same pixels.
  static const List<String> bundledFamilies = [
    'NotoSansArabic',
    'Cairo',
    'Alexandria',
    'IBMPlexSansArabic',
  ];

  /// [bundledFamilies] without [family], in order.
  static List<String> fallbackFor(String family) => [
    for (final f in bundledFamilies)
      if (f != family) f,
  ];

  static String get displayFamily => MidnightThemeConfig.displayFont;
  static String get textFamily => MidnightThemeConfig.textFont;

  /// Hero headline: 27 / 34, 700, -0.02em.
  static TextStyle get displayXl => TextStyle(
    fontFamily: displayFamily,
    fontFamilyFallback: fallbackFor(displayFamily),
    fontSize: 27,
    height: 34 / 27,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.54,
  );

  /// The store's own name in the app bar: 24, 700, -0.02em.
  static TextStyle get brand => TextStyle(
    fontFamily: displayFamily,
    fontFamilyFallback: fallbackFor(displayFamily),
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.48,
  );

  /// Section heading: 14.5 / 22, 600, -0.01em.
  static TextStyle get section => TextStyle(
    fontFamily: textFamily,
    fontFamilyFallback: fallbackFor(textFamily),
    fontSize: 14.5,
    height: 22 / 14.5,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.145,
  );

  /// A product name or row title: 12.5 / 18, 600.
  static TextStyle get bodyStrong => TextStyle(
    fontFamily: textFamily,
    fontFamilyFallback: fallbackFor(textFamily),
    fontSize: 12.5,
    height: 18 / 12.5,
    fontWeight: FontWeight.w600,
  );

  /// Running text: 12 / 17, 500.
  static TextStyle get body => TextStyle(
    fontFamily: textFamily,
    fontFamilyFallback: fallbackFor(textFamily),
    fontSize: 12,
    height: 17 / 12,
    fontWeight: FontWeight.w500,
  );

  /// Inline links ("عرض الكل"): 11.5, 500.
  static TextStyle get link => TextStyle(
    fontFamily: textFamily,
    fontFamilyFallback: fallbackFor(textFamily),
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
  );

  /// Field and nav labels: 11 / 15, 400.
  static TextStyle get label => TextStyle(
    fontFamily: textFamily,
    fontFamilyFallback: fallbackFor(textFamily),
    fontSize: 11,
    height: 15 / 11,
    fontWeight: FontWeight.w400,
  );

  /// Kickers above a headline: 11 / 15, 500.
  ///
  /// No tracking: Arabic joins its letters, and a Latin brand name inside an
  /// Arabic line inherited the tracking and read as "P a y m o b".
  static TextStyle get micro => TextStyle(
    fontFamily: textFamily,
    fontFamilyFallback: fallbackFor(textFamily),
    fontSize: 11,
    height: 15 / 11,
    fontWeight: FontWeight.w500,
  );

  /// The app header's own name: 17 Alexandria 600, white on the brand.
  static TextStyle get appBrand => TextStyle(
    fontFamily: displayFamily,
    fontFamilyFallback: fallbackFor(displayFamily),
    fontSize: 17,
    height: 22 / 17,
    fontWeight: FontWeight.w600,
  );

  /// A section heading in the app: 15 Alexandria 600, with a count beside it.
  static TextStyle get sectionTitle => TextStyle(
    fontFamily: displayFamily,
    fontFamilyFallback: fallbackFor(displayFamily),
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w600,
  );

  /// A product, dish or service name inside a card: 13/600, two lines.
  static TextStyle get cardName => TextStyle(
    fontFamily: textFamily,
    fontFamilyFallback: fallbackFor(textFamily),
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
  );

  /// Rating, time, colour count: 11/400, muted.
  static TextStyle get meta => TextStyle(
    fontFamily: textFamily,
    fontFamilyFallback: fallbackFor(textFamily),
    fontSize: 11,
    height: 15 / 11,
    fontWeight: FontWeight.w400,
  );

  /// The price: 15/700 in the brand, tabular.
  static TextStyle get price => TextStyle(
    fontFamily: textFamily,
    fontFamilyFallback: fallbackFor(textFamily),
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w700,
  );

  /// A filter chip: 12, 600 when it is the active one.
  static TextStyle get chip => TextStyle(
    fontFamily: textFamily,
    fontFamilyFallback: fallbackFor(textFamily),
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
  );

  /// The search field's hint: 12.5.
  static TextStyle get searchHint => TextStyle(
    fontFamily: textFamily,
    fontFamilyFallback: fallbackFor(textFamily),
    fontSize: 12.5,
    height: 18 / 12.5,
    fontWeight: FontWeight.w400,
  );

  /// A bottom-bar label. 11 is the floor everywhere in the app.
  static TextStyle get navLabel => TextStyle(
    fontFamily: textFamily,
    fontFamilyFallback: fallbackFor(textFamily),
    fontSize: 11,
    height: 15 / 11,
    fontWeight: FontWeight.w400,
  );

  /// A badge printed on a photo: 11/700.
  static TextStyle get badge => TextStyle(
    fontFamily: textFamily,
    fontFamilyFallback: fallbackFor(textFamily),
    fontSize: 11,
    height: 15 / 11,
    fontWeight: FontWeight.w700,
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
/// The generated app's radii: [MidnightRadius] multiplied by the owner's
/// scale, so one setting rounds (or squares) every card, photo and pill
/// together without touching Banna's locked design layer.
abstract final class MidnightAppRadius {
  static double get _k => MidnightThemeConfig.radiusScale;

  static double get x10 => MidnightRadius.x10 * _k;
  static double get image => MidnightRadius.image * _k;
  static double get card => MidnightRadius.card * _k;
  static double get header => MidnightRadius.header * _k;
  static double get badge => MidnightRadius.badge * _k;
  static double get circle => MidnightRadius.circle;
  static double get pill => MidnightRadius.pill;
  static double get none => 0;
}

abstract final class MidnightRadius {
  /// The reference allows three radii and nothing else.
  ///
  /// Small: the header's square buttons, chips, the search field.
  static const double x10 = 10;

  /// Medium: every photo, the section strip, the coupon line.
  static const double image = 12;

  /// Cards and the brand header.
  static const double card = 14;
  static const double header = 16;

  /// The badge pill on a photo, per the card anatomy.
  static const double badge = 6;

  /// Avatars, category circles and counts.
  static const double circle = 999;
  static const double pill = 999;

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
      // The frame follows the app's language: an English app reads English
      // words in an English layout, not in a mirrored one.
      textDirection: AppMoney.language.isArabic
          ? TextDirection.rtl
          : TextDirection.ltr,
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
        // Depth without weight: a wide, low-opacity shadow under the card, so
        // the surface sits above the page instead of being drawn on it.
        boxShadow: Midnight.cardShadow,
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
        color: filled ? Midnight.action : Colors.transparent,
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
    this.prefix,
    this.prefixText,
    this.inputFormatters,
    this.maxLength,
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

  /// A widget that opens the field, before the text (the country key of a
  /// phone number). It replaces [icon] when both are given.
  final Widget? prefix;
  final String? prefixText;

  /// What the field accepts as it is typed (a phone field takes digits only),
  /// and how much of it: a cap the user hits while typing, not a message
  /// after submitting.
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;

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
            inputFormatters: inputFormatters,
            maxLength: maxLength,
            // A counter under every capped field would clutter the auth
            // screens; the limit is felt while typing, not announced.
            buildCounter:
                (context, {required currentLength, required isFocused, maxLength}) =>
                    null,
            style: TextStyle(color: Midnight.ink, fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Midnight.muted, fontSize: 13.5),
              filled: true,
              fillColor: Midnight.glass,
              prefixText: prefixText,
              prefixIcon: prefix ??
                  (icon == null
                      ? null
                      : Icon(icon, size: 18, color: Midnight.muted)),
              prefixIconConstraints: prefix == null
                  ? null
                  : const BoxConstraints(minWidth: 0, minHeight: 0),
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
    this.backLabel,
  });

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;

  /// What the back control announces to a screen reader. Null reads the
  /// app's own language: this bar is used by every feature screen, and an
  /// English app announced «رجوع» on all of them (31 Dec 2026).
  final String? backLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Row(
        children: [
          if (onBack != null || Navigator.of(context).canPop()) ...[
            Semantics(
              button: true,
              label:
                  backLabel ??
                  (AppMoney.language.isArabic ? 'رجوع' : 'Back'),
              excludeSemantics: true,
              child: GestureDetector(
                onTap: onBack ?? () => Navigator.of(context).maybePop(),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    border: Border.all(color: Midnight.line),
                  ),
                  // Back points right in Arabic and left in English: a
                  // right-pointing chevron on an English screen points the
                  // wrong way (31 Dec 2026).
                  child: Icon(
                    Directionality.of(context) == TextDirection.rtl
                        ? Icons.chevron_right
                        : Icons.chevron_left,
                    size: 18,
                    color: Midnight.ink,
                  ),
                ),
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

/// The owner's two look picks, shared by the platform preview and the
/// generated app so both read one list of families and one corner rule.
abstract final class MidnightLook {
  /// The bundled families an owner can choose: id to the family Flutter draws.
  static const Map<String, String> fonts = {
    'plex': 'IBMPlexSansArabic',
    'alexandria': 'Alexandria',
    'cairo': 'Cairo',
    'noto': 'NotoSansArabic',
  };

  /// Applies one font id to both type families. An unknown or empty id leaves
  /// the defaults alone, so an app built before this setting keeps its look.
  static void applyFont(String? id) {
    final family = fonts[(id ?? '').trim().toLowerCase()];
    if (family == null) return;
    MidnightThemeConfig.displayFont = family;
    MidnightThemeConfig.textFont = family;
  }

  /// 0.6 squares the corners off, 1 is the design's own rounding, 1.6 is soft.
  /// An unreadable value falls back to the design's own rounding.
  static void applyRadius(String? value) {
    final parsed = double.tryParse((value ?? '').trim());
    if (parsed == null) return;
    MidnightThemeConfig.radiusScale = parsed.clamp(0.4, 2.0).toDouble();
  }
}
