import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_product.dart';
import '../../store_catalog_strings.dart';
import '../../store_catalog_config.dart';
import '../../store_catalog_feature.dart';
import '../cubit/store_catalog_cubit.dart';
import '../widgets/store_format.dart';
import '../widgets/store_sign_in_prompt.dart';
import 'store_categories_screen.dart';
import 'store_listing_screen.dart';
import 'store_search_screen.dart';
import 'store_product_screen.dart';

/// The store home in the approved "أتيليه" language: a full-bleed hero with
/// the headline over the photo, a hairline service strip, a category row, then
/// the sections. Photography and type carry the page; there are no cards, no
/// rounded images and no shadows. Pure UI (rule 12): the template's bottom nav
/// belongs to the host shell, not this feature.
class StoreHomeScreen extends StatefulWidget {
  const StoreHomeScreen({
    super.key,
    required this.config,
    this.cartCount,
    this.onAddToCart,
    this.onEmptyStoreAction,
    this.homeEntry,
    this.strings,
    this.searchHint,
  });

  /// Null reads the app's own language at build time.
  final StoreCatalogStrings? strings;

  final StoreCatalogConfig config;

  /// The host's way to the page where the owner adds the store's first
  /// product, when this is a preview of the owner's own app. Null leaves the
  /// customer-facing empty state exactly as it is: a customer has no such
  /// page, so the button only exists where it really goes somewhere.
  final VoidCallback? onEmptyStoreAction;

  /// A card the host drops into the home, under the categories: the app's own
  /// entry (the prescription, for a pharmacy). Null draws nothing.
  final WidgetBuilder? homeEntry;

  /// The host's word for what the search bar finds: a pharmacy sells medicine,
  /// not pieces and brands. Null keeps [storeSearchHintFallback].
  final String? searchHint;

  /// The host's cart count; null keeps the icon bare.
  final ValueListenable<int>? cartCount;

  /// The host's add-to-cart. Null draws no button on the card.
  final void Function(StoreProduct product)? onAddToCart;

  @override
  State<StoreHomeScreen> createState() => _StoreHomeScreenState();
}

/// The three orders the reference's chip row offers. Local only: it sorts what
/// the page already holds, it never asks the server for a second list.
enum _Sort { featured, cheapest, dearest }

class _StoreHomeScreenState extends State<StoreHomeScreen> {
  _Sort _sort = _Sort.featured;

  StoreCatalogConfig get config => widget.config;
  ValueListenable<int>? get cartCount => widget.cartCount;
  void Function(StoreProduct)? get onAddToCart => widget.onAddToCart;

  List<StoreProduct> _sorted(List<StoreProduct> items) => switch (_sort) {
    _Sort.featured => items,
    _Sort.cheapest => [...items]..sort((a, b) => a.price.compareTo(b.price)),
    _Sort.dearest => [...items]..sort((a, b) => b.price.compareTo(a.price)),
  };

