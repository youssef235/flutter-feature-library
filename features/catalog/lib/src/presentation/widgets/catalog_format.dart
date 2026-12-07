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
        gradient: RadialGradient(
          radius: 1.0,
          colors: [
            MidnightTint.amber.acc.withValues(alpha: 0.34),
            MidnightTint.amber.acc.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(size * .27),
      ),
      clipBehavior: Clip.antiAlias,
      child: ContentImage(
        imageUrl: imageUrl,
        iconKey: iconKey,
        iconSize: size * .52,
        color: MidnightTint.amber.acc,
      ),
    );
  }
}

extension MenuItemFormat on MenuItem {
  String get priceLabel => catalogPrice(price);
}
