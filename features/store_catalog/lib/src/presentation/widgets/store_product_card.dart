import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_product.dart';
import 'store_format.dart';

/// The Atelier product card (home rail, listing, favorites): a square image, a
/// square badge, the name and the price. No card surface, no radius, no
/// shadow. Pure UI (rule 12).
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
    final discount = product.discountPercent;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    color: Midnight.placeholder,
                    child: ContentImage(
                      imageUrl: product.imageUrl,
                      iconKey: product.iconKey,
                      color: Midnight.muted,
                    ),
                  ),
                  if (product.isNew || (discount ?? 0) > 0)
                    PositionedDirectional(
                      top: MidnightSpace.x2,
                      start: MidnightSpace.x2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: MidnightSpace.x2,
                          vertical: MidnightSpace.x1,
                        ),
                        color: Midnight.bg,
                        child: Text(
                          product.isNew
                              ? 'جديد'
                              : '\u200F-${arabicDigits('$discount')}٪',
                          style: MidnightType.label.copyWith(
                            color: Midnight.ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  if (onFavorite != null)
                    PositionedDirectional(
                      top: 0,
                      end: 0,
                      child: GestureDetector(
                        key: Key('store_card.heart.${product.id}'),
                        behavior: HitTestBehavior.opaque,
                        onTap: onFavorite,
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            size: 17,
                            color: isFavorite ? Midnight.accent : Midnight.ink,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: MidnightSpace.x2 + 2),
          Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
          ),
          const SizedBox(height: MidnightSpace.x1),
          Row(
            children: [
              Text(
                formatAmount(product.price),
                style: MidnightType.bodyStrong.copyWith(
                  color: Midnight.ink,
                  fontFeatures: MidnightType.tabular,
                ),
              ),
              const SizedBox(width: 3),
              Text(
                'ج.م',
                style: MidnightType.micro.copyWith(
                  color: Midnight.muted,
                  letterSpacing: 0,
                  fontSize: 9.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
