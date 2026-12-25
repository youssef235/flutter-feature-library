import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/menu.dart';
import 'catalog_format.dart';
import '../../catalog_strings.dart';

/// One dish row (Atelier, restaurant type): name, description, price, a
/// 64px photo only when the dish has one, and a 30px outline square with
/// "+". Rows are separated by a hairline, never boxed in a card.
class MenuItemCard extends StatelessWidget {
  const MenuItemCard({
    super.key,
    required this.item,
    required this.onTap,
    this.isFavorite = false,
    this.onToggleFavorite,
    this.strings,
  });

  final MenuItem item;

  /// Null reads the app's own language at build time.
  final CatalogStrings? strings;
  final VoidCallback onTap;

  /// Whether the signed-in customer has hearted this dish. Null
  /// [onToggleFavorite] hides the heart, so no button is drawn that cannot
  /// work (rule 11: the host wires the favorites feature).
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? CatalogStrings.forAppLanguage;
    // The server's words; only the digits follow the app's language.
    final description = catalogServerText(item.description).trim();
    // The home's dish row: measured live on the restaurant template, it
    // reached the tree as a plain group of text with no button role, so a
    // reader could not open the dish, and its two icons had no names.
    return Semantics(
      button: true,
      label: s.open(item.name),
      onTap: onTap,
      child: GestureDetector(
        key: Key('catalog.item.${item.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    DishMedia(item: item, width: 76, height: 76),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: MidnightType.cardName.copyWith(
                              color: Midnight.ink,
                            ),
                          ),
                          if (description.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              description,
                              style: MidnightType.meta.copyWith(
                                color: Midnight.muted,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          const SizedBox(height: 5),
                          DishPrice(item: item),
                        ],
                      ),
                    ),
                    if (onToggleFavorite != null) ...[
                      const SizedBox(width: 6),
                      Semantics(
                        button: true,
                        label: isFavorite
                            ? s.removeFavourite(item.name)
                            : s.addFavourite(item.name),
                        onTap: onToggleFavorite,
                        excludeSemantics: true,
                        child: GestureDetector(
                          key: Key('catalog.heart.${item.id}'),
                          onTap: onToggleFavorite,
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            width: 30,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isFavorite
                                  ? Midnight.action.withValues(alpha: 0.14)
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              size: 17,
                              color: isFavorite
                                  ? Midnight.action
                                  : Midnight.muted,
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(width: 6),
                    Semantics(
                      button: true,
                      label: s.addToCart(item.name),
                      onTap: onTap,
                      excludeSemantics: true,
                      child: GestureDetector(
                        key: Key('catalog.rowadd.${item.id}'),
                        onTap: onTap,
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          width: 30,
                          height: 30,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Midnight.action.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Midnight.action.withValues(alpha: 0.35),
                            ),
                          ),
                          child: AppIcon(
                            'ui_plus',
                            size: 15,
                            color: Midnight.action,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(height: 1, color: Midnight.line),
            ],
          ),
        ),
      ),
    );
  }
}
