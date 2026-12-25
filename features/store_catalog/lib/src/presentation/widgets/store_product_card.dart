import '../../store_catalog_strings.dart';
import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_product.dart';
import 'store_badge.dart';
import 'store_format.dart';

/// The Atelier product card (home rail, listing, favorites): a square image, a
/// square badge, the name and the price. No card surface, no radius, no
/// shadow. Pure UI (rule 12).
class StoreProductCard extends StatelessWidget {
  const StoreProductCard({
    super.key,
    required this.product,
    this.categoryIconKey,
    this.onTap,
    this.isFavorite = false,
    this.onFavorite,
  });

  final StoreProduct product;

  /// The department's glyph, for a product that ships without a picture.
  final String? categoryIconKey;
  final VoidCallback? onTap;
  final bool isFavorite;

  /// Null hides the interaction (heart stays a plain indicator).
  final VoidCallback? onFavorite;

  @override
  Widget build(BuildContext context) {
    final t = StoreCatalogStrings.forAppLanguage;
    final discount = product.discountPercent;
    // Measured live: the card's tap target reached the tree as a nameless
    // button under a named group, so a reader heard the name and then a
    // button with nothing to say.
    return Semantics(
      button: true,
      label: t.openProduct(product.name, formatPrice(product.price)),
      child: GestureDetector(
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
                      // The palette's own tint, not a grey hole: an item with no
                      // photo still looks drawn, in the template's colour.
                      color: Midnight.action.withValues(alpha: 0.06),
                      child: ContentImage(
                        imageUrl: product.imageUrl,
                        iconKey: product.iconKey,
                        categoryIconKey: categoryIconKey,
                        color: Midnight.action,
                      ),
                    ),
                    if (product.isNew || (discount ?? 0) > 0)
                      PositionedDirectional(
                        top: MidnightSpace.x2,
                        start: MidnightSpace.x2,
                        child: StoreBadge(
                          isNew: product.isNew,
                          discountPercent: discount,
                        ),
                      ),
                    if (onFavorite != null)
                      PositionedDirectional(
                        top: 0,
                        end: 0,
                        child: Semantics(
                          button: true,
                          // The name is on the button: a grid of hearts all
                          // saying «ضيف للمفضلة» tells a reader nothing about
                          // which product they are about to save.
                          label: isFavorite
                              ? t.removeFromFavoritesFor(product.name)
                              : t.addToFavoritesFor(product.name),
                          excludeSemantics: true,
                          child: GestureDetector(
                            key: Key('store_card.heart.${product.id}'),
                            behavior: HitTestBehavior.opaque,
                            onTap: onFavorite,
                            child: SizedBox(
                              width: 44,
                              height: 44,
                              child: Icon(
                                isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                size: 17,
                                color: isFavorite
                                    ? Midnight.action
                                    : Midnight.ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: MidnightSpace.x2 + 2),
            // The card's own label already carries the name and the price.
            // Measured live, the two text rows were merged into it as well and
            // a reader heard «ساعة لونا كلاسيك · ٢٬٨٩٩ ج.م» twice over.
            ExcludeSemantics(
              child: Text(
                AppMoney.serverText(product.name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
              ),
            ),
            const SizedBox(height: MidnightSpace.x1),
            ExcludeSemantics(
              child: Row(
                children: [
                  Text(
                    formatAmount(product.price),
                    style: MidnightType.bodyStrong.copyWith(
                      color: Midnight.action,
                      fontFeatures: MidnightType.tabular,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Text(
                    AppMoney.currency.shownSymbol,
                    style: MidnightType.micro.copyWith(
                      color: Midnight.muted,
                      letterSpacing: 0,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
