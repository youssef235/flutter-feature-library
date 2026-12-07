import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_product.dart';
import '../../store_catalog_config.dart';
import '../../store_catalog_feature.dart';
import '../cubit/store_catalog_cubit.dart';
import '../widgets/store_badge.dart';
import '../widgets/store_format.dart';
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
  const StoreHomeScreen({super.key, required this.config, this.cartCount});

  final StoreCatalogConfig config;

  /// The host's cart count; null keeps the icon bare.
  final ValueListenable<int>? cartCount;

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
    return MidnightScaffold(
      tint: MidnightTint.app,
      child: BlocBuilder<StoreCatalogCubit, StoreCatalogState>(
        builder: (context, state) {
          final home = state.home;
          if (home == null) {
            if (state.status == StoreCatalogStatus.failure) {
              return ErrorRetry(
                message: state.errorMessage ?? 'حصل خطأ',
                onRetry: context.read<StoreCatalogCubit>().retry,
              );
            }
            return const Center(child: CircularProgressIndicator());
          }
          final storeName =
              StoreCatalogFeature.storeNameOverride ?? home.storeName;
          // The newest row: the server's own new items, else the featured
          // picks, else the newest listing. Nothing is invented to fill it.
          final hero = _HeroData.of(home);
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
          final heading = home.newProducts.isNotEmpty
              ? 'وصل حديثًا'
              : 'المنتجات';
          final list = ListView(
            padding: EdgeInsets.zero,
            children: [
              _Bar(
                storeName: storeName,
                cartCount: cartCount,
                onSearch: () => _push(context, const StoreSearchScreen()),
                // The bag opens the cart the host supplied (rule 11: the
                // catalog never imports the cart). It used to open the
                // categories, so the cart was unreachable from the home.
                onCart: () {
                  final route = context.read<StoreCatalogCubit>().cartRoute;
                  if (route != null) Navigator.of(context).pushNamed(route);
                },
              ),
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
                  categories: home.categories,
                  // A category circle shows the owner's own category photo,
                  // else the first real product photo inside it. Never a
                  // picture nothing in the store backs.
                  products: homeProducts.values.toList(),
                  onAll: () => _openAll(context),
                  onPick: (c) => _openListing(context, c),
                ),
                const SizedBox(height: MidnightSpace.x3),
                _SortChips(
                  value: _sort,
                  onChanged: (v) => setState(() => _sort = v),
                ),
              ],
              if (newest.isNotEmpty) ...[
                const SizedBox(height: MidnightSpace.section),
                _SectionHeader(
                  title: heading,
                  onSeeAll: () => _openAll(context),
                ),
                const SizedBox(height: MidnightSpace.x3),
                _Grid(
                  products: _sorted(newest),
                  favoriteIds: state.favoriteIds,
                  onProduct: (p) => _openProduct(context, p.id),
                  onFavorite: (p) =>
                      context.read<StoreCatalogCubit>().toggleFavorite(p),
                ),
              ] else if (hero == null)
                const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: MidnightSpace.gutter,
                    vertical: MidnightSpace.x8,
                  ),
                  child: EmptyState(
                    icon: Icons.storefront_outlined,
                    title: 'لسه مفيش منتجات',
                    message: 'المتجر لسه بيجهّز أول منتجاته.',
                    hint: 'ارجع تاني قريب، أو اتفرج على الأقسام فوق.',
                  ),
                ),
              if (config.flashSaleEnabled && flash.isNotEmpty) ...[
                const SizedBox(height: MidnightSpace.section),
                const _SectionHeader(title: 'عروض الفلاش'),
                const SizedBox(height: MidnightSpace.x3),
                _Rail(
                  products: flash,
                  favoriteIds: state.favoriteIds,
                  onProduct: (p) => _openProduct(context, p.id),
                  onFavorite: (p) =>
                      context.read<StoreCatalogCubit>().toggleFavorite(p),
                ),
              ],
              const SizedBox(height: MidnightSpace.x8),
            ],
          );
          return AppFrame(child: list);
        },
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
  static _HeroData? of(StoreHome home) {
    final banner = home.banner;
    if (banner != null) {
      return _HeroData(
        imageUrl: banner.imageUrl,
        iconKey: null,
        kicker: banner.subtitle,
        title: banner.title.isEmpty ? home.storeName : banner.title,
        cta: banner.ctaLabel.isEmpty ? 'اكتشف المجموعة' : banner.ctaLabel,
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
        title: home.storeName.isEmpty ? 'المتجر' : home.storeName,
        cta: 'تصفّح الأقسام',
        productId: null,
      );
    }
    final first = products.values.first;
    return _HeroData(
      imageUrl: first.imageUrl,
      iconKey: first.iconKey,
      kicker: first.brand,
      title: first.name,
      // The hero is this product, so the link says so.
      cta: 'شوف المنتج',
      productId: first.id,
    );
  }
}

