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
    this.radius = MidnightRadius.image,
  });

  final String name;
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final letter = trimmed.isEmpty ? '؟' : trimmed.substring(0, 1);
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Midnight.brand.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Text(
        letter,
        style: TextStyle(
          fontSize: 56,
          fontWeight: FontWeight.w700,
          color: Midnight.brandText,
          height: 1,
        ),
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
    this.radius = MidnightRadius.image,
  });

  final MenuItem item;
  final double width;
  final double height;
  final double radius;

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
      borderRadius: BorderRadius.circular(radius),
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
        color: Midnight.accent,
      ),
    );
  }
}

extension MenuItemFormat on MenuItem {
  String get priceLabel => catalogPrice(price);
}
