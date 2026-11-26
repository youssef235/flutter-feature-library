import 'package:material_ui/material_ui.dart';

import '../../domain/entities/menu.dart';

/// The restaurant banner on top of the menu screen (design r2): name,
/// cuisines, rating, delivery time and fee. Pure UI (rule 12).
class RestaurantHeader extends StatelessWidget {
  const RestaurantHeader({super.key, required this.restaurant, this.showRating = true});

  final Restaurant restaurant;
  final bool showRating;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(restaurant.name, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(restaurant.cuisines, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            children: [
              if (showRating)
                _MetaChip(
                    icon: Icons.star,
                    label:
                        '${restaurant.rating} (${_compact(restaurant.ratingCount)})'),
              _MetaChip(icon: Icons.schedule, label: restaurant.deliveryTime),
              _MetaChip(
                  icon: Icons.delivery_dining,
                  label: 'توصيل ${restaurant.deliveryFee.toStringAsFixed(0)} ج'),
            ],
          ),
        ],
      ),
    );
  }

  static String _compact(int count) =>
      count >= 1000 ? '${(count / 1000).toStringAsFixed(1)}k' : '$count';
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