/// The app bar: the store's name at the leading edge, search and cart at the
/// trailing one, 52 tall, a hairline underneath.
/// The brand header: the owner's own colour, a shallow wave along its bottom
/// edge, the store's name and the bag, and the search field inside it. This is
/// the block that stops the home opening on a bare white page.
class _Bar extends StatelessWidget {
  const _Bar({
    required this.storeName,
    required this.onSearch,
    required this.onCart,
    this.cartCount,
  });

  final String storeName;
  final ValueListenable<int>? cartCount;
  final VoidCallback onSearch;
  final VoidCallback onCart;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return ClipPath(
      clipper: const _HeaderWave(),
      child: Container(
        color: Midnight.accent,
        padding: EdgeInsets.fromLTRB(
          MidnightSpace.gutter,
          top + MidnightSpace.x3,
          MidnightSpace.gutter,
          MidnightSpace.x6,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    storeName,
                    key: const Key('store_home.brand'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: MidnightType.brand.copyWith(
                      color: Midnight.bg,
                      fontSize: 21,
                    ),
                  ),
                ),
                const SizedBox(width: MidnightSpace.x2),
                ValueListenableBuilder<int>(
                  valueListenable: cartCount ?? ValueNotifier<int>(0),
                  builder: (context, count, _) => _BarIcon(
                    icon: Icons.shopping_bag_outlined,
                    onTap: onCart,
                    keyName: 'home.cart',
                    badge: count,
                    onBrand: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: MidnightSpace.x3),
            GestureDetector(
              key: const Key('home.search'),
              behavior: HitTestBehavior.opaque,
              onTap: onSearch,
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Midnight.bg,
                  borderRadius: BorderRadius.circular(MidnightRadius.pill),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search, size: 18, color: Midnight.muted),
                    const SizedBox(width: MidnightSpace.x2),
                    Text(
                      'ابحث عن منتجات',
                      style: MidnightType.body.copyWith(color: Midnight.muted),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The header's bottom edge: one shallow wave, the same on every app type.
class _HeaderWave extends CustomClipper<Path> {
  const _HeaderWave();

  @override
  Path getClip(Size size) {
    final p = Path()..lineTo(0, size.height - 16);
    p.quadraticBezierTo(
      size.width * .28,
      size.height + 8,
      size.width * .55,
      size.height - 6,
    );
    p.quadraticBezierTo(
      size.width * .8,
      size.height - 18,
      size.width,
      size.height + 4,
    );
    p
      ..lineTo(size.width, 0)
      ..close();
    return p;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _BarIcon extends StatelessWidget {
  const _BarIcon({
    required this.icon,
    required this.onTap,
    required this.keyName,
    this.badge = 0,
    this.onBrand = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String keyName;

  /// The host's live count: a pill in the accent, nothing at zero.
  final int badge;

  /// Drawn on the brand header: white glyph, white count pill.
  final bool onBrand;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: Key(keyName),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, size: 20, color: onBrand ? Midnight.bg : Midnight.ink),
            if (badge > 0)
              PositionedDirectional(
                top: 6,
                start: 4,
                child: Container(
                  key: const Key('home.cart.count'),
                  constraints: const BoxConstraints(minWidth: 15),
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  height: 15,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: onBrand ? Midnight.bg : Midnight.accent,
                    borderRadius: BorderRadius.circular(MidnightRadius.pill),
                  ),
                  child: Text(
                    arabicDigits('$badge'),
                    style: MidnightType.micro.copyWith(
                      fontSize: 10,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      color: onBrand ? Midnight.accent : Midnight.bg,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Full-bleed hero, 252 tall: the photo, the scrim that keeps type readable
/// over it, the kicker, the headline and the one link.
class _Hero extends StatelessWidget {
  const _Hero({required this.data, required this.onTap});

  final _HeroData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // A hero with no photo is a cream panel, and ink text on it reads as part
    // of the page. A hero that carries a photo (the dashboard banner, or a
    // product's own shot) always gets the scrim and white type: ink on a
    // photograph is unreadable, and the banner is a photograph.
    final light = MidnightThemeConfig.light;
    final photo = data.imageUrl != null;
    final onHero = photo || !light ? Midnight.onDark : Midnight.ink;
    final onHeroMuted = photo || !light ? Midnight.onDarkMuted : Midnight.muted;
    final hero = Stack(
      fit: StackFit.expand,
      children: [
        Container(
          color: Midnight.placeholder,
          child: ContentImage(
            imageUrl: data.imageUrl,
            iconKey: data.iconKey,
            color: Midnight.muted,
          ),
        ),
        if (photo || !light)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: Midnight.heroScrim,
              ),
            ),
          ),
          PositionedDirectional(
            start: MidnightSpace.gutter,
            end: MidnightSpace.gutter,
            bottom: MidnightSpace.x5,
            child: GestureDetector(
              key: const Key('store_home.hero'),
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (data.kicker.isNotEmpty)
                    Text(
                      data.kicker,
                      style: MidnightType.micro.copyWith(color: onHeroMuted),
                    ),
                  const SizedBox(height: MidnightSpace.x2),
                  Text(
                    data.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: MidnightType.displayXl.copyWith(color: onHero),
                  ),
                  const SizedBox(height: MidnightSpace.x3),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        data.cta,
                        key: const Key('store.banner.cta'),
                        style: MidnightType.bodyStrong.copyWith(
                          color: Midnight.accent,
                        ),
                      ),
                      const SizedBox(width: MidnightSpace.x1),
                      Icon(
                        Icons.arrow_back,
                        size: 15,
                        color: Midnight.accent,
                      ),
                    ],
                  ),
                  const SizedBox(height: MidnightSpace.x1),
                  Container(height: 1, width: 132, color: Midnight.accent),
                ],
              ),
            ),
          ),
        ],
    );

    // A banner or a product photo is a 3:1 panel inside the page gutter, so it
    // reads as a banner and not as half the screen; the photo-less hero keeps
    // its full-bleed 252.
    if (!photo) {
      return SizedBox(
        height: MidnightSize.hero,
        width: double.infinity,
        child: hero,
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: MidnightSpace.gutter),
      child: AspectRatio(aspectRatio: 3, child: hero),
    );
  }
}

/// The category row: text only, 40 tall, the active one in the accent with a
/// 2px rule under it.
/// The category strip: a photo in a circle with its name under it. The photo
/// is the owner's own category image when there is one, else the first real
/// product photo inside that category, else the designed line mark. Nothing is
/// borrowed from outside the store. The strip scrolls; it is never cut in two
/// rows and never drops a category to fit.
class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.categories,
    required this.products,
    required this.onAll,
    required this.onPick,
  });

