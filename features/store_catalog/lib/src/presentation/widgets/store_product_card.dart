import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_product.dart';
import 'store_format.dart';

/// The designs' product card (s1 grid / s3 listing): tile, optional
/// discount and جديد badges, heart, name, price + strikethrough old price,
/// rating.
class StoreProductCard extends StatelessWidget {
  const StoreProductCard({super.key, required this.product, this.onTap});

  final StoreProduct product;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest
              .withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 66,
                  decoration: BoxDecoration(
                    color: Colors.deepPurple.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Center(
                      child: Icon(Icons.shopping_bag_outlined,
                          color: Colors.deepPurple, size: 26)),
                ),
                if (product.discountPercent != null)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                          '-${arabicDigits('${product.discountPercent}')}٪',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800)),
                    ),
                  ),
                if (product.isNew)
                  Positioned(
                    top: 4,
                    left: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.deepPurple,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: const Text('جديد',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 7),
            Text(product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(children: [
                      TextSpan(
                          text: formatPrice(product.price),
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Colors.deepPurple)),
                      if (product.oldPrice != null)
                        TextSpan(
                            text: '  ${formatPrice(product.oldPrice!)}',
                            style: TextStyle(
                                fontSize: 9,
                                color:
                                    theme.textTheme.bodySmall?.color,
                                decoration:
                                    TextDecoration.lineThrough)),
                    ]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.star, size: 11, color: Colors.amber),
                Text(' ${arabicDigits(product.rating.toStringAsFixed(1))}',
                    style: TextStyle(
                        fontSize: 9.5,
                        color: theme.textTheme.bodySmall?.color)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
