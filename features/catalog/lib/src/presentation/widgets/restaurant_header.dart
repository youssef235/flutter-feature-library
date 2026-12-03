import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/menu.dart';
import 'catalog_format.dart';

/// The restaurant banner on top of the menu screen (design r2): hero
/// strip plus the info card with name, cuisines, rating, delivery time
/// and fee. Pure UI (rule 12).
class RestaurantHeader extends StatelessWidget {
  const RestaurantHeader({
    super.key,
    required this.restaurant,
    this.showRating = true,
  });

  final Restaurant restaurant;
  final bool showRating;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Stack(
        children: [
          Container(
            height: 104,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: MidnightTint.amber.acc.withValues(alpha: 0.333),
              ),
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Color(0xFF4A2C0E), Color(0xFF1F1408)],
              ),
            ),
            alignment: Alignment.topCenter,
            padding: const EdgeInsets.only(top: 14),
            child: Icon(
              Icons.lunch_dining,
              size: 50,
              color: MidnightTint.amber.acc,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 70, left: 12, right: 12),
            child: GlassCard(
              color: const Color(0xFF111626),
              radius: 18,
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: MidnightTint.amber.acc.withValues(alpha: 0.149),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      Icons.kebab_dining,
                      size: 22,
                      color: MidnightTint.amber.acc,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${restaurant.name} — ${restaurant.cuisines}',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Midnight.onDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 10,
                          runSpacing: 2,
                          children: [
                            if (showRating)
                              Text(
                                '★ ${catalogDigits(restaurant.rating.toString())} (${_compact(restaurant.ratingCount)})',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Midnight.onDarkMuted,
                                ),
                              ),
                            Text(
                              catalogDigits(restaurant.deliveryTime),
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Midnight.onDarkMuted,
                              ),
                            ),
                            Text(
                              'توصيل ${catalogPrice(restaurant.deliveryFee)}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Midnight.onDarkMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _compact(int count) => count >= 1000
      ? '${catalogDigits((count / 1000).toStringAsFixed(1)).replaceAll('.', '٫')}k'
      : catalogDigits('$count');
}
