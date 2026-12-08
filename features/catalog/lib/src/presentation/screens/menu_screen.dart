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
  });

  final CatalogConfig config;

  /// Host navigation to the dish detail route; the cubit's selection is
  /// already open when this fires.
  final ValueChanged<String> onItemTap;

  /// Pinned cart summary bar ("عرض السلة — ٣ أصناف"), built by the host
  /// from the cart feature's events (features never import each other,
  /// rule 11).
  final Widget? cartBar;

  @override
  Widget build(BuildContext context) {
    return MidnightScaffold(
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
              message: state.errorMessage ?? 'حصلت مشكلة',
              onRetry: context.read<CatalogCubit>().retry,
            ),
            CatalogStatus.ready => _Ready(
              state: state,
              inset: inset,
              showRating: config.showRatings,
              onItemTap: (id) {
                context.read<CatalogCubit>().openItem(id);
                onItemTap(id);
              },
            ),
          };
        },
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
  });

  final CatalogState state;
  final double inset;
  final bool showRating;
  final ValueChanged<String> onItemTap;

  @override
  Widget build(BuildContext context) {
    final restaurant = state.menu!.restaurant;
    final items = state.visibleItems;
    // The shelves read the whole menu, not the open tab: a discount or a new
    // dish belongs on the home even when the customer is inside a section.
    final all = state.menu!.items;
    final discounted = all
        .where((i) => i.originalPrice != null && i.originalPrice! > i.price)
        .toList();
    // The menu arrives in the owner's order, newest last, so the tail of the
    // list is what was added most recently. The API sends no creation date
    // yet, so this is order, not a timestamp.
    final newest = all.reversed.take(2).toList();
    return Column(
      children: [
        _Header(restaurant: restaurant),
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
          inset: inset,
        ),
        Expanded(
          child: items.isEmpty
              ? (state.isSearching ? const _NoResults() : const _MenuEmpty())
              : ListView(
                  padding: EdgeInsets.fromLTRB(
                    inset,
                    4,
                    inset,
                    MidnightSize.navBar + 16,
                  ),
                  children: [
                    if (state.isSearching) ...[
                      _SectionTitle('نتائج البحث'),
                      for (final item in items)
                        MenuItemCard(
                          item: item,
                          onTap: () => onItemTap(item.id),
                        ),
                    ] else if (all.length > 3) ...[
                      if (discounted.isNotEmpty) ...[
                        _SectionTitle('خصومات'),
                        _DishGrid(
                          items: discounted.take(2).toList(),
                          showRating: showRating,
                          onTap: onItemTap,
                          keyPrefix: 'catalog.deal.',
                        ),
                        const SizedBox(height: 18),
                      ],
                      _SectionTitle('أضيف حديثًا'),
                      _DishGrid(
                        items: newest,
                        showRating: showRating,
                        onTap: onItemTap,
                        keyPrefix: 'catalog.new.',
                      ),
                      const SizedBox(height: 18),
                      _SectionTitle('الأكثر طلبًا'),
                      _DishGrid(
                        items: items.take(2).toList(),
                        showRating: showRating,
                        onTap: onItemTap,
                        keyPrefix: 'catalog.card.',
                      ),
                      const SizedBox(height: 18),
                      _SectionTitle('كل الأصناف'),
                      for (final item in items)
                        MenuItemCard(
                          item: item,
                          onTap: () => onItemTap(item.id),
                        ),
                    ] else ...[
                      _SectionTitle('الأصناف'),
                      for (final item in items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _WideDishCard(
                            item: item,
                            showRating: showRating,
                            onTap: () => onItemTap(item.id),
                          ),
                        ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

/// The brand block: the restaurant's name over its cuisines, with the one
/// search affordance. No wave, no decoration.
class _Header extends StatelessWidget {
  const _Header({required this.restaurant});

  final Restaurant restaurant;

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
                hintText: 'دوّر على صنف',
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
        label: 'التقييم',
      ),
      (value: restaurant.deliveryTime, label: 'التوصيل'),
      (value: catalogPrice(restaurant.deliveryFee), label: 'رسوم'),
      (value: catalogDigits('$categories'), label: 'أقسام'),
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
                  'اطلب دلوقتي ووصلك في ${restaurant.deliveryTime}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: MidnightType.cardName.copyWith(
                    color: Midnight.brandText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'توصيل ${catalogPrice(restaurant.deliveryFee)} · دفع عند الاستلام',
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

/// Two columns, 12 apart, one card per dish: a square photo (or the designed
/// mark), the name, the rating, the price and the add button.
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

class _DishGrid extends StatelessWidget {
  const _DishGrid({
    required this.items,
    required this.showRating,
    required this.onTap,
    this.keyPrefix = 'catalog.item.',
  });

  final List<MenuItem> items;
  final bool showRating;
  final ValueChanged<String> onTap;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 12.0;
        final cardWidth = (box.maxWidth - gap) / 2;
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
  });

  final MenuItem item;
  final double width;
  final bool showRating;
  final VoidCallback onTap;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final rating = item.rating ?? 0;
    final showStars = showRating && rating >= 0.5;
    return GestureDetector(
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
                if (item.badge != null)
                  PositionedDirectional(
                    top: 8,
                    start: 8,
                    child: Container(
                      height: 22,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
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
                  ),
                PositionedDirectional(
                  bottom: 8,
                  start: 8,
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
                  Text(
                    catalogPrice(item.price),
                    maxLines: 1,
                    style: MidnightType.price.copyWith(color: Midnight.action),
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

/// One dish across the full width: a wide designed media block, then the
/// name, the description, the price and the add button. The regime for a
/// menu with three dishes or fewer.
class _WideDishCard extends StatelessWidget {
  const _WideDishCard({
    required this.item,
    required this.showRating,
    required this.onTap,
  });

  final MenuItem item;
  final bool showRating;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rating = item.rating ?? 0;
    final showStars = showRating && rating >= 0.5;
    final description = item.description.trim();
    return GestureDetector(
      key: Key('catalog.item.${item.id}'),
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
                LayoutBuilder(
                  builder: (context, box) => DishMedia(
                    item: item,
                    width: box.maxWidth,
                    height: 132,
                    radius: 0,
                  ),
                ),
                if (item.badge != null)
                  PositionedDirectional(
                    top: 8,
                    start: 8,
                    child: Container(
                      height: 22,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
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
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    // r2 numbers, kept on the photo card (decision: the
                    // photos stay, the type sizes come from the reference).
                    style: MidnightType.cardName.copyWith(
                      color: Midnight.ink,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: MidnightType.meta.copyWith(
                        color: Midnight.muted,
                        fontSize: 9.5,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (showStars) ...[
                        Text(
                          catalogRating(rating, item.ratingCount ?? 0),
                          style: MidnightType.meta.copyWith(
                            color: Midnight.muted,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        catalogPrice(item.price),
                        style: MidnightType.price.copyWith(
                          color: Midnight.action,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        key: Key('catalog.add.${item.id}'),
                        onTap: onTap,
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Midnight.action.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Midnight.line),
                          ),
                          child: AppIcon(
                            'ui_plus',
                            size: 14,
                            color: Midnight.action,
                          ),
                        ),
                      ),
                    ],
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
              'مفيش صنف بالاسم ده.',
              textAlign: TextAlign.center,
              style: MidnightType.sectionTitle.copyWith(color: Midnight.ink),
            ),
            const SizedBox(height: 6),
            Text(
              'جرّب كلمة تانية أو امسح البحث',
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
              'لسه مفيش أصناف في القسم ده.',
              textAlign: TextAlign.center,
              style: MidnightType.sectionTitle.copyWith(color: Midnight.ink),
            ),
            const SizedBox(height: 6),
            Text(
              'جرّب قسم تاني',
              textAlign: TextAlign.center,
              style: MidnightType.meta.copyWith(color: Midnight.muted),
            ),
          ],
        ),
      ),
    );
  }
}
