import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../catalog_config.dart';
import '../../domain/entities/menu.dart';
import '../cubit/catalog_cubit.dart';
import '../cubit/catalog_state.dart';
import '../widgets/catalog_format.dart';
import '../widgets/category_tabs.dart';
import '../widgets/menu_item_card.dart';
import '../../catalog_strings.dart';

/// The restaurant menu in the Atelier language: a brand header, the
/// restaurant's facts in one strip, the category rail, the dish grid and the
/// pinned cart bar. Arabic-first RTL, pure UI (rule 12): renders
/// [CatalogState] and forwards taps to the cubit / host navigation.
class MenuScreen extends StatelessWidget {
  const MenuScreen({
    super.key,
    this.config = const CatalogConfig(),
    required this.onItemTap,
    this.cartBar,
    this.headerAction,
  });

  final CatalogConfig config;

  /// Host navigation to the dish detail route; the cubit's selection is
  /// already open when this fires.
  final ValueChanged<String> onItemTap;

  /// Pinned cart summary bar ("عرض السلة — ٣ أصناف"), built by the host
  /// from the cart feature's events (features never import each other,
  /// rule 11).
  final Widget? cartBar;

  /// The host's cart button for the header, with its live count. Null keeps
  /// the header as it was.
  final Widget? headerAction;

  @override
  Widget build(BuildContext context) {
    // The menu is a tab that stays alive, so it re-reads the owner's newest
    // prices whenever it comes back to the front (and after the app returns
    // from the background), and the customer can pull it down by hand.
    return RefreshOnShow(
      onRefresh: () => context.read<CatalogCubit>().refresh(),
      child: MidnightScaffold(
        tint: MidnightTint.app,
        bottom: cartBar,
        child: BlocBuilder<CatalogCubit, CatalogState>(
          builder: (context, state) {
            final inset = AppFrameInsets.of(context, maxWidth: 1120);
            return switch (state.status) {
              CatalogStatus.initial || CatalogStatus.loading => const Center(
                child: CircularProgressIndicator(),
              ),
              CatalogStatus.failure => ErrorRetry(
                message:
                    state.errorMessage ?? CatalogStrings.forAppLanguage.error,
                onRetry: context.read<CatalogCubit>().retry,
              ),
              CatalogStatus.ready => _Ready(
                state: state,
                inset: inset,
                showRating: config.showRatings,
                headerAction: headerAction,
                onItemTap: (id) {
                  context.read<CatalogCubit>().openItem(id);
                  onItemTap(id);
                },
              ),
            };
          },
        ),
      ),
    );
  }
}

class _Ready extends StatelessWidget {
  const _Ready({
    required this.state,
    required this.inset,
    required this.showRating,
    required this.onItemTap,
    this.headerAction,
  });

  final CatalogState state;
  final double inset;
  final bool showRating;
  final ValueChanged<String> onItemTap;
  final Widget? headerAction;

