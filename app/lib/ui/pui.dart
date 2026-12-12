import 'package:app_core/app_core.dart' show MidnightTint;
import 'package:material_ui/material_ui.dart';

import 'arabic_text.dart';

/// Platform UI kit: the look of the builder platform itself (Aeline: sky
/// blue, lime, navy, white rounded cards, soft shadows, Cairo). Host code
/// only: generated apps and the embedded preview never use it.
abstract final class Pui {
  static const Color bg = Color(0xFFF3F7FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surface2 = Color(0xFFEEF3FE);
  static const Color ink = Color(0xFF0E1220);
  static const Color muted = Color(0xFF5A647C);
  static const Color line = Color(0xFFDFE7F6);
  static const Color soft = Color(0xFFEAF0FE);

  // Bright palette. [primary] is the action colour; the rest colour tiles
  // and stickers.
  static const Color primary = Color(0xFF2F6BFF);
  static const Color pink = Color(0xFFE8EFFF);
  static const Color teal = Color(0xFF2F6BFF);
  static const Color blue = Color(0xFFDDE8FF);
  static const Color coral = Color(0xFFEAF0FE);
  static const Color sky = Color(0xFF2F6BFF);

  /// Text and outlines that mean "on / ok" (teal).
  static const Color accent = Color(0xFF2F6BFF);
  static const Color accentSoft = Color(0xFFE8EFFF);
  static const Color warn = Color(0xFF7A5200);
  static const Color warnSoft = Color(0xFFFFF0B8);
  static const Color danger = Color(0xFFD92D20);
  static const String font = 'Alexandria';

  static const List<Color> tiles = [
    Color(0xFFEEF3FE),
    Color(0xFFFFFFFF),
    Color(0xFFEAF0FE),
    Color(0xFFF2F6FF),
  ];
  static Color tile(int i) => tiles[i % tiles.length];

  /// The Atelier language has no shadows: depth is hairlines and photography.
  /// Kept by name so call sites keep compiling.
  static List<BoxShadow> hardShadow([double o = 4]) => const [];
  static const List<BoxShadow> shadow = [];

  /// The platform theme. Every text style it can hand a widget is walked by
  /// [withArabicText], so a SnackBar, a dialog or a toast cannot end up with a
  /// font that has no Arabic in it.
  static ThemeData theme() => withArabicText(ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: font,
    fontFamilyFallback: PuiText.fallback,
    scaffoldBackgroundColor: bg,
    colorScheme: ColorScheme.light(
      primary: sky,
      secondary: primary,
      surface: surface,
    ),
    // Square by default: dialogs, filled and text buttons all follow the
    // Atelier 2px corner, so a Material widget never arrives with a pill.
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: const Color(0xFFF3F7FF),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: accent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: ink,
      contentTextStyle: TextStyle(color: Color(0xFFF3F7FF), fontSize: 13),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(2)),
      ),
    ),
  ));
}

class PuiScaffold extends StatelessWidget {
  const PuiScaffold({
    super.key,
    required this.child,
    this.bottom,
    // Kept so the call sites read like the old scaffold; the tint is unused.
    MidnightTint? tint,
  });

  final Widget child;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Theme(
      data: Pui.theme(),
      child: Scaffold(
        backgroundColor: Pui.bg,
        body: Column(
          children: [Expanded(child: child)],
        ),
        bottomNavigationBar: bottom,
      ),
    ),
  );
}

class PuiCard extends StatelessWidget {
  const PuiCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 2,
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
        color: color ?? Pui.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? Pui.line, width: 1),
        boxShadow: Pui.hardShadow(3),
      ),
      child: child,
    );
    if (onTap == null) return box;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: box,
      ),
    );
  }
}

class PuiButton extends StatelessWidget {
  const PuiButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.ghost = false,
    this.loading = false,
    this.icon,
    this.roomy = false,
    MidnightTint? tint,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool ghost;
  final bool loading;
  final IconData? icon;
  final bool roomy;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final fg = ghost ? Pui.ink : Colors.white;
    final box = Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: roomy ? 14 : 11),
      decoration: BoxDecoration(
        color: ghost ? Pui.surface : Pui.primary,
        borderRadius: BorderRadius.circular(2),
        border: ghost ? Border.all(color: Pui.line, width: 1.5) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (loading)
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: fg),
            )
          else ...[
            if (icon != null) ...[
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: fg,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ],
      ),
    );
    return Opacity(
      opacity: enabled || loading ? 1 : .5,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? onPressed : null,
          child: box,
        ),
      ),
    );
  }
}

enum PuiTone { neutral, ok, warn }

