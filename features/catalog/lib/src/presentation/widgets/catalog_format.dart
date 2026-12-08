import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/menu.dart';

/// Western digits -> Arabic-Indic, matching the designs' numbers.
String catalogDigits(String value) {
  const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.split('').map((c) {
    final i = '0123456789'.indexOf(c);
    return i < 0 ? c : d[i];
  }).join();
}

/// 85 -> "٨٥ ج".
String catalogPrice(num price) =>
    '${catalogDigits(price.round().toString())} ج.م';

/// 4.9 with 350 reviews -> "٤.٩ (٣٥٠)"; one decimal, Arabic digits, and the
/// count only when there is one.
String catalogRating(double rating, int count) {
  final one = (rating * 10).round() / 10;
  final text = catalogDigits(one.toStringAsFixed(1));
  return count > 0 ? '$text (${catalogDigits('$count')})' : text;
}

/// The designed stand-in for a dish photo: a brand-tint block carrying the
/// dish's first letter. Never the platform's broken-image glyph, and never
/// white on white.
class DishBlock extends StatelessWidget {
  const DishBlock({
    super.key,
    required this.name,
    required this.width,
    required this.height,
    this.radius = -1,
  });

  final String name;
  final double width;
  final double height;
  /// Negative means the app's own photo rounding, set by the owner.
  final double radius;

  double get _radius => radius < 0 ? MidnightAppRadius.image : radius;

  @override
  Widget build(BuildContext context) {
    // A dish with no photo used to wear its first letter, which reads as "the
    // image is still loading". A lit panel with the dish mark reads as a
    // deliberate placeholder instead.
    final side = width < height ? width : height;
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            Midnight.action.withValues(alpha: 0.07),
            Midnight.action.withValues(alpha: 0.17),
          ],
        ),
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(color: Midnight.action.withValues(alpha: 0.16)),
      ),
      child: Icon(
        Icons.restaurant_menu,
        size: side * 0.26,
        color: Midnight.action.withValues(alpha: 0.62),
      ),
    );
  }
}

/// A dish's photo, or [DishBlock] when it has none.
class DishMedia extends StatelessWidget {
  const DishMedia({
    super.key,
    required this.item,
    required this.width,
    required this.height,
    this.radius = -1,
  });

  final MenuItem item;
  final double width;
  final double height;
  /// Negative means the app's own photo rounding, set by the owner.
  final double radius;

  double get _radius => radius < 0 ? MidnightAppRadius.image : radius;

  @override
  Widget build(BuildContext context) {
    if (item.imageUrl == null) {
      return DishBlock(
        name: item.name,
        width: width,
        height: height,
        radius: radius,
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(_radius),
      child: ContentImage(
        imageUrl: item.imageUrl,
        iconKey: item.iconKey,
        color: Midnight.imgBg,
        width: width,
        height: height,
      ),
    );
  }
}

/// The dish glyph tile used on cards and heroes.
class DishGlyph extends StatelessWidget {
  const DishGlyph({super.key, this.iconKey, this.imageUrl, this.size = 54});

  final String? iconKey;
  final String? imageUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: Midnight.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: ContentImage(
        imageUrl: imageUrl,
        iconKey: iconKey,
        iconSize: size * .52,
        color: Midnight.action,
      ),
    );
  }
}

extension MenuItemFormat on MenuItem {
  String get priceLabel => catalogPrice(price);
}
