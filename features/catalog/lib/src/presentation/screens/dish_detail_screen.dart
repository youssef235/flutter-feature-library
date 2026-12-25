import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../catalog_config.dart';
import '../cubit/catalog_cubit.dart';
import '../cubit/catalog_state.dart';
import '../widgets/catalog_format.dart';
import '../widgets/dish_detail_widgets.dart';
import '../../catalog_strings.dart';

/// The dish detail screen in the Atelier language: square photo, name,
/// facts, description, the required size, the optional extras and the bar
/// with the live total. Arabic-first RTL, pure UI (rule 12).
class DishDetailScreen extends StatelessWidget {
  const DishDetailScreen({
    super.key,
    this.config = const CatalogConfig(),
    required this.onAdded,
    this.strings,
  });

  final CatalogConfig config;

  /// Null reads the app's own language at build time.
  final CatalogStrings? strings;

  /// Host navigation back after a successful add (the cubit has already
  /// emitted DishAddedToCart).
  final VoidCallback onAdded;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? CatalogStrings.forAppLanguage;
    return ScreenRefresh(
      onRefresh: () => context.read<CatalogCubit>().refresh(),
      color: Midnight.action,
      backgroundColor: Midnight.surface,
      child: BlocBuilder<CatalogCubit, CatalogState>(
        builder: (context, state) {
          final selection = state.selection;
          Widget body;
          if (selection == null) {
            body = Center(
              child: Text(
                s.pickDish,
                style: MidnightType.body.copyWith(color: Midnight.muted),
              ),
            );
          } else {
            final item = selection.item;
            final facts = MidnightType.label.copyWith(
              color: Midnight.muted,
              fontSize: 11,
            );
            body = ListView(
              padding: EdgeInsets.zero,
              children: [
                if (item.imageUrl != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Midnight.placeholder,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Midnight.action.withValues(alpha: .35),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: ContentImage(
                        imageUrl: item.imageUrl,
                        iconKey: item.iconKey,
                        color: Midnight.muted,
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              item.name,
                              style: MidnightType.displayXl.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                height: 1.3,
                                color: Midnight.ink,
                              ),
                            ),
                          ),
                          if (item.badge != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Midnight.action.withValues(alpha: .14),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                item.badge!,
                                style: MidnightType.label.copyWith(
                                  fontSize: 11,
                                  color: Midnight.action,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                          const Spacer(),
                          Semantics(
                            button: true,
                            // Its own node: measured live on the restaurant, the
                            // heart had no boundary and the web tree merged the
                            // dish name, this label and the description into one
                            // button that read «شاورما عربي ضيف شاورما عربي
                            // للمفضلة لحم مشوي، ثومية ومخلل.».
                            container: true,
                            label: state.favoriteIds.contains(item.id)
                                ? s.removeFavourite(item.name)
                                : s.addFavourite(item.name),
                            onTap: () => context
                                .read<CatalogCubit>()
                                .toggleFavorite(item),
                            excludeSemantics: true,
                            child: GestureDetector(
                              key: Key('catalog.heart.${item.id}'),
                              onTap: () => context
                                  .read<CatalogCubit>()
                                  .toggleFavorite(item),
                              behavior: HitTestBehavior.opaque,
                              child: Container(
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: state.favoriteIds.contains(item.id)
                                      ? Midnight.action.withValues(alpha: 0.14)
                                      : Colors.transparent,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  state.favoriteIds.contains(item.id)
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  size: 18,
                                  color: state.favoriteIds.contains(item.id)
                                      ? Midnight.action
                                      : Midnight.muted,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        children: [
                          if (config.showRatings && item.rating != null)
                            Text(
                              '★ ${catalogDigits('${item.rating}')} '
                              '${s.reviews(catalogDigits('${item.ratingCount ?? 0}'))}',
                              style: facts,
                            ),
                          Text(
                            catalogDigits(
                              state.menu?.restaurant.deliveryTime ?? '',
                            ),
                            style: facts,
                          ),
                          if (config.showCalories && item.calories != null)
                            Text(
                              s.calories(catalogDigits('${item.calories}')),
                              style: facts,
                            ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Text(
                        catalogServerText(item.description),
                        style: MidnightType.body.copyWith(
                          fontSize: 11,
                          color: Midnight.muted,
                          height: 1.9,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (item.sizes.isNotEmpty)
                        SizeSelector(
                          strings: s,
                          selection: selection,
                          onSelected: (id) =>
                              context.read<CatalogCubit>().selectSize(id),
                        ),
                      ExtraSelector(
                        strings: s,
                        selection: selection,
                        onToggled: (id) =>
                            context.read<CatalogCubit>().toggleExtra(id),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            );
          }
          return MidnightScaffold(
            tint: MidnightTint.app,
            bottom: selection == null
                ? null
                : AddToCartBar(
                    strings: s,
                    selection: selection,
                    onQuantityChanged: (q) =>
                        context.read<CatalogCubit>().setQuantity(q),
                    onAdd: () {
                      context.read<CatalogCubit>().addToCart();
                      onAdded();
                    },
                  ),
            child: Column(
              children: [
                MidnightAppBar(title: s.dishTitle),
                Expanded(child: body),
              ],
            ),
          );
        },
      ),
    );
  }
}