/// A small sticker: ink outline, flat colour.
class PuiTag extends StatelessWidget {
  const PuiTag(this.text, {super.key, this.tone = PuiTone.neutral});
  final String text;
  final PuiTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      PuiTone.ok => (Pui.sky, Colors.white),
      PuiTone.warn => (Pui.warnSoft, Pui.warn),
      PuiTone.neutral => (Pui.soft, Pui.ink),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        border: Border.all(color: Pui.line),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(
        text,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w800),
      ),
    );
  }
}

/// A coloured tile holding an icon, with the ink outline and hard shadow.
class PuiIconTile extends StatelessWidget {
  const PuiIconTile(this.icon, {super.key, this.index = 0, this.size = 42});
  final IconData icon;
  final int index;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: Pui.surface2,
      borderRadius: BorderRadius.circular(2),
    ),
    child: Icon(icon, size: size * .5, color: Pui.ink),
  );
}

/// The status dot: a fixed 7px circle in the status colour. It is drawn, not
/// typed, so it never drifts with the font baseline like a "●" character.
class PuiStatusDot extends StatelessWidget {
  const PuiStatusDot({super.key, required this.color, this.size = 7});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

/// A painted chevron. The dashboard used to write an arrow character (→ / ←)
/// next to its labels; the Arabic font has no glyph for it and drew a box.
/// This draws the shape itself, so it never depends on the font.
class PuiChevron extends StatelessWidget {
  const PuiChevron({super.key, this.back = true, this.color, this.size = 14});

  /// Points right, the RTL "back" direction (back goes to the start of the
  /// line, which is the right edge in Arabic). False points left, the
  /// "next" direction.
  final bool back;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(
      painter: _ChevronPainter(
        back: back,
        color: color ?? Pui.muted,
      ),
    ),
  );
}

class _ChevronPainter extends CustomPainter {
  const _ChevronPainter({required this.back, required this.color});

  final bool back;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(back ? w * .38 : w * .62, h * .16)
      ..lineTo(back ? w * .66 : w * .34, h * .5)
      ..lineTo(back ? w * .38 : w * .62, h * .84);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ChevronPainter oldDelegate) =>
      oldDelegate.back != back || oldDelegate.color != color;
}

class PuiBrand extends StatelessWidget {
  const PuiBrand({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
    decoration: BoxDecoration(
      color: Pui.surface,
      borderRadius: BorderRadius.circular(100),
      boxShadow: Pui.hardShadow(2),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 18,
          height: 22,
          decoration: BoxDecoration(
            color: Pui.sky,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(width: 9),
        const Text(
          'منصة بَنّاء',
          style: TextStyle(
            color: Pui.ink,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    ),
  );
}

/// Text styles of the platform pages.
abstract final class PuiText {
  /// Every platform style names its own family. A style that leaves it out
  /// inherits whatever DefaultTextStyle sits above it, and above a page-level
  /// overlay that is the engine default, which has no Arabic glyphs at all:
  /// the words come out as boxes on the web build while the page behind them
  /// reads fine. The family is named here so no call site can lose it.
  static const List<String> fallback = ['IBMPlexSansArabic'];

  static const TextStyle h1 = TextStyle(
    fontFamily: Pui.font,
    fontFamilyFallback: fallback,
    color: Pui.ink,
    fontSize: 30,
    fontWeight: FontWeight.w900,
    height: 1.25,
  );
  static const TextStyle h3 = TextStyle(
    fontFamily: Pui.font,
    fontFamilyFallback: fallback,
    color: Pui.ink,
    fontSize: 16,
    fontWeight: FontWeight.w800,
  );
  static const TextStyle body = TextStyle(
    fontFamily: Pui.font,
    fontFamilyFallback: fallback,
    color: Pui.ink,
    fontSize: 14,
  );
  static const TextStyle mut = TextStyle(
    fontFamily: Pui.font,
    fontFamilyFallback: fallback,
    color: Pui.muted,
    fontSize: 13,
  );
}

/// Padding for a page-wide scroll view whose content stays at most [maxWidth]
/// wide and centred. The scroll view itself spans the whole page, so the mouse
/// wheel and touch scroll work from anywhere on it, not only over the column.
EdgeInsets puiGutter(
  BuildContext context, {
  double maxWidth = 1200,
  double top = 18,
  double bottom = 32,
}) {
  final w = MediaQuery.sizeOf(context).width;
  final minPad = w >= 900 ? 48.0 : 20.0;
  final side = ((w - maxWidth) / 2).clamp(minPad, double.infinity).toDouble();
  return EdgeInsets.fromLTRB(side, top, side, bottom);
}

/// A bar pinned under a page, its content kept to [maxWidth] like [puiGutter].
class PuiBottomBar extends StatelessWidget {
  const PuiBottomBar({super.key, required this.child, this.maxWidth = 1120});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: Pui.surface,
      border: Border(top: BorderSide(color: Pui.line)),
    ),
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
    child: Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    ),
  );
}