  @override
  Widget build(BuildContext context) {
    final s = CatalogStrings.forAppLanguage;
    final restaurant = state.menu!.restaurant;
    final items = state.sortedItems;
    // The shelves read the whole menu, not the open tab: a discount or a new
    // dish belongs on the home even when the customer is inside a section.
    final discounted = state.discountedItems;
    final fresh = state.newItems;
    final top = state.topRated;
    return Column(
      children: [
        _Header(restaurant: restaurant, action: headerAction),
        Padding(
          padding: EdgeInsets.fromLTRB(inset, 12, inset, 0),
          child: _Facts(
            restaurant: restaurant,
            categories: state.menu!.categories.length,
          ),
        ),
        // A feature that fills this named slot lands here without the catalog
        // importing it (rule 11). The banners strip is one; when nothing fills
        // the slot the restaurant keeps its own delivery strip.
        if (FeatureSlots.widgetFor(context, FeatureSlots.homeTop)
            case final Widget strip)
          Padding(
            padding: EdgeInsets.fromLTRB(inset, 12, inset, 0),
            child: strip,
          )
        else
          Padding(
            padding: EdgeInsets.fromLTRB(inset, 12, inset, 0),
            child: _DefaultBanner(restaurant: restaurant),
          ),
        CategoryTabs(
          categories: state.menu!.categories,
          selectedId: state.selectedCategoryId,
          onSelected: (id) => context.read<CatalogCubit>().selectCategory(id),
          onAll: context.read<CatalogCubit>().selectAll,
          inset: inset,
        ),
        Expanded(
          child: items.isEmpty
              ? (state.isSearching ? const _NoResults() : const _MenuEmpty())
              : PullToRefresh(
                  onRefresh: () => context.read<CatalogCubit>().refresh(),
                  color: Midnight.action,
                  backgroundColor: Midnight.surface,
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      inset,
                      4,
                      inset,
                      MidnightSize.navBar + 16,
                    ),
                    children: [
                      if (state.isSearching) ...[
                        _SectionTitle(s.searchResults),
                        for (final item in items)
                          MenuItemCard(
                            strings: s,
                            item: item,
                            onTap: () => onItemTap(item.id),
                            isFavorite: state.favoriteIds.contains(item.id),
                            onToggleFavorite: () => context
                                .read<CatalogCubit>()
                                .toggleFavorite(item),
                          ),
                      ] else ...[
                        // The home: the owner's offers, what he added lately,
                        // the dishes the customers rate most, then the whole
                        // menu in the order the chips ask for. A section tab
                        // shows its own dishes under the same chips.
                        if (state.isAllCategories) ...[
                          if (discounted.isNotEmpty) ...[
                            _SectionTitle(s.discounts),
                            _DishGrid(
                              items: discounted.take(4).toList(),
                              showRating: showRating,
                              onTap: onItemTap,
                              keyPrefix: 'catalog.deal.',
                              isFavorite: (id) =>
                                  state.favoriteIds.contains(id),
                              onToggleFavorite: (item) => context
                                  .read<CatalogCubit>()
                                  .toggleFavorite(item),
                            ),
                            const SizedBox(height: 18),
                          ],
                          if (fresh.isNotEmpty) ...[
                            _SectionTitle(s.newlyAdded),
                            _DishGrid(
                              items: fresh.take(4).toList(),
                              showRating: showRating,
                              onTap: onItemTap,
                              keyPrefix: 'catalog.new.',
                              isFavorite: (id) =>
                                  state.favoriteIds.contains(id),
                              onToggleFavorite: (item) => context
                                  .read<CatalogCubit>()
                                  .toggleFavorite(item),
                            ),
                            const SizedBox(height: 18),
                          ],
                          if (top.isNotEmpty) ...[
                            _SectionTitle(s.mostOrdered),
                            _DishGrid(
                              items: top.take(2).toList(),
                              showRating: showRating,
                              onTap: onItemTap,
                              keyPrefix: 'catalog.card.',
                              isFavorite: (id) =>
                                  state.favoriteIds.contains(id),
                              onToggleFavorite: (item) => context
                                  .read<CatalogCubit>()
                                  .toggleFavorite(item),
                            ),
                            const SizedBox(height: 18),
                          ],
                          _SectionTitle(s.allSections),
                        ] else
                          _SectionTitle(
                            state.menu!.categories
                                    .where(
                                      (c) => c.id == state.selectedCategoryId,
                                    )
                                    .map((c) => c.name)
                                    .firstOrNull ??
                                s.sections,
                          ),
                        _SortChips(
                          value: state.sort,
                          onChanged: context.read<CatalogCubit>().setSort,
                        ),
                        for (final item in items)
                          MenuItemCard(
                            strings: s,
                            item: item,
                            onTap: () => onItemTap(item.id),
                            isFavorite: state.favoriteIds.contains(item.id),
                            onToggleFavorite: () => context
                                .read<CatalogCubit>()
                                .toggleFavorite(item),
                          ),
                      ],
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

/// The brand block: the restaurant's name over its cuisines, with the one
/// search affordance. No wave, no decoration.
class _Header extends StatelessWidget {
  const _Header({required this.restaurant, this.action});

  final Restaurant restaurant;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: Midnight.brand,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(MidnightAppRadius.header),
          bottomRight: Radius.circular(MidnightAppRadius.header),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      restaurant.name,
                      key: const Key('catalog.brand'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: MidnightType.appBrand.copyWith(
                        color: Midnight.brandInk,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      restaurant.cuisines,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: MidnightType.meta.copyWith(
                        color: Midnight.brandInk.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
              if (action != null) ...[const SizedBox(width: 8), action!],
            ],
          ),
          const SizedBox(height: 12),
          const _SearchField(),
        ],
      ),
    );
  }
}

/// The one search box on the home screen. It types straight into the cubit,
/// so the list under it narrows while the customer types, and the tabs step
/// aside until the box is cleared.
class _SearchField extends StatefulWidget {
  const _SearchField();

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  late final TextEditingController _controller = TextEditingController(
    text: context.read<CatalogCubit>().state.query,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Midnight.brandInk.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(MidnightAppRadius.x10),
      ),
      child: Row(
        children: [
          AppIcon('ui_search', size: 18, color: Midnight.brandInk),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              key: const Key('catalog.searchField'),
              controller: _controller,
              onChanged: context.read<CatalogCubit>().search,
              textInputAction: TextInputAction.search,
              style: MidnightType.meta.copyWith(color: Midnight.brandInk),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: CatalogStrings.forAppLanguage.searchHint,
                hintStyle: MidnightType.meta.copyWith(
                  color: Midnight.brandInk.withValues(alpha: 0.75),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Four facts in one hairline strip: rating, delivery time, delivery fee and
/// the number of sections. Always four cells, so the block never looks empty.
class _Facts extends StatelessWidget {
  const _Facts({required this.restaurant, required this.categories});

  final Restaurant restaurant;
  final int categories;

  @override
  Widget build(BuildContext context) {
    final cells = <({String value, String label})>[
      (
        value: catalogRating(restaurant.rating, restaurant.ratingCount),
        label: CatalogStrings.forAppLanguage.ratingLabel,
      ),
      (
        value: catalogServerText(restaurant.deliveryTime),
        label: CatalogStrings.forAppLanguage.deliveryLabel,
      ),
      (
        value: catalogPrice(restaurant.deliveryFee),
        label: CatalogStrings.forAppLanguage.feeLabel,
      ),
      (
        value: catalogDigits('$categories'),
        label: CatalogStrings.forAppLanguage.sectionsLabel,
      ),
    ];
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: Midnight.surface,
        borderRadius: BorderRadius.circular(MidnightAppRadius.image),
        border: Border.all(color: Midnight.line),
      ),
      child: Row(
        children: [
          for (var i = 0; i < cells.length; i++) ...[
            if (i > 0) Container(width: 1, height: 28, color: Midnight.line),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    cells[i].value,
                    key: Key('catalog.fact.$i'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: MidnightType.cardName.copyWith(color: Midnight.ink),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    cells[i].label,
                    style: MidnightType.meta.copyWith(color: Midnight.muted),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The designed default banner: the app's own colour, the delivery promise
/// and one line of copy. A restaurant that set no banner still opens with a
/// filled strip instead of white space.
class _DefaultBanner extends StatelessWidget {
  const _DefaultBanner({required this.restaurant});

  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('catalog.default_banner'),
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Midnight.tint,
        borderRadius: BorderRadius.circular(MidnightAppRadius.image),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Midnight.brand,
              borderRadius: BorderRadius.circular(MidnightAppRadius.x10),
            ),
            child: AppIcon('ui_bag', size: 20, color: Midnight.brandInk),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  CatalogStrings.forAppLanguage.orderNow(
                    catalogServerText(restaurant.deliveryTime),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: MidnightType.cardName.copyWith(
                    color: Midnight.brandText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  CatalogStrings.forAppLanguage.deliveryCod(
                    catalogPrice(restaurant.deliveryFee),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: MidnightType.meta.copyWith(color: Midnight.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The order chips the store home has ("الفلترة" in the owner's words): the
/// menu's own order, cheapest first, dearest first. Local sorting only, so no
/// extra read reaches the server.
class _SortChips extends StatelessWidget {
  const _SortChips({required this.value, required this.onChanged});

  final CatalogSort value;
  final ValueChanged<CatalogSort> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = CatalogStrings.forAppLanguage;
    final labels = {
      CatalogSort.featured: s.sortFeatured,
      CatalogSort.cheapest: s.sortCheapest,
      CatalogSort.dearest: s.sortDearest,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final entry in labels.entries)
            GestureDetector(
              key: Key('catalog.sort.${entry.key.name}'),
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(entry.key),
              child: Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: entry.key == value ? Midnight.tint : Midnight.surface,
                  borderRadius: BorderRadius.circular(MidnightAppRadius.badge),
                  border: Border.all(
                    color: entry.key == value ? Midnight.action : Midnight.line,
                  ),
                ),
                child: Text(
                  entry.value,
                  style: MidnightType.meta.copyWith(
                    color: entry.key == value
                        ? Midnight.action
                        : Midnight.muted,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: MidnightType.sectionTitle.copyWith(color: Midnight.ink),
      ),
    );
  }
}

/// A shelf of dishes, 12 apart: a square photo (or the designed mark), the
/// name, the rating, the price and the add button. Two columns on a phone,
/// more when there is room.
class _DishGrid extends StatelessWidget {
  const _DishGrid({
    required this.items,
    required this.showRating,
    required this.onTap,
    this.keyPrefix = 'catalog.item.',
    this.isFavorite,
    this.onToggleFavorite,
  });

  final List<MenuItem> items;
  final bool showRating;
  final ValueChanged<String> onTap;
  final String keyPrefix;

  /// Null [onToggleFavorite] hides every heart, so no button is drawn that
  /// cannot work.
  final bool Function(String itemId)? isFavorite;
  final void Function(MenuItem item)? onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 12.0;
        // A phone gets two columns; a wide screen gets more of them. Without
        // this the card keeps stretching and one photo fills a desktop
        // preview, which is not what the design shows on a phone.
        const maxCard = 176.0;
        final columns = box.maxWidth < 2 * maxCard + gap
            ? 2
            : ((box.maxWidth + gap) / (maxCard + gap)).floor();
        final cardWidth = (box.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final item in items)
              SizedBox(
                width: cardWidth,
                child: _DishCard(
                  item: item,
                  width: cardWidth,
                  showRating: showRating,
                  keyPrefix: keyPrefix,
                  isFavorite: isFavorite?.call(item.id) ?? false,
                  onToggleFavorite: onToggleFavorite == null
                      ? null
                      : () => onToggleFavorite!(item),
                  onTap: () => onTap(item.id),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DishCard extends StatelessWidget {
  const _DishCard({
    required this.item,
    required this.width,
    required this.showRating,
    required this.onTap,
    this.keyPrefix = 'catalog.item.',
    this.isFavorite = false,
    this.onToggleFavorite,
  });

  final MenuItem item;
  final double width;
  final bool showRating;
  final VoidCallback onTap;
  final String keyPrefix;
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final rating = item.rating ?? 0;
    final showStars = showRating && rating >= 0.5;
    // Measured on the live restaurant template: the card reached the tree as
    // a plain group of text with no button role, so a screen reader could not
    // open the dish at all. The name lives on the node, the inner heart and
    // plus keep their own nodes below it.
    return Semantics(
      button: true,
      label: CatalogStrings.forAppLanguage.open(item.name),
      onTap: onTap,
      child: GestureDetector(
        key: Key('$keyPrefix${item.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Midnight.surface,
            borderRadius: BorderRadius.circular(MidnightAppRadius.card),
            border: Border.all(color: Midnight.line),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  DishMedia(item: item, width: width, height: width, radius: 0),
                  if (item.discountPercent != null || item.badge != null)
                    PositionedDirectional(
                      top: 8,
                      start: 8,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (item.discountPercent != null) ...[
                            Container(
                              height: 22,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Midnight.action,
                                borderRadius: BorderRadius.circular(
                                  MidnightAppRadius.badge,
                                ),
                              ),
                              child: Text(
                                CatalogStrings.forAppLanguage.discount(
                                  catalogDigits('${item.discountPercent}'),
                                ),
                                style: MidnightType.badge.copyWith(
                                  color: Midnight.brandInk,
                                ),
                              ),
                            ),
                            if (item.badge != null) const SizedBox(width: 4),
                          ],
                          if (item.badge != null)
                            Container(
                              height: 22,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Midnight.brand,
                                borderRadius: BorderRadius.circular(
                                  MidnightAppRadius.badge,
                                ),
                              ),
                              child: Text(
                                item.badge!,
                                style: MidnightType.badge.copyWith(
                                  color: Midnight.brandInk,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (onToggleFavorite != null)
                    PositionedDirectional(
                      top: 8,
                      end: 8,
                      child: Semantics(
                        button: true,
                        label: isFavorite
                            ? CatalogStrings.forAppLanguage.removeFavourite(
                                item.name,
                              )
                            : CatalogStrings.forAppLanguage.addFavourite(
                                item.name,
                              ),
                        onTap: onToggleFavorite,
                        excludeSemantics: true,
                        child: GestureDetector(
                          key: Key('catalog.cardheart.${item.id}'),
                          onTap: onToggleFavorite,
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            width: 30,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isFavorite
                                  ? Midnight.surface
                                  : const Color(0xCC0F172A),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              size: 16,
                              color: isFavorite
                                  ? Midnight.action
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  PositionedDirectional(
                    bottom: 8,
                    start: 8,
                    child: Semantics(
                      button: true,
                      label: CatalogStrings.forAppLanguage.addToCart(item.name),
                      onTap: onTap,
                      excludeSemantics: true,
                      child: GestureDetector(
                        key: Key('catalog.add.${item.id}'),
                        onTap: onTap,
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          width: 30,
                          height: 30,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Midnight.action.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                            border: Border.all(color: Midnight.line),
                          ),
                          child: AppIcon(
                            'ui_plus',
                            size: 15,
                            color: Midnight.action,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 9, 10, 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 36,
                      child: Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: MidnightType.cardName.copyWith(
                          color: Midnight.ink,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      height: 14,
                      child: showStars
                          ? Text(
                              catalogRating(rating, item.ratingCount ?? 0),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: MidnightType.meta.copyWith(
                                color: Midnight.muted,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(height: 5),
                    DishPrice(item: item, large: true),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One dish across the full width: a wide designed media block, then the
/// name, the description, the price and the add button. The regime for a
/// menu with three dishes or fewer.

/// The empty category block

/// The empty category block: two lines, no illustration, no card.
/// What the list says when the search box holds a word nothing matches.
class _NoResults extends StatelessWidget {
  const _NoResults();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              CatalogStrings.forAppLanguage.noSuchItem,
              textAlign: TextAlign.center,
              style: MidnightType.sectionTitle.copyWith(color: Midnight.ink),
            ),
            const SizedBox(height: 6),
            Text(
              CatalogStrings.forAppLanguage.tryOtherWord,
              textAlign: TextAlign.center,
              style: MidnightType.meta.copyWith(color: Midnight.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuEmpty extends StatelessWidget {
  const _MenuEmpty();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              CatalogStrings.forAppLanguage.emptySection,
              textAlign: TextAlign.center,
              style: MidnightType.sectionTitle.copyWith(color: Midnight.ink),
            ),
            const SizedBox(height: 6),
            Text(
              CatalogStrings.forAppLanguage.tryOtherSection,
              textAlign: TextAlign.center,
              style: MidnightType.meta.copyWith(color: Midnight.muted),
            ),
          ],
        ),
      ),
    );
  }
}
