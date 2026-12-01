import 'package:app_core/app_core.dart' show MidnightTint;
import 'package:material_ui/material_ui.dart';

/// Platform UI kit (the calm light look of the builder platform itself).
/// Host code only: generated apps and the embedded preview never use it.
abstract final class Pui {
  static const Color bg = Color(0xFF151518);
  static const Color surface = Color(0xFF1D1D21);
  static const Color ink = Color(0xFFEDECE7);
  static const Color muted = Color(0xFF9B9A93);
  static const Color line = Color(0xFF2E2E34);
  static const Color surface2 = Color(0xFF26262B);
  static const Color soft = Color(0xFF26262B);
  static const Color accent = Color(0xFF3DB3A3);
  static const Color accentSoft = Color(0xFF1B3330);
  static const Color warn = Color(0xFFE0A84A);
  static const Color warnSoft = Color(0xFF362D1A);
  static const Color danger = Color(0xFFF08A80);
  static const String font = 'NotoSansArabic';

  static const List<BoxShadow> shadow = [
    BoxShadow(color: Color(0x66000000), blurRadius: 6, offset: Offset(0, 2)),
  ];

  static ThemeData theme() => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: font,
    scaffoldBackgroundColor: bg,
    colorScheme: ColorScheme.dark(
      primary: accent,
      secondary: accent,
      surface: surface,
    ),
  );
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
        body: child,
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
    this.radius = 12,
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
        border: Border.all(color: borderColor ?? Pui.line),
        boxShadow: Pui.shadow,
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
    final fg = ghost ? Pui.ink : const Color(0xFF0B1F1C);
    final box = Container(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: roomy ? 14 : 11),
      decoration: BoxDecoration(
        color: ghost ? Pui.surface : Pui.accent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: ghost ? Pui.line : Pui.accent),
        boxShadow: Pui.shadow,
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
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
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

class PuiTag extends StatelessWidget {
  const PuiTag(this.text, {super.key, this.tone = PuiTone.neutral});
  final String text;
  final PuiTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      PuiTone.ok => (Pui.accentSoft, Pui.accent),
      PuiTone.warn => (Pui.warnSoft, Pui.warn),
      PuiTone.neutral => (Pui.soft, Pui.muted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class PuiBrand extends StatelessWidget {
  const PuiBrand({super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: Pui.accent,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
      const SizedBox(width: 10),
      const Text(
        'منصة بَنّاء',
        style: TextStyle(
          color: Pui.ink,
          fontSize: 17,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );
}

/// Used where Midnight.ink / muted were read: same names, calm light values.
abstract final class PuiText {
  static const TextStyle h1 = TextStyle(
    color: Pui.ink,
    fontSize: 24,
    fontWeight: FontWeight.w800,
  );
  static const TextStyle h3 = TextStyle(
    color: Pui.ink,
    fontSize: 15,
    fontWeight: FontWeight.w700,
  );
  static const TextStyle body = TextStyle(color: Pui.ink, fontSize: 13.5);
  static const TextStyle mut = TextStyle(color: Pui.muted, fontSize: 12.5);
}
