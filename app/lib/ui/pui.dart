import 'package:app_core/app_core.dart' show MidnightTint;
import 'package:material_ui/material_ui.dart';

/// Platform UI kit: the playful look of the builder platform itself (warm
/// paper, 2px ink borders, hard offset shadows, bright accents). Host code
/// only: generated apps and the embedded preview never use it.
abstract final class Pui {
  static const Color bg = Color(0xFFF9F5F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surface2 = Color(0xFFF2ECE6);
  static const Color ink = Color(0xFF282825);
  static const Color muted = Color(0xFF52514E);
  static const Color line = Color(0xFF282825);
  static const Color soft = Color(0xFFEFE8E1);

  // Bright palette. [primary] is the action colour; the rest colour tiles
  // and stickers.
  static const Color primary = Color(0xFFF7CB45);
  static const Color pink = Color(0xFFFF91E7);
  static const Color teal = Color(0xFF22A094);
  static const Color blue = Color(0xFF91A8ED);
  static const Color coral = Color(0xFFFF7D59);

  /// Text and outlines that mean "on / ok" (teal).
  static const Color accent = Color(0xFF22A094);
  static const Color accentSoft = Color(0xFFCDEEE9);
  static const Color warn = Color(0xFF8A5A00);
  static const Color warnSoft = Color(0xFFFFE9A6);
  static const Color danger = Color(0xFFD92D20);
  static const String font = 'NotoSansArabic';

  static const List<Color> tiles = [
    pink,
    primary,
    blue,
    Color(0xFF7EC4BD),
    coral,
  ];
  static Color tile(int i) => tiles[i % tiles.length];

  static List<BoxShadow> hardShadow([double o = 4]) => [
    BoxShadow(color: ink, offset: Offset(-o, o)),
  ];
  static const List<BoxShadow> shadow = [
    BoxShadow(color: ink, offset: Offset(-3, 3)),
  ];

  static ThemeData theme() => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: font,
    scaffoldBackgroundColor: bg,
    colorScheme: ColorScheme.light(
      primary: teal,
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
      decoration: const BoxDecoration(
        color: Pui.primary,
        border: Border(bottom: BorderSide(color: Pui.ink, width: 2)),
      ),
      child: ClipRect(
        child: OverflowBox(
          maxWidth: double.infinity,
          alignment: Alignment.centerRight,
          child: Text(
            text,
            maxLines: 1,
            softWrap: false,
            style: const TextStyle(
              color: Pui.ink,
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
    this.radius = 16,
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
        border: Border.all(color: borderColor ?? Pui.ink, width: 2),
        boxShadow: Pui.hardShadow(5),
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
    const fg = Pui.ink;
    final box = Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: roomy ? 14 : 11),
      decoration: BoxDecoration(
        color: ghost ? Pui.surface : Pui.primary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Pui.ink, width: 2),
        boxShadow: Pui.hardShadow(3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (loading)
            const SizedBox(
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
                style: const TextStyle(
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
      PuiTone.ok => (Pui.teal, Colors.white),
      PuiTone.warn => (Pui.primary, Pui.ink),
      PuiTone.neutral => (Pui.surface, Pui.ink),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Pui.ink, width: 1.5),
        boxShadow: Pui.hardShadow(2),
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
      borderRadius: BorderRadius.circular(size * .3),
      border: Border.all(color: Pui.ink, width: 2),
      boxShadow: Pui.hardShadow(2),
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
      border: Border.all(color: Pui.ink, width: 2),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 18,
          height: 22,
          decoration: BoxDecoration(
            color: Pui.blue,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Pui.ink, width: 2),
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
