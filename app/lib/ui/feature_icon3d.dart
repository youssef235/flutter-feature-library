import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'feature_icons3d.dart';
import 'pui.dart';

/// One feature's 3D icon on a neutral square (Atelier): the delivered 128px
/// PNG centred in a flat surface tile with a hairline border, no gradient and
/// no glow. Falls back to [fallbackIcon] when the feature has no icon yet.
class FeatureIcon3D extends StatelessWidget {
  const FeatureIcon3D({
    super.key,
    required this.id,
    required this.fallbackIcon,
    this.size = 40,
    this.iconRatio = 0.62,
    this.assetPath,
  });

  final String id;

  /// An explicit icon asset, used when the caller already resolved one (the
  /// template cards do). Falls back to the feature map, then to the icon.
  final String? assetPath;
  final IconData fallbackIcon;
  final double size;
  final double iconRatio;

  @override
  Widget build(BuildContext context) {
    final path = assetPath ?? featureIcon3dPaths[id];
    final inner = size * iconRatio;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Pui.surface2,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: Pui.line),
      ),
      child: path == null
          ? Icon(fallbackIcon, size: inner * 0.8, color: Pui.muted)
          : Image.asset(
              path,
              width: inner,
              height: inner,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) =>
                  Icon(fallbackIcon, size: inner * 0.8, color: Pui.muted),
            ),
    );
  }
}
