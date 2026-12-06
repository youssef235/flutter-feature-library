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

/// The horizontal inset that puts a scrolling list's content in the same
/// centered column as [AppFrame].
///
/// A list positions its own children through its padding, so wrapping it in
/// [AppFrame] would reindent the whole screen. Asking for the inset keeps the
/// change to the one line that matters.
abstract final class AppFrameInsets {
  /// [min] on a narrow page, half of what is left over once [maxWidth] is
  /// used, on a wide one.
  static double of(
    BuildContext context, {
    double maxWidth = 760,
    double min = 20,
  }) =>
      forWidth(MediaQuery.sizeOf(context).width, maxWidth: maxWidth, min: min);

  /// A list's padding with that inset on both sides.
  static EdgeInsets list(
    BuildContext context, {
    double maxWidth = 760,
    double min = 20,
    double top = 4,
    double bottom = 24,
  }) {
    final inset = of(context, maxWidth: maxWidth, min: min);
    return EdgeInsets.fromLTRB(inset, top, inset, bottom);
  }

  /// The same inset for a page width already in hand.
  static double forWidth(
    double width, {
    double maxWidth = 760,
    double min = 20,
  }) {
    if (width <= maxWidth) return min;
    return ((width - maxWidth) / 2).clamp(min, double.infinity);
  }
}