  final List<StoreCategory> categories;
  final List<StoreProduct> products;
  final VoidCallback onAll;
  final void Function(StoreCategory) onPick;

  /// The first real photo this category can show, or null.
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
      height: 96,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: MidnightSpace.gutter),
        children: [
          _CategoryItem(
            label: 'الكل',
            imageUrl: first,
            iconKey: 'catalog',
            onTap: onAll,
          ),
          for (final c in categories)
            _CategoryItem(
              label: c.name,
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
        padding: const EdgeInsetsDirectional.only(end: MidnightSpace.x4),
        child: SizedBox(
          width: 68,
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Midnight.placeholder,
                  border: Border.all(color: Midnight.line),
                ),
                clipBehavior: Clip.antiAlias,
                child: ContentImage(
                  imageUrl: imageUrl,
                  iconKey: iconKey,
                  color: Midnight.muted,
                  iconSize: 24,
                  width: 64,
                  height: 64,
                ),
              ),
              const SizedBox(height: MidnightSpace.x2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: MidnightType.label.copyWith(
                  fontSize: 11,
                  height: 1.3,
                  color: Midnight.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The filter row under the circles: three real orders over the products this
/// page already holds, the active one in the brand colour.
class _SortChips extends StatelessWidget {
  const _SortChips({required this.value, required this.onChanged});

  final _Sort value;
  final ValueChanged<_Sort> onChanged;

  static const Map<_Sort, String> _labels = {
    _Sort.featured: 'الأكثر طلباً',
    _Sort.cheapest: 'الأقل سعراً',
    _Sort.dearest: 'الأعلى سعراً',
  };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: MidnightSpace.gutter),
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
                    color: e.key == value
                        ? Midnight.accent.withValues(alpha: 0.10)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(MidnightRadius.pill),
                    border: Border.all(
                      color: e.key == value ? Midnight.accent : Midnight.line,
                    ),
                  ),
                  child: Text(
                    e.value,
                    style: MidnightType.link.copyWith(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: e.key == value ? Midnight.accent : Midnight.ink,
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
  const _SectionHeader({required this.title, this.onSeeAll});

  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: MidnightSpace.gutter),
      child: Row(
        children: [
          Text(
            title,
            style: MidnightType.section.copyWith(color: Midnight.ink),
          ),
          const Spacer(),
          if (onSeeAll != null)
            GestureDetector(
              key: const Key('store_home.see_all'),
              behavior: HitTestBehavior.opaque,
              onTap: onSeeAll,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'عرض الكل',
                    style: MidnightType.link.copyWith(color: Midnight.accent),
                  ),
                  const SizedBox(height: 2),
                  Container(height: 1, width: 44, color: Midnight.accent),
                ],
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
    required this.products,
    required this.favoriteIds,
    required this.onProduct,
    required this.onFavorite,
  });

  final List<StoreProduct> products;
  final Set<String> favoriteIds;
  final void Function(StoreProduct) onProduct;
  final void Function(StoreProduct) onFavorite;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MidnightSize.railCard + 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: MidnightSpace.gutter),
        itemCount: products.length,
        separatorBuilder: (_, __) => const SizedBox(width: MidnightSpace.x3),
        itemBuilder: (_, i) => SizedBox(
          width: MidnightSize.railCard,
          child: _ProductCard(
            product: products[i],
            isFavorite: favoriteIds.contains(products[i].id),
            onTap: () => onProduct(products[i]),
            onFavorite: () => onFavorite(products[i]),
          ),
        ),
      ),
    );
  }
}

