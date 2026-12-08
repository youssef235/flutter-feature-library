import 'package:flutter/widgets.dart';

/// An asset image that fades in when its bytes land, so a card shows its own
/// block instead of a hole while the picture is on the wire.
class FadeImage extends StatelessWidget {
  const FadeImage(
    this.path, {
    super.key,
    required this.width,
    required this.height,
    this.fit = BoxFit.contain,
    this.errorBuilder,
    this.duration = const Duration(milliseconds: 160),
  });

  final String path;
  final double width;
  final double height;
  final BoxFit fit;
  final WidgetBuilder? errorBuilder;
  final Duration duration;

  @override
  Widget build(BuildContext context) => Image.asset(
    path,
    width: width,
    height: height,
    fit: fit,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
    frameBuilder: (context, child, frame, wasSync) {
      if (wasSync) return child;
      return AnimatedOpacity(
        opacity: frame == null ? 0 : 1,
        duration: duration,
        curve: Curves.easeOut,
        child: child,
      );
    },
    errorBuilder: errorBuilder == null
        ? null
        : (context, _, _) => errorBuilder!(context),
  );
}
