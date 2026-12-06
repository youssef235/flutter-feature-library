import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_product.dart';
import '../../store_catalog_config.dart';
import '../../store_catalog_feature.dart';
import '../cubit/store_catalog_cubit.dart';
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
class StoreHomeScreen extends StatelessWidget {
  const StoreHomeScreen({super.key, required this.config});

  final StoreCatalogConfig config;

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
      tint: MidnightTint.violet,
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
          final newest = home.newProducts.isNotEmpty
              ? home.newProducts
              : state.latestProducts;
          final heading = home.newProducts.isNotEmpty ? 'وصل حديثًا' : 'المنتجات';
          final hero = _HeroData.of(home);
          final list = ListView(
            padding: EdgeInsets.zero,
            children: [
              _Bar(
                storeName: storeName,
                onSearch: () => _push(context, const StoreSearchScreen()),
                onCart: () => _push(context, const StoreCategoriesScreen()),
              ),
              if (hero != null)
                _Hero(
                  data: hero,
                  onTap: () => _push(context, const StoreCategoriesScreen()),
                )
              else
                _Opener(
                  storeName: storeName,
                  onTap: () => _push(context, const StoreCategoriesScreen()),
                ),
              const _ServiceStrip(),
              if (home.categories.isNotEmpty)
                _CategoryRow(
                  categories: home.categories,
                  onAll: () => _openAll(context),
                  onPick: (c) => _openListing(context, c),
                ),
              if (config.flashSaleEnabled && home.flashProducts.isNotEmpty) ...[
                const SizedBox(height: MidnightSpace.section),
                _SectionHeader(
                  title: 'عروض الفلاش',
                  trailing: _Countdown(endsAt: home.flashEndsAt),
                ),
                const SizedBox(height: MidnightSpace.x3),
                _Rail(
                  products: home.flashProducts,
                  favoriteIds: state.favoriteIds,
                  onProduct: (p) => _openProduct(context, p.id),
                  onFavorite: (p) =>
                      context.read<StoreCatalogCubit>().toggleFavorite(p),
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
                  products: newest,
                  favoriteIds: state.favoriteIds,
                  onProduct: (p) => _openProduct(context, p.id),
                  onFavorite: (p) =>
                      context.read<StoreCatalogCubit>().toggleFavorite(p),
                ),
              ] else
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
  });

  final String? imageUrl;
  final String? iconKey;
  final String kicker;
  final String title;
  final String cta;

  /// Only the dashboard banner fills the photo hero. Without one the home
  /// opens on a typographic block: the newest product already has a card of
  /// its own below, and a photo hero would show it twice.
  static _HeroData? of(StoreHome home) {
    final banner = home.banner;
    if (banner == null) return null;
    return _HeroData(
      imageUrl: banner.imageUrl,
      iconKey: null,
      kicker: banner.subtitle,
      title: banner.title.isEmpty ? home.storeName : banner.title,
      cta: banner.ctaLabel.isEmpty ? 'اكتشف المجموعة' : banner.ctaLabel,
    );
  }
}

/// The app bar: the store's name at the leading edge, search and cart at the
/// trailing one, 52 tall, a hairline underneath.
class _Bar extends StatelessWidget {
  const _Bar({
    required this.storeName,
    required this.onSearch,
    required this.onCart,
  });

  final String storeName;
  final VoidCallback onSearch;
  final VoidCallback onCart;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MidnightSize.appBar,
      padding: const EdgeInsets.symmetric(horizontal: MidnightSpace.gutter),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Midnight.line)),
      ),
      child: Row(
        children: [
          Text(
            storeName,
            key: const Key('store_home.brand'),
            style: MidnightType.brand.copyWith(color: Midnight.ink),
          ),
          const Spacer(),
          _BarIcon(icon: Icons.search, onTap: onSearch, keyName: 'home.search'),
          const SizedBox(width: MidnightSpace.x2),
          _BarIcon(
            icon: Icons.shopping_bag_outlined,
            onTap: onCart,
            keyName: 'home.cart',
          ),
        ],
      ),
    );
  }
}

class _BarIcon extends StatelessWidget {
  const _BarIcon({
    required this.icon,
    required this.onTap,
    required this.keyName,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String keyName;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: Key(keyName),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Icon(icon, size: 20, color: Midnight.ink),
      ),
    );
  }
}

/// The opening block when the dashboard has not set a banner: the store's name
/// set large between two hairlines. No photo, no offer and no claim is made up
/// to fill it.
class _Opener extends StatelessWidget {
  const _Opener({required this.storeName, required this.onTap});

