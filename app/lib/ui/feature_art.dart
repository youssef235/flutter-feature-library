import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../feature_art_paths.dart';
import 'pui.dart';

/// Components that have no SVG on purpose. They get the gradient + icon
/// fallback. Keep this empty unless a component really has no art; the test in
/// feature_art_test.dart fails for any id that is neither in featureArtPaths
/// nor listed here.
const Set<String> featureArtFallbackIds = <String>{};

/// Card header art for one component: its SVG from `assets/feature_art`, or the
/// gradient + icon fallback when there is none (or the asset fails to load).
/// Platform only: the generated apps never import this file.
class FeatureArt extends StatelessWidget {
  const FeatureArt({
    super.key,
    required this.id,
    required this.fallbackIcon,
    this.height = 120,
  });

  final String id;
  final IconData fallbackIcon;
  final double height;

  @override
  Widget build(BuildContext context) {
    final path = featureArtPaths[id];
    final fallback = _Fallback(icon: fallbackIcon, height: height);
    return SizedBox(
      height: height,
      width: double.infinity,
      // The art is 2:1 with its own soft background, so it is shown whole
      // (contain) over a matching gradient instead of being cropped.
      child: path == null
          ? fallback
          : DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Pui.accentSoft, Pui.surface2],
                ),
              ),
              child: SvgPicture.asset(
                path,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
                placeholderBuilder: (_) => fallback,
                errorBuilder: (_, _, _) => fallback,
              ),
            ),
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({required this.icon, required this.height});
  final IconData icon;
  final double height;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Pui.accentSoft, Pui.surface2],
      ),
    ),
    child: Center(
      child: Icon(icon, color: Pui.accent, size: height * 0.4),
    ),
  );
}
