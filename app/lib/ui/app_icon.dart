import 'package:material_ui/material_ui.dart';

import 'pui.dart';

/// The app's own icon: the image the owner uploaded, or a generated tile with
/// the first letter of the app's name when there is none (or the image fails).
class AppIcon extends StatelessWidget {
  const AppIcon({
    super.key,
    required this.name,
    this.iconUrl,
    this.size = 44,
    this.color,
    this.square = false,
    this.placeholderIcon,
  });

  final String name;
  final String? iconUrl;

  /// Drawn instead of a bare «؟» when there is no name yet: a square holding
  /// a question mark reads as a broken image, not as "nothing picked yet".
  final IconData? placeholderIcon;
  final double size;
  final Color? color;

  /// The dashboard draws its tiles square (radius 2); the older screens keep
  /// the rounded tile they were designed with.
  final bool square;

  static String letterOf(String name) {
    final t = name.trim();
    if (t.isEmpty) return '؟';
    return t.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final base = color ?? Pui.primary;
    final radius = BorderRadius.circular(square ? 2 : size * .3);
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: radius,
        color: square ? base : null,
        gradient: square
            ? null
            : LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [base, Color.lerp(base, Colors.white, .45)!],
              ),
        border: Border.all(color: Pui.line, width: 1.5),
      ),
      child: name.trim().isEmpty && placeholderIcon != null
          ? Icon(placeholderIcon, color: Colors.white, size: size * .48)
          : Text(
              letterOf(name),
              style: TextStyle(
                color: Colors.white,
                fontSize: size * .42,
                fontWeight: FontWeight.w900,
              ),
            ),
    );
    final url = iconUrl;
    if (url == null || url.isEmpty) return fallback;
    return ClipRRect(
      borderRadius: radius,
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
