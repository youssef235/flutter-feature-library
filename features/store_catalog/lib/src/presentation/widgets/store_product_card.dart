import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_product.dart';
import 'store_format.dart';

Color get _violet => MidnightTint.violet.acc;

/// Icon for a product tile, derived from its category.
IconData storeProductIcon(StoreProduct p) {
  final id = p.categoryId;
  if (id.contains('shoes')) return Icons.snowshoeing;
  if (id.contains('clothes')) return Icons.checkroom;
  if (id.contains('bags')) return Icons.shopping_bag_outlined;
  if (id.contains('mobile')) return Icons.smartphone;
  if (id.contains('electronics')) {
    return p.name.contains('ساعة') ? Icons.watch_outlined : Icons.headphones;
  }
  if (id.contains('accessor')) return Icons.watch_outlined;
  return Icons.shopping_bag_outlined;
}

String storeCategoryName(String id) {
  if (id.contains('shoes')) return 'أحذية';
  if (id.contains('clothes')) return 'ملابس';
  if (id.contains('accessor')) return 'إكسسوارات';
  if (id.contains('bags')) return 'شنط';
  if (id.contains('electronics')) return 'إلكترونيات';
  if (id.contains('mobile')) return 'موبايلات';
  return id;
}

IconData storeCategoryIcon(String id) {
  if (id.contains('shoes')) return Icons.snowshoeing;
  if (id.contains('clothes')) return Icons.checkroom;
  if (id.contains('accessor')) return Icons.watch_outlined;
  if (id.contains('bags')) return Icons.shopping_bag_outlined;
  if (id.contains('electronics')) return Icons.headphones;
  return Icons.smartphone;
}

/// The designs' product card (s1 grid / s3 listing). Pure UI (rule 12).
class StoreProductCard extends StatelessWidget {
  const StoreProductCard({super.key, required this.product, this.onTap});

  final StoreProduct product;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 18,
      onTap: onTap,
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
                height: 74,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: MidnightTint.violet.acc.withValues(alpha: 0.078),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Center(
                  child: Icon(
                    storeProductIcon(product),
                    color: _violet,
                    size: 34,
                  ),
                ),
              ),
              PositionedDirectional(
                top: 6,
                start: 6,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: const Color(0x66000000),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    Icons.favorite_border,
                    size: 13,
                    color: Midnight.label,
                  ),
                ),
              ),
              if (product.discountPercent != null)
                PositionedDirectional(
                  top: 6,
                  end: 6,
                  child: _Badge(
                    '-${arabicDigits('${product.discountPercent}')}٪',
                    const Color(0xFFEF4444),
                    Colors.white,
                  ),
                ),
              if (product.isNew && product.discountPercent == null)
                PositionedDirectional(
                  top: 6,
                  end: 6,
                  child: _Badge('جديد', _violet, MidnightTint.violet.ink),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Midnight.ink,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                formatPrice(product.price),
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  color: _violet,
                ),
              ),
              if (product.oldPrice != null) ...[
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    formatPrice(product.oldPrice!),
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 8.5,
                      color: Midnight.muted,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              Icon(Icons.star_rounded, size: 11, color: MidnightTint.amber.acc),
              const SizedBox(width: 2),
              Text(
                arabicDigits(product.rating.toStringAsFixed(1)),
                style: TextStyle(fontSize: 9.5, color: Midnight.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text, this.bg, this.fg);
  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(7),
    ),
    child: Text(
      text,
      style: TextStyle(color: fg, fontSize: 9, fontWeight: FontWeight.w800),
    ),
  );
}
