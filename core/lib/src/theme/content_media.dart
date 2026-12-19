import 'package:material_ui/material_ui.dart';

import 'app_icons.dart';

/// Icons the dashboard can pick by key. The backend stores only the key
/// string (`iconKey`); this table maps it to a Material icon. An unknown or
/// null key falls back to [neutralContentIcon], never to a guess from names.
const Map<String, IconData> contentIcons = {
  'shoes': Icons.snowshoeing,
  'clothes': Icons.checkroom,
  'watch': Icons.watch_outlined,
  'bag': Icons.shopping_bag_outlined,
  'phone': Icons.smartphone,
  'headphones': Icons.headphones,
  'laptop': Icons.laptop_mac,
  'home': Icons.chair_outlined,
  'beauty': Icons.spa_outlined,
  'toys': Icons.toys_outlined,
  'sports': Icons.sports_soccer_outlined,
  'books': Icons.menu_book_outlined,
  'food': Icons.restaurant_outlined,
  'drink': Icons.local_cafe_outlined,
  'dessert': Icons.cake_outlined,
  'health': Icons.medical_services_outlined,
  'tag': Icons.sell_outlined,
  'burger': Icons.lunch_dining,
  'pizza': Icons.local_pizza,
  'shawarma': Icons.kebab_dining,
  'snack': Icons.fastfood,
  'icecream': Icons.icecream_outlined,
  'barber': Icons.content_cut,
  'dental': Icons.medical_services_outlined,
  'spa': Icons.spa,
  'fitness': Icons.fitness_center,
};

/// The generic line mark for a key with no glyph of its own.
const IconData neutralContentIcon = appIconFallback;

IconData contentIcon(String? key) =>
    key == null ? neutralContentIcon : contentIcons[key] ?? neutralContentIcon;

/// Content image from the backend (`imageUrl`) with the icon from `iconKey`
/// (or the neutral placeholder) while it is missing, loading or broken.
class ContentImage extends StatelessWidget {
  const ContentImage({
    super.key,
    this.imageUrl,
    this.iconKey,
    this.categoryIconKey,
    required this.color,
    this.iconSize = 34,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.fallback,
  });

  final String? imageUrl;

  /// The item's own glyph key, when the backend gave it one.
  final String? iconKey;

  /// The glyph of the department the item sits in: what an item with no key of
  /// its own borrows, so an empty tile still says what kind of thing it is.
  final String? categoryIconKey;
  final Color color;
  final double iconSize;
  final BoxFit fit;

  /// Slot size. Null fills the parent, which is what a card image wants.
  final double? width;
  final double? height;

  /// Drawn instead of the icon when the caller already has a better mark of
  /// its own (an initial letter, a product glyph). Same three states: no URL,
  /// still loading, and failed.
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    // The designer's linear set first, then the key's own Material glyph,
    // then the generic line mark: a catalog key always resolves to something.
    final key = iconKey ?? categoryIconKey;
    final icon = fallback ??
        Center(
          child: AppIcon(
            key,
            color: color,
            size: iconSize,
            fallbackIcon: contentIcon(key),
          ),
        );
    final url = imageUrl;
    if (url == null || url.isEmpty) {
      // No picture is a state of its own, not a broken image: the palette's
      // own tint with the item's glyph centred, so a catalogue that ships
      // without photos still looks drawn. Translucent, so it reads the same
      // on a light card and a dark one.
      return Container(
        width: width ?? double.infinity,
        height: height ?? double.infinity,
        color: color.withValues(alpha: 0.10),
        alignment: Alignment.center,
        child: icon,
      );
    }
    // A placeholder that ships with the app (demo/preview data): `asset:...`.
    // Everything else stays a backend URL, unchanged.
    if (url.startsWith('asset:')) {
      return Image.asset(
        url.substring('asset:'.length),
        fit: fit,
        width: width ?? double.infinity,
        height: height ?? double.infinity,
        errorBuilder: (_, _, _) => icon,
      );
    }
    return Image.network(
      url,
      fit: fit,
      width: width ?? double.infinity,
      height: height ?? double.infinity,
      errorBuilder: (_, _, _) => icon,
      loadingBuilder: (_, child, p) => p == null ? child : icon,
    );
  }
}
