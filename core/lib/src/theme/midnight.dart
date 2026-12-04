import 'dart:ui' show ImageFilter;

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
    this.bg = const Color(0xFF0B0F1C),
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
      bg: bgOverride ?? (light ? const Color(0xFFF6F7FB) : bg),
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
abstract final class Midnight {
  /// Text on always-dark media (maps, photo headers): same in both modes.
  static const Color onDark = Color(0xFFEEF2FB);
  static const Color onDarkMuted = Color(0xFFB4BDD6);

  static bool get _l => MidnightThemeConfig.light;
  static Color get bg =>
      MidnightThemeConfig.background ??
      (_l ? const Color(0xFFF6F7FB) : const Color(0xFF0B0F1C));
  static Color get ink =>
      _l ? const Color(0xFF111827) : const Color(0xFFEEF2FB);
  static Color get muted =>
      _l ? const Color(0xFF6B7280) : const Color(0xFF8D97B4);
  static Color get label =>
      _l ? const Color(0xFF374151) : const Color(0xFFC7CDE0);
  static Color get line =>
      _l ? const Color(0x1A111827) : const Color(0x17FFFFFF);
  static Color get glass =>
      MidnightThemeConfig.card ??
      (_l ? const Color(0xFFFFFFFF) : const Color(0x0BFFFFFF));
  static Color get glass2 =>
      _l ? const Color(0xFFF0F2F8) : const Color(0x12FFFFFF);
  static const String font = 'NotoSansArabic';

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

/// Full-screen midnight backdrop: dark gradient plus two soft glows.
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
          backgroundColor: tint.bg,
          body: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: tint.large
                        ? null
                        : LinearGradient(
                            begin: const Alignment(-.3, -1),
                            end: const Alignment(.3, 1),
                            stops: const [0, .42],
                            colors: [
                              MidnightThemeConfig.light
                                  ? tint.bg
                                  : const Color(0xFF16121F),
                              tint.bg,
                            ],
                          ),
                    color: tint.large ? tint.bg : null,
                  ),
                ),
              ),
              Positioned(
                top: tint.large ? -180 : -120,
                left: tint.large ? -140 : -90,
                child: _Glow(tint.large ? 560 : 300, tint.glow, tint.large),
              ),
              Positioned(
                bottom: tint.large ? -260 : -160,
                right: tint.large ? -180 : -110,
                child: _Glow(tint.large ? 640 : 320, tint.glow2, tint.large),
              ),
              SafeArea(
                child: Column(
                  children: [
                    Expanded(child: child),
                    if (bottom != null) bottom!,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow(this.size, this.color, this.large);

  final double size;
  final Color color;
  final bool large;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ImageFiltered(
      imageFilter: ImageFilter.blur(
        sigmaX: large ? 90 : 70,
        sigmaY: large ? 90 : 70,
      ),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: MidnightThemeConfig.light ? .12 : .32),
        ),
      ),
    ),
  );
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
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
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
              fillColor: const Color(0x0DFFFFFF),
              prefixText: prefixText,
              prefixIcon: icon == null
                  ? null
                  : Icon(icon, size: 18, color: Midnight.muted),
              suffixIcon: trailing,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: roomy ? 20.5 : 15,
              ),
              border: _border(Midnight.line),
              enabledBorder: _border(Midnight.line),
              focusedBorder: _border(Theme.of(context).colorScheme.primary),
              errorBorder: _border(const Color(0xFFF87171)),
              focusedErrorBorder: _border(const Color(0xFFF87171)),
            ),
          ),
        ],
      ),
    );
  }

  static OutlineInputBorder _border(Color c) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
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
                  color: Midnight.glass2,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Midnight.line),
                ),
                child: Icon(Icons.chevron_right, size: 20, color: Midnight.ink),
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
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            name ?? 'بَنّاء',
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
              style: TextStyle(color: Midnight.muted, fontSize: 10.5),
            ),
        ],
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
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: const Color(0x0DFFFFFF),
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: Midnight.line),
    ),
    child: Row(
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: GestureDetector(
              key: Key('seg.$i'),
              onTap: () => onChanged(i),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: roomy ? 13 : 10),
                alignment: Alignment.center,
                decoration: i == index
                    ? BoxDecoration(
                        color: Midnight.glass2,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Midnight.line),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x40000000),
                            blurRadius: 10,
                            offset: Offset(0, 2),
                          ),
                        ],
                      )
                    : null,
                child: Text(
                  labels[i],
                  style: TextStyle(
                    color: i == index ? Midnight.ink : Midnight.muted,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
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
        color: Midnight.glass2,
        borderRadius: BorderRadius.circular(13),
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
