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
