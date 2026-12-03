import 'package:app_core/app_core.dart' show MidnightTint;
import 'package:material_ui/material_ui.dart';

/// Platform UI kit: the look of the builder platform itself (Aeline: sky
/// blue, lime, navy, white rounded cards, soft shadows, Cairo). Host code
/// only: generated apps and the embedded preview never use it.
abstract final class Pui {
  static const Color bg = Color(0xFFF3F7FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surface2 = Color(0xFFF5F8FF);
  static const Color ink = Color(0xFF0E1220);
  static const Color muted = Color(0xFF5A647C);
  static const Color line = Color(0xFFDFE7F6);
  static const Color soft = Color(0xFFE6EEFF);

  // Bright palette. [primary] is the action colour; the rest colour tiles
  // and stickers.
  static const Color primary = Color(0xFF2F6BFF);
  static const Color pink = Color(0xFFDCE7FF);
  static const Color teal = Color(0xFF2F6BFF);
  static const Color blue = Color(0xFFBFD3FF);
  static const Color coral = Color(0xFFEAF1FF);
  static const Color sky = Color(0xFF2F6BFF);

  /// Text and outlines that mean "on / ok" (teal).
  static const Color accent = Color(0xFF2457E6);
  static const Color accentSoft = Color(0xFFE6EEFF);
  static const Color warn = Color(0xFF7A5200);
  static const Color warnSoft = Color(0xFFFFF0B8);
  static const Color danger = Color(0xFFD92D20);
  static const String font = 'Cairo';

  static const List<Color> tiles = [
    pink,
    primary,
    blue,
    Color(0xFFBFE9D6),
    coral,
  ];
  static Color tile(int i) => tiles[i % tiles.length];

  /// Soft shadow (the old hard offset shadow, kept by name; [o] scales it).
  static List<BoxShadow> hardShadow([double o = 4]) => [
    BoxShadow(
      color: const Color(0x1F2457E6),
      blurRadius: o * 4,
      offset: Offset(0, o),
    ),
  ];
  static const List<BoxShadow> shadow = [
    BoxShadow(color: Color(0x1F2457E6), blurRadius: 12, offset: Offset(0, 3)),
  ];

  static ThemeData theme() => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: font,
    scaffoldBackgroundColor: bg,
    colorScheme: ColorScheme.light(
      primary: sky,
      secondary: primary,
      surface: surface,
    ),
  );
}

/// Yellow ticker strip at the top of every platform page.
class PuiTicker extends StatelessWidget {
  const PuiTicker({super.key});

  @override
  Widget build(BuildContext context) {
    final text = 'ابنِ تطبيقك بدون كود ✦ معاينة حية ✦ APK و AAB جاهزين ✦ ' * 8;
    return Container(
      height: 26,
      decoration: const BoxDecoration(color: Pui.primary),
      child: ClipRect(
        child: OverflowBox(
          maxWidth: double.infinity,
          alignment: Alignment.centerRight,
          child: Text(
            text,
            maxLines: 1,
            softWrap: false,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ),
    );
  }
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
          children: [
            const PuiTicker(),
            Expanded(child: child),
          ],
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
    this.radius = 22,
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
        border: Border.all(color: borderColor ?? Pui.line, width: 1.5),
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
        borderRadius: BorderRadius.circular(26),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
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
      color: Pui.tile(index),
      borderRadius: BorderRadius.circular(size * .32),
    ),
    child: Icon(icon, size: size * .5, color: Pui.ink),
  );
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
  static const TextStyle h1 = TextStyle(
    color: Pui.ink,
    fontSize: 30,
    fontWeight: FontWeight.w900,
    height: 1.25,
  );
  static const TextStyle h3 = TextStyle(
    color: Pui.ink,
    fontSize: 16,
    fontWeight: FontWeight.w800,
  );
  static const TextStyle body = TextStyle(color: Pui.ink, fontSize: 14);
  static const TextStyle mut = TextStyle(color: Pui.muted, fontSize: 13);
}

/// Padding for a page-wide scroll view whose content stays at most [maxWidth]
/// wide and centred. The scroll view itself spans the whole page, so the mouse
/// wheel and touch scroll work from anywhere on it, not only over the column.
EdgeInsets puiGutter(
  BuildContext context, {
  double maxWidth = 1120,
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
