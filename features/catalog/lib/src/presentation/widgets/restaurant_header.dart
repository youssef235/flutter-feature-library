import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/menu.dart';
import 'catalog_format.dart';
import '../../catalog_strings.dart';

/// The restaurant block on top of the menu (Atelier, restaurant type): the
/// name, the cuisines and two muted facts, closed by a hairline. No hero
/// photo and no card.
class RestaurantHeader extends StatelessWidget {
  const RestaurantHeader({
    super.key,
    required this.restaurant,
    this.showRating = true,
    this.strings,
  });

  final Restaurant restaurant;

  /// Null reads the app's own language at build time.
  final CatalogStrings? strings;
  final bool showRating;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? CatalogStrings.forAppLanguage;
    final facts = MidnightType.body.copyWith(
      fontSize: 11,
      color: Midnight.muted,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          restaurant.name,
          style: MidnightType.brand.copyWith(color: Midnight.ink),
        ),
        const SizedBox(height: 6),
        Text(
          restaurant.cuisines,
          style: MidnightType.label.copyWith(color: Midnight.muted),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 18,
          runSpacing: 6,
          children: [
            Text(catalogServerText(restaurant.deliveryTime), style: facts),
            Text(
              s.delivery(catalogPrice(restaurant.deliveryFee)),
              style: facts,
            ),
            if (showRating)
              Text(
                '★ ${catalogDigits(restaurant.rating.toStringAsFixed(1)).replaceAll('.', s.decimalSeparator)}'
                ' (${_compact(restaurant.ratingCount, s)})',
                style: facts,
              ),
          ],
        ),
        const SizedBox(height: 14),
        Container(height: 1, color: Midnight.line),
      ],
    );
  }

  static String _compact(int count, CatalogStrings s) => count >= 1000
      ? '${catalogDigits((count / 1000).toStringAsFixed(1)).replaceAll('.', s.decimalSeparator)}k'
      : catalogDigits('$count');
}
