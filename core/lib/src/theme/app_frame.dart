import 'package:material_ui/material_ui.dart';

/// Width breakpoints shared by the app screens, so a phone layout is not
/// stretched across a desktop page.
abstract final class AppBreakpoints {
  /// From here up a grid shows three columns instead of two.
  static const double medium = 620;

  /// From here up the screens show side panels, a wider content column and
  /// the larger type scale.
  static const double expanded = 900;

  /// The widest page the app itself is designed for.
  static const double wide = 1240;
}

/// Centers [child] in a column no wider than [maxWidth].
///
/// The same screens run in a phone, in the app's web build and inside the
/// platform's preview iframe. Without this a phone layout stretches edge to
/// edge on a wide page: a full-width search field, a banner as wide as the
/// window, and rows of cards with nothing beside them. The column keeps the
/// reading width, the page around it is empty by design.
class AppFrame extends StatelessWidget {
  const AppFrame({super.key, required this.child, this.maxWidth = 1120});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}