  final String storeName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const Key('store_home.opener'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          MidnightSpace.gutter,
          MidnightSpace.x6,
          MidnightSpace.gutter,
          MidnightSpace.x5,
        ),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Midnight.line)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'المجموعة الجديدة',
              style: MidnightType.micro.copyWith(color: Midnight.muted),
            ),
            const SizedBox(height: MidnightSpace.x2),
            Text(
              storeName,
              style: MidnightType.displayXl.copyWith(color: Midnight.ink),
            ),
            const SizedBox(height: MidnightSpace.x3),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'تصفّح الأقسام',
                  style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
                ),
                const SizedBox(width: MidnightSpace.x1),
                Icon(Icons.arrow_back, size: 15, color: Midnight.ink),
              ],
            ),
            const SizedBox(height: MidnightSpace.x1),
            Container(height: 1, width: 120, color: Midnight.ink),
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
    return SizedBox(
      height: MidnightSize.hero,
      width: double.infinity,
      child: Stack(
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
                      style: MidnightType.micro.copyWith(
                        color: Midnight.onDarkMuted,
                      ),
                    ),
                  const SizedBox(height: MidnightSpace.x2),
                  Text(
                    data.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: MidnightType.displayXl.copyWith(
                      color: Midnight.onDark,
                    ),
                  ),
                  const SizedBox(height: MidnightSpace.x3),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        data.cta,
                        key: const Key('store.banner.cta'),
                        style: MidnightType.bodyStrong.copyWith(
                          color: Midnight.onDark,
                        ),
                      ),
                      const SizedBox(width: MidnightSpace.x1),
                      const Icon(
                        Icons.arrow_back,
                        size: 15,
                        color: Midnight.onDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: MidnightSpace.x1),
                  Container(height: 1, width: 132, color: Midnight.onDark),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Three service facts between two hairlines, 36 tall.
class _ServiceStrip extends StatelessWidget {
  const _ServiceStrip();

  @override
  Widget build(BuildContext context) {
    const facts = ['توصيل في ٤٨ ساعة', 'استبدال ١٤ يوم', 'دفع عند الاستلام'];
    return Container(
      height: MidnightSize.serviceStrip,
      padding: const EdgeInsets.symmetric(horizontal: MidnightSpace.gutter),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Midnight.line),
        ),
      ),
      child: Row(
        children: [
          for (var i = 0; i < facts.length; i++) ...[
            if (i > 0)
              Container(
                width: 1,
                height: 14,
                margin: const EdgeInsets.symmetric(horizontal: MidnightSpace.x3),
                color: Midnight.line,
              ),
            Expanded(
              child: Text(
                facts[i],
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: MidnightType.label.copyWith(color: Midnight.muted),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The category row: text only, 40 tall, the active one in the accent with a
/// 2px rule under it.
class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.categories,
    required this.onAll,
    required this.onPick,
  });

  final List<StoreCategory> categories;
  final VoidCallback onAll;
  final void Function(StoreCategory) onPick;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MidnightSize.categoryRow,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: MidnightSpace.gutter),
        children: [
          _CategoryItem(label: 'الكل', active: true, onTap: onAll),
          for (final c in categories)
            _CategoryItem(label: c.name, active: false, onTap: () => onPick(c)),
        ],
      ),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  const _CategoryItem({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: Key('home.category.$label'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: MidnightSpace.x5),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: MidnightType.bodyStrong.copyWith(
                color: active ? Midnight.accent : Midnight.muted,
              ),
            ),
            const SizedBox(height: MidnightSpace.x1 + 2),
            Container(
              height: 2,
              width: 26,
              color: active ? Midnight.accent : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }
}

/// A section heading: 14.5/600, with either the countdown or "عرض الكل".
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.onSeeAll, this.trailing});

  final String title;
  final VoidCallback? onSeeAll;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: MidnightSpace.gutter),
      child: Row(
        children: [
          Text(title, style: MidnightType.section.copyWith(color: Midnight.ink)),
          const Spacer(),
          if (trailing != null) trailing!,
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
                    style: MidnightType.link.copyWith(color: Midnight.ink),
                  ),
                  const SizedBox(height: 2),
                  Container(height: 1, width: 44, color: Midnight.ink),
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
        return GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: MidnightSpace.x6,
          crossAxisSpacing: MidnightSpace.x3,
          childAspectRatio: columns == 2 ? 0.66 : 0.72,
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

/// One product: square image, square badge, name, price. No card, no shadow.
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
    return GestureDetector(
      key: Key('store_card.${product.id}'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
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
                            : '٪${arabicDigits('$discount')}',
                        style: MidnightType.label.copyWith(
                          color: Midnight.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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
                formatPrice(product.price).replaceAll(' ج', ''),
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

/// The flash countdown (٠٤ : ٥٩ : ٣٢), computed at build time.
class _Countdown extends StatelessWidget {
  const _Countdown({required this.endsAt});

  final DateTime endsAt;

  @override
  Widget build(BuildContext context) {
    final left = endsAt.difference(DateTime.now());
    // A flash sale whose end has passed says so instead of showing zeros.
    if (left.inSeconds <= 0) {
      return Text(
        'انتهى العرض',
        key: const Key('flash.ended'),
        style: MidnightType.label.copyWith(color: Midnight.muted),
      );
    }
    String two(int v) => arabicDigits(v.toString().padLeft(2, '0'));
    final parts = [
      two(left.inHours.clamp(0, 99)),
      two(left.inMinutes.remainder(60).clamp(0, 59)),
      two(left.inSeconds.remainder(60).clamp(0, 59)),
    ];
    return Text(
      parts.join(' : '),
      style: MidnightType.label.copyWith(
        color: Midnight.muted,
        fontFeatures: MidnightType.tabular,
      ),
    );
  }
}