/// The two-column grid of the newest items.
class _Grid extends StatelessWidget {
  const _Grid({
    required this.products,
    required this.favoriteIds,
    required this.onProduct,
    required this.onFavorite,
  });

  final List<StoreProduct> products;
  final Set<String> favoriteIds;
  final void Function(StoreProduct) onProduct;
  final void Function(StoreProduct) onFavorite;

  @override
  Widget build(BuildContext context) {
    // One product is one wide card: a lone half-width card on a new store's
    // home reads as an empty page.
    if (products.length == 1) {
      final only = products.first;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: MidnightSpace.gutter),
        child: _WideProductCard(
          product: only,
          isFavorite: favoriteIds.contains(only.id),
          onTap: () => onProduct(only),
          onFavorite: () => onFavorite(only),
        ),
      );
    }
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
            (width -
                MidnightSpace.gutter * 2 -
                (columns - 1) * MidnightSpace.x3) /
            columns;
        final textHeight = MediaQuery.textScalerOf(context).scale(96);
        return GridView(
          padding: const EdgeInsets.symmetric(
            horizontal: MidnightSpace.gutter,
          ),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: MidnightSpace.x6,
            crossAxisSpacing: MidnightSpace.x3,
            mainAxisExtent: cardWidth + textHeight,
          ),
          children: [
            for (final p in products)
              _ProductCard(
                product: p,
                isFavorite: favoriteIds.contains(p.id),
                onTap: () => onProduct(p),
                onFavorite: () => onFavorite(p),
              ),
          ],
        );
      },
    );
  }
}

