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
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.3),
                      radius: 1.0,
                      colors: [
                        MidnightTint.violet.acc.withValues(alpha: 0.26),
                        MidnightTint.violet.acc.withValues(alpha: 0.06),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14),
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
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: const Color(0x66000000),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        size: 17,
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
                      'خصم ${arabicDigits('${product.discountPercent}')}٪',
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
                // The rating rides the image, so the title and the price row
                // keep their full width.
                PositionedDirectional(
                  bottom: 6,
                  start: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xE6FFFFFF),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 12,
                          color: MidnightTint.amber.acc,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          arabicDigits(product.rating.toStringAsFixed(1)),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Midnight.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Midnight.ink,
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        formatPrice(product.price),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: _violet,
                        ),
                      ),
                      if (product.oldPrice != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          formatPrice(product.oldPrice!),
                          style: TextStyle(
                            fontSize: 11,
                            color: Midnight.muted,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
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
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(7),
    ),
    child: Text(
      text,
      style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w800),
    ),
  );
}