  void _openListing(BuildContext context, StoreCategory category) {
    final cubit = context.read<StoreCatalogCubit>();
    cubit.openCategory(category);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            BlocProvider.value(value: cubit, child: const StoreListingScreen()),
      ),
    );
  }

  /// "عرض الكل" on the newest row: every product in the store, sorted.
  void _openAll(BuildContext context) {
    final cubit = context.read<StoreCatalogCubit>();
    cubit.openAll();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            BlocProvider.value(value: cubit, child: const StoreListingScreen()),
      ),
    );
  }

  void _openProduct(BuildContext context, String productId) {
    final cubit = context.read<StoreCatalogCubit>();
    cubit.openProduct(productId);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            BlocProvider.value(value: cubit, child: const StoreProductScreen()),
      ),
    );
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: context.read<StoreCatalogCubit>(),
          child: screen,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings ?? StoreCatalogStrings.forAppLanguage;
    return ScreenRefresh(
      onRefresh: () => context.read<StoreCatalogCubit>().refresh(),
      color: Midnight.action,
      backgroundColor: Midnight.surface,
      child: MidnightScaffold(
        tint: MidnightTint.app,
        child: BlocBuilder<StoreCatalogCubit, StoreCatalogState>(
          builder: (context, state) {
            final home = state.home;
            if (home == null) {
              if (state.status == StoreCatalogStatus.failure) {
                return ErrorRetry(
                  message: state.errorMessage ?? s.error,
                  onRetry: context.read<StoreCatalogCubit>().retry,
                );
              }
              return const Center(child: CircularProgressIndicator());
            }
            final storeName =
                StoreCatalogFeature.storeNameOverride ?? home.storeName;
            // The newest row: the server's own new items, else the featured
            // picks, else the newest listing. Nothing is invented to fill it.
            final hero = _HeroData.of(home, s);
            final heroProductId = hero?.productId;
            List<StoreProduct> withoutHero(List<StoreProduct> items) =>
                heroProductId == null
                ? items
                : [
                    for (final p in items)
                      if (p.id != heroProductId) p,
                  ];
            // Every product the home bundle carries, once each. A store with
            // one or two products has no hero (see _HeroData.of), so this is
            // what fills the page instead of a single big photo.
            final homeProducts = <String, StoreProduct>{
              for (final p in [
                ...home.newProducts,
                ...home.featuredProducts,
                ...home.flashProducts,
              ])
                p.id: p,
            };
            final newest = withoutHero(
              home.newProducts.isNotEmpty
                  ? home.newProducts
                  : homeProducts.isNotEmpty
                  ? homeProducts.values.toList()
                  : state.latestProducts,
            );
            final shownIds = {for (final p in newest) p.id};
            final flash = [
              for (final p in withoutHero(home.flashProducts))
                if (!shownIds.contains(p.id)) p,
            ];
            final heading = home.newProducts.isNotEmpty ? s.newest : s.products;
            final list = ListView(
              padding: EdgeInsets.zero,
              children: [
                _Bar(
                  storeName: storeName,
                  s: s,
                  cartCount: cartCount,
                  searchHint: widget.searchHint,
                  onSearch: () => _push(context, const StoreSearchScreen()),
                  // The bag opens the cart the host supplied (rule 11: the
                  // catalog never imports the cart). It used to open the
                  // categories, so the cart was unreachable from the home.
                  // The route has to exist on screen, not only in the
                  // cubit: a preview whose feature list leaves the cart out
                  // still carried `/store-cart`, so the bag drew and its tap
                  // went nowhere (30 Dec 2026). The shell answers.
                  onCart: switch (context.read<StoreCatalogCubit>().cartRoute) {
                    final String route
                        when AvailableRoutes.has(context, route) =>
                      () => Navigator.of(context).pushNamed(route),
                    _ => null,
                  },
                ),
                // A feature that fills this named slot lands here without the
                // catalog importing it (rule 11). The banners strip is one.
                if (FeatureSlots.widgetFor(context, FeatureSlots.homeTop)
                    case final Widget strip)
                  strip,
                if (hero != null)
                  _Hero(
                    data: hero,
                    // A hero that is one product opens that product; only a
                    // banner with no product behind it falls back to the
                    // categories.
                    onTap: () {
                      final id = hero.productId;
                      if (id != null) {
                        _openProduct(context, id);
                      } else {
                        _push(context, const StoreCategoriesScreen());
                      }
                    },
                  ),
                if (home.categories.isNotEmpty) ...[
                  const SizedBox(height: MidnightSpace.x4),
                  _CategoryRow(
                    s: s,
                    categories: home.categories,
                    // A category circle shows the owner's own category photo,
                    // else the first real product photo inside it. Never a
                    // picture nothing in the store backs.
                    products: homeProducts.values.toList(),
                    onAll: () => _openAll(context),
                    onPick: (c) => _openListing(context, c),
                  ),
                  if (widget.homeEntry != null) ...[
                    const SizedBox(height: MidnightSpace.x3),
                    widget.homeEntry!(context),
                  ],
                  const SizedBox(height: MidnightSpace.x3),
                  _SortChips(
                    value: _sort,
                    s: s,
                    onChanged: (v) => setState(() => _sort = v),
                  ),
                ],
                if (newest.isNotEmpty) ...[
                  const SizedBox(height: MidnightSpace.section),
                  _SectionHeader(
                    title: heading,
                    s: s,
                    onSeeAll: () => _openAll(context),
                  ),
                  const SizedBox(height: MidnightSpace.x3),
                  _Grid(
                    s: s,
                    categoryIcons: {
                      for (final c in home.categories) c.id: c.iconKey,
                    },
                    onAdd: onAddToCart,
                    products: _sorted(newest),
                    // The row never opens half empty: a store with one new
                    // item shows its other products beside it, not a gap.
                    fill: [
                      for (final p in homeProducts.values)
                        if (!shownIds.contains(p.id)) p,
                    ],
                    favoriteIds: state.favoriteIds,
                    canFavorite: context.read<StoreCatalogCubit>().canFavorite,
                    onProduct: (p) => _openProduct(context, p.id),
                    onFavorite: (p) {
                      final cubit = context.read<StoreCatalogCubit>();
                      if (!cubit.toggleFavorite(p)) {
                        showFavoriteSignInPrompt(
                          context,
                          signInRoute: cubit.signInRoute,
                        );
                      }
                    },
                  ),
                ] else if (hero == null)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: MidnightSpace.x4,
                      vertical: MidnightSpace.x8,
                    ),
                    child: widget.onEmptyStoreAction == null
                        ? EmptyState(
                            icon: Icons.storefront_outlined,
                            title: s.emptyTitle,
                            message: s.emptyMessage,
                            hint: s.emptyHint,
                          )
                        : EmptyState(
                            keyName: 'store_home.empty',
                            icon: Icons.storefront_outlined,
                            title: s.emptyOwnerTitle,
                            message: s.emptyOwnerHint,
                            actionLabel: s.emptyOwnerAction,
                            onAction: widget.onEmptyStoreAction,
                          ),
                  ),
                if (config.flashSaleEnabled && flash.isNotEmpty) ...[
                  const SizedBox(height: MidnightSpace.section),
                  _SectionHeader(title: s.flashOffers, s: s),
                  const SizedBox(height: MidnightSpace.x3),
                  _Rail(
                    s: s,
                    categoryIcons: {
                      for (final c in home.categories) c.id: c.iconKey,
                    },
                    onAdd: onAddToCart,
                    products: flash,
                    favoriteIds: state.favoriteIds,
                    canFavorite: context.read<StoreCatalogCubit>().canFavorite,
                    onProduct: (p) => _openProduct(context, p.id),
                    onFavorite: (p) {
                      final cubit = context.read<StoreCatalogCubit>();
                      if (!cubit.toggleFavorite(p)) {
                        showFavoriteSignInPrompt(
                          context,
                          signInRoute: cubit.signInRoute,
                        );
                      }
                    },
                  ),
                ],
                const SizedBox(height: MidnightSpace.x8),
              ],
            );
            return AppFrame(child: list);
          },
        ),
      ),
    );
  }
}