/// One product, the reference's card: a rounded photo, the discount pill on
/// it when a real old price backs it, the heart in a white circle, the name,
/// the old price struck through, the price, and the store's own name under it.
class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.isFavorite,
    required this.onTap,
    required this.onFavorite,
  });

  final StoreProduct product;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final discount = product.discountPercent;
    final oldPrice = product.oldPrice;
    final hasDiscount =
        (discount ?? 0) > 0 && oldPrice != null && oldPrice > product.price;
    return GestureDetector(
      key: Key('store_card.${product.id}'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(MidnightRadius.image),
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
                  if (hasDiscount)
                    PositionedDirectional(
                      top: MidnightSpace.x2,
                      end: MidnightSpace.x2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Midnight.accent,
                          borderRadius: BorderRadius.circular(
                            MidnightRadius.badge,
                          ),
                        ),
                        child: Text(
                          'خصم ${arabicDigits('${discount ?? 0}')}٪',
                          style: MidnightType.micro.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Midnight.bg,
                          ),
                        ),
                      ),
                    ),
                  PositionedDirectional(
                    top: MidnightSpace.x1,
                    start: MidnightSpace.x1,
                    child: GestureDetector(
                      key: Key('store_card.heart.${product.id}'),
                      behavior: HitTestBehavior.opaque,
                      onTap: onFavorite,
                      child: Container(
                        width: 36,
                        height: 36,
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Midnight.bg,
                          shape: BoxShape.circle,
                          border: Border.all(color: Midnight.line),
                        ),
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
          const SizedBox(height: MidnightSpace.x2),
          Text(
            product.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              if (hasDiscount) ...[
                Text(
                  formatAmount(oldPrice!),
                  style: MidnightType.micro.copyWith(
                    fontSize: 10.5,
                    color: Midnight.muted,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                formatAmount(product.price),
                style: MidnightType.bodyStrong.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Midnight.ink,
                  fontFeatures: MidnightType.tabular,
                ),
              ),
              const SizedBox(width: 3),
              Text(
                'ج.م',
                style: MidnightType.micro.copyWith(
                  color: Midnight.muted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          // The line the reference puts under the price: the product's real
          // rating. No rating, no line; the card is never given a number the
          // owner's own data does not back.
          if (product.rating > 0 && product.ratingCount > 0) ...[
            const SizedBox(height: 2),
            Row(
              children: [
                Icon(Icons.star_rounded, size: 13, color: Midnight.accent),
                const SizedBox(width: 3),
                Text(
                  formatAmount(product.rating),
                  style: MidnightType.micro.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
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
                    style: MidnightType.micro.copyWith(
                      fontSize: 10.5,
                      color: Midnight.muted,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _WideProductCard extends StatelessWidget {
  const _WideProductCard({
    required this.product,
    required this.isFavorite,
    required this.onTap,
    required this.onFavorite,
  });

  final StoreProduct product;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final discount = product.discountPercent;
    return GestureDetector(
      key: Key('store_card.${product.id}'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      // It reads as one card: the surface the grid cards sit on, a hairline
      // and square corners, with the text centred against the photo.
      child: Container(
        padding: const EdgeInsets.all(MidnightSpace.x3),
        decoration: BoxDecoration(
          color: Midnight.glass,
          border: Border.all(color: Midnight.line),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 132,
              height: 132,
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
                      child: StoreBadge(
                        isNew: product.isNew,
                        discountPercent: discount,
                      ),
                    ),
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
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (product.brand.isNotEmpty) ...[
                    Text(
                      product.brand,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: MidnightType.micro.copyWith(color: Midnight.muted),
                    ),
                    const SizedBox(height: MidnightSpace.x1),
                  ],
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: MidnightType.bodyStrong.copyWith(
                      color: Midnight.ink,
                    ),
                  ),
                  const SizedBox(height: MidnightSpace.x2),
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
            ),
          ],
        ),
      ),
    );
  }
}
