import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// The designer's linear icon set: one SVG per catalog key.
///
/// A key is the file name in `assets/banna_icons`. Adding a batch means
/// dropping the SVGs in that folder and adding the keys to [bannaIconKeys];
/// every screen asks for a key, never for a glyph, so nothing else changes.
const Set<String> bannaIconKeys = <String>{
  'addresses', 'auth', 'blank', 'book', 'booking_branches',
  'booking_catalog', 'booking_chat', 'booking_flow', 'booking_rating',
  'booking_reminders', 'booking_search', 'cart', 'catalog',
  'clinic', 'coupons', 'favorites', 'home', 'loyalty',
  'my_bookings', 'notifications', 'orders', 'pharm',
  'profile', 'rating', 'rest', 'serv',
  'settings', 'store', 'store_cart', 'store_catalog',
  'store_coupons', 'store_favorites', 'store_orders', 'store_payment',
  'store_support', 'support', 'theme_mode',
  // The app's own affordances. One family: line 1.5, 24-ish grid, currentColor.
  'ui_arrow_left', 'ui_bag', 'ui_bell', 'ui_calendar', 'ui_check', 'ui_chevron',
  'ui_clock', 'ui_grid', 'ui_heart', 'ui_heart_filled', 'ui_minus', 'ui_plus',
  'ui_search', 'ui_sliders', 'ui_star', 'ui_ticket', 'ui_user',
};

const String _root = 'assets/banna_icons';

/// The asset path for [key], or null when the set has no such icon.
String? bannaIconPath(String? key) =>
    key != null && bannaIconKeys.contains(key) ? '$_root/$key.svg' : null;

/// What a key with no art falls back to: a plain line mark, muted by the
/// caller. Never an empty square and never a filled block.
const IconData bannaIconFallback = Icons.category_outlined;

/// One icon from the linear set, drawn at [size] in [color].
///
/// Resolution order: the designer's SVG for [iconKey], then [fallbackIcon]
/// (the catalog's own glyph for that key, when it has one), then
/// [bannaIconFallback].
/// Nothing here knows a specific specialty or template name.
class BannaIcon extends StatelessWidget {
  const BannaIcon(
    this.iconKey, {
    super.key,
    this.size = 20,
    this.color,
    this.fallbackIcon,
    this.semanticLabel,
  });

  final String? iconKey;
  final double size;
  final Color? color;

  /// Drawn when the set has no art for [iconKey]; defaults to
  /// [bannaIconFallback].
  final IconData? fallbackIcon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final path = bannaIconPath(iconKey);
    if (path == null) {
      return Icon(
        fallbackIcon ?? bannaIconFallback,
        size: size,
        color: color,
        semanticLabel: semanticLabel,
      );
    }
    return SvgPicture.asset(
      path,
      package: 'app_core',
      width: size,
      height: size,
      colorFilter: color == null
          ? null
          : ColorFilter.mode(color!, BlendMode.srcIn),
      excludeFromSemantics: semanticLabel == null,
      semanticsLabel: semanticLabel,
    );
  }
}