/// What the hero shows: the dashboard banner when there is one, else the
/// newest product the store actually has. No stock headline is written in.
final class _HeroData {
  const _HeroData({
    required this.imageUrl,
    required this.iconKey,
    required this.kicker,
    required this.title,
    required this.cta,
    required this.productId,
  });

  final String? imageUrl;
  final String? iconKey;
  final String kicker;
  final String title;
  final String cta;

  /// The product whose photo fills the hero; it leaves the sections below.
  final String? productId;

  /// The hero is always a full-bleed photo: the dashboard banner when there is
  /// one, else the newest product the store actually has, with its own photo,
  /// name and brand. That product then leaves the sections below so the same
  /// thing is never shown twice.
  static _HeroData? of(StoreHome home, StoreCatalogStrings s) {
    final banner = home.banner;
    if (banner != null) {
      return _HeroData(
        imageUrl: banner.imageUrl,
        iconKey: null,
        kicker: AppMoney.serverText(banner.subtitle),
        title: AppMoney.serverText(
          banner.title.isEmpty ? home.storeName : banner.title,
        ),
        cta: AppMoney.serverText(
          banner.ctaLabel.isEmpty ? s.discoverCollection : banner.ctaLabel,
        ),
        productId: null,
      );
    }
    final products = <String, StoreProduct>{
      for (final p in [
        ...home.newProducts,
        ...home.flashProducts,
        ...home.featuredProducts,
      ])
        p.id: p,
    };
    // A store that has only one or two products used to get no hero at all,
    // so the page opened with nothing above the grid. The built-in banner
    // takes that place: the store's own name on the placeholder surface,
    // pointing at the categories. A dashboard banner still wins above, and a
    // real product hero still wins below.
    if (products.length < 3) {
      // An empty store keeps its empty state: a banner over nothing is a
      // promise the page cannot keep.
      if (products.isEmpty) return null;
      return _HeroData(
        imageUrl: null,
        iconKey: null,
        kicker: '',
        title: home.storeName.isEmpty ? s.store : home.storeName,
        cta: s.browseCategories,
        productId: null,
      );
    }
    final first = products.values.first;
    return _HeroData(
      imageUrl: first.imageUrl,
      iconKey: first.iconKey,
      kicker: AppMoney.serverText(first.brand),
      title: AppMoney.serverText(first.name),
      // The hero is this product, so the link says so.
      cta: s.seeProduct,
      productId: first.id,
    );
  }
}

