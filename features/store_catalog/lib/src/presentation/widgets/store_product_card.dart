import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_product.dart';
import 'store_format.dart';

Color get _violet => MidnightTint.violet.acc;

/// The designs' product card (s1 grid / s3 listing). Pure UI (rule 12).
class StoreProductCard extends StatelessWidget {
  const StoreProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.isFavorite = false,
    this.onFavorite,
  });

  final StoreProduct product;
  final VoidCallback? onTap;
  final bool isFavorite;

  /// Null hides the interaction (heart stays a plain indicator).
  final VoidCallback? onFavorite;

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
                clipBehavior: Clip.antiAlias,
                child: ContentImage(
                  imageUrl: product.imageUrl,
                  iconKey: product.iconKey,
                  color: _violet,
                ),
              ),
              PositionedDirectional(
                top: 6,
                start: 6,
                child: GestureDetector(
                  key: Key('store_card.heart.${product.id}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: onFavorite,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: const Color(0x66000000),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      size: 13,
                      color: isFavorite ? _violet : Midnight.label,
                    ),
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