/// The app bar: the store's name at the leading edge, search and cart at the
/// trailing one, 52 tall, a hairline underneath.
/// The brand header: the owner's own colour, a shallow wave along its bottom
/// edge, the store's name and the bag, and the search field inside it. This is
/// the block that stops the home opening on a bare white page.
/// The app header, exactly the reference's block: the owner's colour, 150
/// tall (44 status + 48 top row + 44 search + 14), bottom corners 16, the
/// store's name at 17/600 in white, a 36-square bag, and the search field.
class _Bar extends StatelessWidget {
  const _Bar({
    required this.storeName,
    required this.onSearch,
    required this.onCart,
    required this.s,
    this.cartCount,
    this.searchHint,
  });

  final StoreCatalogStrings s;

  final String storeName;

  /// The host's word for what the search bar finds; null keeps the fallback.
  final String? searchHint;
  final ValueListenable<int>? cartCount;
  final VoidCallback onSearch;

  /// Null when the app has no cart route: the bag is not drawn, because a
  /// button that opens nothing is worse than no button.
  final VoidCallback? onCart;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    // The host's word for the bar is platform copy: a pharmacy's
    // «دور على دوا أو منتج» is the template's, not the owner's, so an English
    // app reads it in English. A word the dictionary does not know passes
    // through exactly as it came.
    final wanted = searchHint ?? storeSearchHintFallback;
    // The dictionary's whole-sentence answer, or the caller's own words
    // untouched: a hint it has not learned yet must not come out half
    // translated.
    final hint = PlatformText.known(wanted) ?? wanted;
    return Container(
      decoration: BoxDecoration(
        color: Midnight.brand,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(MidnightAppRadius.header),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(
        MidnightSpace.x4,
        0,
        MidnightSpace.x4,
        14,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: top + 48,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    storeName,
                    key: const Key('store_home.brand'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: MidnightType.appBrand.copyWith(
                      color: Midnight.brandInk,
                    ),
                  ),
                ),
                const SizedBox(width: MidnightSpace.x2),
                if (onCart != null)
                  ValueListenableBuilder<int>(
                    valueListenable: cartCount ?? ValueNotifier<int>(0),
                    builder: (context, count, _) => _BarIcon(
                      iconKey: 'ui_bag',
                      onTap: onCart!,
                      keyName: 'home.cart',
                      badge: count,
                      // The badge is a number on its own; a screen reader said
                      // «١» for the bag. The name says what the button opens.
                      semanticLabel: count > 0
                          ? '${s.cart}, ${s.cartPieces(arabicDigits('$count'))}'
                          : s.cart,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: MidnightSpace.x2),
          // Measured live: the search bar reached the tree as plain text
          // inside the header group — no role, no hint that it opens search,
          // so a reader could not find it. The clinic's is a named button.
          Semantics(
            button: true,
            // The action's name, not the bar's placeholder: a reader hears
            // what the button does («ابحث في المتجر»), the eye reads the hint.
            label: s.searchHint,
            child: GestureDetector(
              key: const Key('home.search'),
              behavior: HitTestBehavior.opaque,
              onTap: onSearch,
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Midnight.surface,
                  borderRadius: BorderRadius.circular(MidnightAppRadius.image),
                ),
                child: Row(
                  children: [
                    AppIcon('ui_search', size: 20, color: Midnight.muted),
                    const SizedBox(width: MidnightSpace.x2),
                    // Expanded and ellipsised: the English hint is longer than
                    // the Arabic one and overflowed the 44px bar at 390 wide.
                    Expanded(
                      child: Text(
                        hint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: MidnightType.searchHint.copyWith(
                          color: Midnight.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A 36-square button on the brand header: a 20 line icon, white, with the
/// host's live count as a small white pill. Nothing at zero.
class _BarIcon extends StatelessWidget {
  const _BarIcon({
    required this.iconKey,
    required this.onTap,
    required this.keyName,
    this.badge = 0,
    this.semanticLabel,
  });

  final String iconKey;
  final VoidCallback onTap;
  final String keyName;
  final int badge;

  /// What the button does, for a screen reader. Null keeps the children's own
  /// semantics.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final icon = GestureDetector(
      key: Key(keyName),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 36,
        height: 36,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Midnight.brandInk.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(MidnightAppRadius.x10),
              ),
              child: Center(
                child: AppIcon(iconKey, size: 20, color: Midnight.brandInk),
              ),
            ),
            if (badge > 0)
              PositionedDirectional(
                top: -4,
                start: -4,
                child: Container(
                  key: const Key('home.cart.count'),
                  constraints: const BoxConstraints(minWidth: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  height: 16,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Midnight.brandInk,
                    borderRadius: BorderRadius.circular(MidnightAppRadius.pill),
                  ),
                  child: Text(
                    arabicDigits('$badge'),
                    style: MidnightType.badge.copyWith(
                      height: 1,
                      color: Midnight.brand,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    final label = semanticLabel;
    if (label == null) return icon;
    return Semantics(
      container: true,
      button: true,
      label: label,
      excludeSemantics: true,
      child: icon,
    );
  }
}

/// The strip under the header, 44 tall: the owner's own banner as a coupon
/// line when there is one, else the product the page is pointing at. The
/// reference drops the full-bleed banner, so this is a line, not a picture
/// wall, and it only ever carries data the store has.
class _Hero extends StatelessWidget {
  const _Hero({required this.data, required this.onTap});

  final _HeroData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const Key('store_home.hero'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Midnight.tint,
          borderRadius: BorderRadius.circular(MidnightAppRadius.image),
        ),
        child: Row(
          children: [
            AppIcon('ui_ticket', size: 20, color: Midnight.brandText),
            const SizedBox(width: MidnightSpace.x2),
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      AppMoney.serverText(data.title),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: MidnightType.cardName.copyWith(
                        color: Midnight.brandText,
                      ),
                    ),
                  ),
                  if (data.kicker.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        data.kicker,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: MidnightType.meta.copyWith(
                          color: Midnight.brandText,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: MidnightSpace.x2),
            Text(
              data.cta,
              key: const Key('store.banner.cta'),
              style: MidnightType.meta.copyWith(
                fontWeight: FontWeight.w600,
                color: Midnight.brandText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The category strip: a 54 circle and its name at 11 under it. The circle
/// holds the owner's own category photo, else the first real product photo in
/// that category, else the designed line mark on the field surface. The strip
/// scrolls; it is never cut in two rows and never drops a category to fit.
class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.categories,
    required this.products,
    required this.onAll,
    required this.onPick,
    this.s,
  });

  /// Null reads the app's own language.
  final StoreCatalogStrings? s;

  final List<StoreCategory> categories;
  final List<StoreProduct> products;
  final VoidCallback onAll;
  final void Function(StoreCategory) onPick;

  String? _photo(StoreCategory c) {
    final own = c.imageUrl;
    if (own != null && own.isNotEmpty) return own;
    for (final p in products) {
      if (p.categoryId == c.id && (p.imageUrl ?? '').isNotEmpty) {
        return p.imageUrl;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final first = products.isEmpty ? null : products.first.imageUrl;
    return SizedBox(
      height: 84,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: MidnightSpace.x4),
        children: [
          _CategoryItem(
            label: (s ?? StoreCatalogStrings.forAppLanguage).all,
            imageUrl: first,
            iconKey: 'catalog',
            onTap: onAll,
          ),
          for (final c in categories)
            _CategoryItem(
              label: AppMoney.serverText(c.name),
              imageUrl: _photo(c),
              iconKey: c.iconKey,
              onTap: () => onPick(c),
            ),
        ],
      ),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  const _CategoryItem({
    required this.label,
    required this.imageUrl,
    required this.iconKey,
    required this.onTap,
  });

  final String label;
  final String? imageUrl;
  final String? iconKey;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: Key('home.category.$label'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: 14),
        child: SizedBox(
          width: 58,
          child: Column(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Midnight.field,
                ),
                clipBehavior: Clip.antiAlias,
                child: ContentImage(
                  imageUrl: imageUrl,
                  iconKey: iconKey,
                  color: Midnight.muted,
                  iconSize: 22,
                  width: 54,
                  height: 54,
                ),
              ),
              const SizedBox(height: 6),
              // One line, shrunk to fit the tile: «مستلزمات أطفال» and
              // «فيتامينات ومكملات» read whole at a smaller size instead of
              // being cut to «مستلزمات أ…». Scaling down keeps the strip's
              // fixed height, so nothing overflows.
              SizedBox(
                width: 54,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: MidnightType.meta.copyWith(color: Midnight.ink),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The filter row under the circles: 34 tall, the active chip in the brand's
/// 10% tint with the brand text. Three real orders over the products this page
/// already holds; it never asks the server for a second list.
class _SortChips extends StatelessWidget {
  const _SortChips({
    required this.value,
    required this.onChanged,
    required this.s,
  });

  final StoreCatalogStrings s;

  final _Sort value;
  final ValueChanged<_Sort> onChanged;

  Map<_Sort, String> get _labels => {
    _Sort.featured: s.sortFeatured,
    _Sort.cheapest: s.sortCheapest,
    _Sort.dearest: s.sortDearest,
  };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: MidnightSpace.x4),
        children: [
          for (final e in _labels.entries)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: MidnightSpace.x2),
              child: GestureDetector(
                key: Key('home.sort.${e.key.name}'),
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(e.key),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: e.key == value ? Midnight.tint : Colors.transparent,
                    borderRadius: BorderRadius.circular(
                      MidnightAppRadius.image,
                    ),
                    border: Border.all(
                      color: e.key == value ? Midnight.tint : Midnight.line,
                    ),
                  ),
                  child: Text(
                    e.value,
                    style: MidnightType.chip.copyWith(
                      fontWeight: e.key == value
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: e.key == value ? Midnight.brandText : Midnight.ink,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A section heading: 14.5/600, with either the countdown or "عرض الكل".
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.onSeeAll, this.s});

  /// Null reads the app's own language.
  final StoreCatalogStrings? s;

  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: MidnightSpace.x4),
      child: Row(
        children: [
          Text(
            title,
            style: MidnightType.sectionTitle.copyWith(color: Midnight.ink),
          ),
          const Spacer(),
          if (onSeeAll != null)
            GestureDetector(
              key: const Key('store_home.see_all'),
              behavior: HitTestBehavior.opaque,
              onTap: onSeeAll,
              child: Text(
                (s ?? StoreCatalogStrings.forAppLanguage).seeAll,
                style: MidnightType.meta.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Midnight.brandText,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The flash offers as a horizontal rail of 172-wide cards.
class _Rail extends StatelessWidget {
  const _Rail({
    this.s,
    required this.products,
    required this.categoryIcons,
    required this.onAdd,
    required this.favoriteIds,
    required this.onProduct,
    required this.onFavorite,
    required this.canFavorite,
  });

  final List<StoreProduct> products;

  /// Null reads the app's own language.
  final StoreCatalogStrings? s;

  /// Department id -> its glyph key, so a card with no photo can borrow it.
  final Map<String, String?> categoryIcons;

  /// The rest of the catalogue, in order, used only to fill the last row.
  final void Function(StoreProduct)? onAdd;
  final Set<String> favoriteIds;
  final void Function(StoreProduct) onProduct;
  final void Function(StoreProduct) onFavorite;

  /// Whether the app has a favourites screen at all.
  final bool canFavorite;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MidnightSize.railCard + 108,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: MidnightSpace.x4),
        itemCount: products.length,
        separatorBuilder: (_, __) => const SizedBox(width: MidnightSpace.x3),
        itemBuilder: (_, i) => SizedBox(
          width: MidnightSize.railCard,
          child: _ProductCard(
            s: s,
            product: products[i],
            categoryIconKey: categoryIcons[products[i].categoryId],
            onAdd: _addFromCard(
              context,
              products[i],
              onAdd: onAdd,
              onProduct: onProduct,
              s: s,
            ),
            isFavorite: favoriteIds.contains(products[i].id),
            onTap: () => onProduct(products[i]),
            // The heart appears only when the app has a favourites screen:
            // otherwise it is a button that does nothing.
            onFavorite: canFavorite ? () => onFavorite(products[i]) : null,
          ),
        ),
      ),
    );
  }
}

/// True when a card's + has to open the product instead of adding it. Only a
/// size blocks: it decides what is actually prepared (and can move stock),
/// while a colour is a preference the line carries and the customer can
/// change from the cart or the product page. Blocking on colour too would
/// leave the store with no quick-add at all.
bool _choosesVariant(StoreProduct p) => p.sizes.isNotEmpty;

/// A card's + cannot pick a size. A product that has sizes opens its page
/// instead of dropping a line the shop cannot fulfil: measured on the live
/// store, the cart held «تيشيرت أوفرسايز × ٣» with no size next to
/// «مقاس M — أسود × ٢». Everything else adds straight away.
VoidCallback? _addFromCard(
  BuildContext context,
  StoreProduct p, {
  required void Function(StoreProduct)? onAdd,
  required void Function(StoreProduct) onProduct,
  StoreCatalogStrings? s,
}) {
  if (onAdd == null) return null;
  if (!_choosesVariant(p)) return () => onAdd(p);
  final strings = s ?? StoreCatalogStrings.forAppLanguage;
  return () {
    onProduct(p);
    ScaffoldMessenger.maybeOf(
      context,
    )?.showSnackBar(SnackBar(content: Text(strings.pickSizeAndColor)));
  };
}

/// The two-column grid of the newest items.
class _Grid extends StatelessWidget {
  const _Grid({
    this.s,
    required this.products,
    required this.fill,
    required this.categoryIcons,
    required this.onAdd,
    required this.favoriteIds,
    required this.onProduct,
    required this.onFavorite,
    required this.canFavorite,
  });

  final List<StoreProduct> products;

  /// Null reads the app's own language.
  final StoreCatalogStrings? s;

  /// Department id -> its glyph key, so a card with no photo can borrow it.
  final Map<String, String?> categoryIcons;

  /// The rest of the catalogue, in order, used only to fill the last row.
  final List<StoreProduct> fill;
  final void Function(StoreProduct)? onAdd;
  final Set<String> favoriteIds;
  final void Function(StoreProduct) onProduct;
  final void Function(StoreProduct) onFavorite;

  /// Whether the app has a favourites screen at all.
  final bool canFavorite;

  @override
  Widget build(BuildContext context) {
    // A card is one column wide whatever the number of products: a lone
    // product stretched across the row reads as a banner, not a card.
    return LayoutBuilder(
      builder: (context, box) {
        // Wide screens get more columns instead of two stretched cards.
        final width = box.maxWidth;
        final columns = width >= 1200
            ? 5
            : width >= 900
            ? 4
            : width >= 620
            ? 3
            : 2;
        // The cards line up with the section heading above them: the page
        // gutter, not the screen edge.
        // The height is the square photo plus the text block, so the card
        // hugs its content instead of leaving a dead strip at the bottom.
        // Two name lines are reserved; the price sits under them.
        final cardWidth =
            (width - MidnightSpace.x4 * 2 - (columns - 1) * MidnightSpace.x3) /
            columns;
        final textHeight = MediaQuery.textScalerOf(context).scale(106);
        final shown = [...products];
        for (final p in fill) {
          if (shown.length >= columns) break;
          if (shown.any((x) => x.id == p.id)) continue;
          shown.add(p);
        }
        return GridView(
          padding: const EdgeInsets.symmetric(horizontal: MidnightSpace.x4),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 22,
            crossAxisSpacing: 12,
            mainAxisExtent: cardWidth + textHeight,
          ),
          children: [
            for (final p in shown)
              _ProductCard(
                s: s,
                product: p,
                categoryIconKey: categoryIcons[p.categoryId],
                onAdd: _addFromCard(
                  context,
                  p,
                  onAdd: onAdd,
                  onProduct: onProduct,
                  s: s,
                ),
                isFavorite: favoriteIds.contains(p.id),
                onTap: () => onProduct(p),
                // No heart without a favourites screen to open.
                onFavorite: canFavorite ? () => onFavorite(p) : null,
              ),
          ],
        );
      },
    );
  }
}

/// One product, the reference's card, to the pixel: a 1:1 photo with the
/// card's 14 corner, the discount pill at 22/6 over the top-right, the heart
/// in a 30 white circle top-left, the name at 13/600 in two fixed lines, the
/// real rating at 11, the price at 15/700 in the brand and the old price
/// struck beside it. No border, no shadow: the card is the surface itself.
class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    this.categoryIconKey,
    required this.isFavorite,
    this.onAdd,
    required this.onTap,
    this.onFavorite,
    this.s,
  });

  /// Null reads the app's own language.
  final StoreCatalogStrings? s;

  final StoreProduct product;

  /// The department's glyph, for a product that ships without a picture.
  final String? categoryIconKey;
  final bool isFavorite;

  /// The host's add-to-cart; null draws no button.
  final VoidCallback? onAdd;
  final VoidCallback onTap;

  /// Null draws no heart: a store with no favourites screen must not offer a
  /// heart that saves into a list nobody can open (measured on the pharmacy,
  /// whose app has no favourites feature — the heart did nothing at all).
  final VoidCallback? onFavorite;

  @override
  Widget build(BuildContext context) {
    final t = s ?? StoreCatalogStrings.forAppLanguage;
    final discount = product.discountPercent;
    final oldPrice = product.oldPrice;
    final hasDiscount =
        (discount ?? 0) > 0 && oldPrice != null && oldPrice > product.price;
    // The card opens its product, so it has to say that out loud: a bare
    // GestureDetector is a group with no role, and the web's accessibility
    // tree then showed no way to open the product at all.
    return Semantics(
      button: true,
      label: '${product.name} · ${formatPrice(product.price)}',
      child: GestureDetector(
        key: Key('store_card.${product.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Midnight.surface,
            borderRadius: BorderRadius.circular(MidnightAppRadius.card),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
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
                        iconSize: 22,
                      ),
                    ),
                    if (hasDiscount)
                      PositionedDirectional(
                        top: 8,
                        end: 8,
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
                            t.discount(arabicDigits('${discount ?? 0}')),
                            style: MidnightType.badge.copyWith(
                              color: Midnight.brandInk,
                            ),
                          ),
                        ),
                      ),
                    if (onAdd != null)
                      PositionedDirectional(
                        bottom: 8,
                        start: 8,
                        child: Semantics(
                          button: true,
                          // A sized product opens its page from here, so the
                          // button says that instead of promising a cart line
                          // the shop cannot fulfil.
                          // The product's name rides on the button too: every
                          // card's plus otherwise said «أضف للسلة» and named
                          // no product.
                          label: _choosesVariant(product)
                              ? t.pickSizeAndColorFor(product.name)
                              : t.addToCartFor(product.name),
                          // Its own node: without the boundary the card's
                          // name and price were read into this button too.
                          container: true,
                          excludeSemantics: true,
                          child: GestureDetector(
                            key: Key('store_card.add.${product.id}'),
                            behavior: HitTestBehavior.opaque,
                            onTap: onAdd,
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: Midnight.surface.withValues(alpha: 0.94),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: AppIcon(
                                  'ui_plus',
                                  size: 15,
                                  color: Midnight.brandText,
                                  semanticLabel: _choosesVariant(product)
                                      ? t.pickSizeAndColor
                                      : t.addToCart,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (onFavorite != null)
                      PositionedDirectional(
                        top: 8,
                        start: 8,
                        child: Semantics(
                          button: true,
                          // The product's name rides on the heart: every card's
                          // heart otherwise announced the same words.
                          label: isFavorite
                              ? t.removeFromFavoritesFor(product.name)
                              : t.addToFavoritesFor(product.name),
                          // Its own node, like the add button: otherwise the
                          // card's name and price were read into the heart.
                          container: true,
                          excludeSemantics: true,
                          child: GestureDetector(
                            key: Key('store_card.heart.${product.id}'),
                            behavior: HitTestBehavior.opaque,
                            onTap: onFavorite,
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: Midnight.surface.withValues(alpha: 0.92),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: AppIcon(
                                  isFavorite ? 'ui_heart_filled' : 'ui_heart',
                                  size: 16,
                                  color: isFavorite
                                      ? Midnight.brandText
                                      : Midnight.ink,
                                  semanticLabel: isFavorite
                                      ? t.removeFromFavorites
                                      : t.addToFavorites,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(9, 10, 11, 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // The card's own label already carries the name and the
                    // price. Measured live, the rows below were merged into it
                    // too and a reader heard «ساعة لونا كلاسيك · ٢٬٨٩٩ ج.م»
                    // twice over.
                    ExcludeSemantics(
                      child: SizedBox(
                        height: 36,
                        child: Text(
                          AppMoney.serverText(product.name),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: MidnightType.cardName.copyWith(
                            color: Midnight.ink,
                          ),
                        ),
                      ),
                    ),
                    if (product.rating > 0 && product.ratingCount > 0) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          AppIcon(
                            'ui_star',
                            size: 14,
                            color: Midnight.brandText,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            // One decimal, Arabic separator: a rating under 1
                            // must never print as a bare zero.
                            arabicDigits(
                              product.rating.toStringAsFixed(1),
                            ).replaceAll('.', t.decimalSeparator),
                            style: MidnightType.meta.copyWith(
                              color: Midnight.ink,
                              fontFeatures: MidnightType.tabular,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              '(${arabicDigits('${product.ratingCount}')})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: MidnightType.meta.copyWith(
                                color: Midnight.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 5),
                    ExcludeSemantics(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            formatAmount(product.price),
                            style: MidnightType.price.copyWith(
                              color: Midnight.action,
                              fontFeatures: MidnightType.tabular,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            AppMoney.currency.shownSymbol,
                            style: MidnightType.badge.copyWith(
                              fontWeight: FontWeight.w500,
                              color: Midnight.brandText,
                            ),
                          ),
                          if (hasDiscount) ...[
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                formatAmount(oldPrice),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: MidnightType.meta.copyWith(
                                  color: Midnight.muted,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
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
