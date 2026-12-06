import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_product.dart';
import '../../store_catalog_config.dart';
import '../../store_catalog_feature.dart';
import '../cubit/store_catalog_cubit.dart';
import '../widgets/store_format.dart';
import '../widgets/store_product_card.dart';
import 'store_categories_screen.dart';
import 'store_listing_screen.dart';
import 'store_search_screen.dart';
import 'store_product_screen.dart';

/// The store home (design s1): ستايل هب header with bell, search bar,
/// offer banner, category chips, عروض الفلاش with countdown, وصل حديثًا
/// grid. Arabic-first RTL, pure UI (rule 12). The template's bottom nav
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

  @override
  Widget build(BuildContext context) {
    return MidnightScaffold(
      tint: MidnightTint.violet,
      child: BlocBuilder<StoreCatalogCubit, StoreCatalogState>(
        builder: (context, state) {
          final wide =
              MediaQuery.sizeOf(context).width >= AppBreakpoints.expanded;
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
          final list = ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      StoreCatalogFeature.storeNameOverride ?? home.storeName,
                      style: TextStyle(
                        color: Midnight.ink,
                        fontSize: wide ? 26 : 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              GlassCard(
                radius: 17,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => BlocProvider.value(
                      value: context.read<StoreCatalogCubit>(),
                      child: const StoreSearchScreen(),
                    ),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        gradient: MidnightTint.violet.gradient,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        Icons.search,
                        size: 17,
                        color: MidnightTint.violet.ink,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Text(
                        'دوّر على منتج أو ماركة...',
                        style: TextStyle(fontSize: 12.5, color: Midnight.muted),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Midnight.glass2,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: Midnight.line),
                      ),
                      child: Text(
                        'بحث',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: Midnight.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (home.banner != null)
                _ImageBanner(
                  banner: home.banner!,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BlocProvider.value(
                        value: context.read<StoreCatalogCubit>(),
                        child: const StoreCategoriesScreen(),
                      ),
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [
                        MidnightTint.violet.acc.withValues(alpha: 0.349),
                        Color(0x1F8B5CF6),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: MidnightTint.violet.acc.withValues(alpha: 0.302),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'تخفيضات نهاية الموسم',
                              style: TextStyle(
                                color: Midnight.ink,
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'لحد ٥٠٪ على تشكيلة الشتا',
                              style: TextStyle(
                                fontSize: 11,
                                color: Midnight.label,
                              ),
                            ),
                            const SizedBox(height: 14),
                            GestureDetector(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => BlocProvider.value(
                                    value: context.read<StoreCatalogCubit>(),
                                    child: const StoreCategoriesScreen(),
                                  ),
                                ),
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  gradient: MidnightTint.violet.gradient,
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Text(
                                  'تسوّق دلوقتي',
                                  style: TextStyle(
                                    color: MidnightTint.violet.ink,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: MidnightTint.violet.acc.withValues(
                            alpha: 0.16,
                          ),
                          border: Border.all(
                            color: MidnightTint.violet.acc.withValues(
                              alpha: 0.38,
                            ),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.percent,
                              size: 20,
                              color: MidnightTint.violet.acc,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '٥٠٪',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: Midnight.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 14),
              if (home.categories.isNotEmpty)
                _categories(context, home.categories, wide: wide),
              const SizedBox(height: 20),
              if (config.flashSaleEnabled && home.flashProducts.isNotEmpty) ...[
                Row(
                  children: [
                    Text(
                      'عروض الفلاش',
                      style: TextStyle(
                        color: Midnight.ink,
                        fontSize: wide ? 18 : 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 12),
                    _Countdown(endsAt: home.flashEndsAt),
                  ],
                ),
                const SizedBox(height: 12),
                _flashRow(context, home.flashProducts, wide: wide),
                const SizedBox(height: 18),
              ],
              if (home.newProducts.isNotEmpty) ...[
                Row(
                  children: [
                    Text(
                      'وصل حديثًا',
                      style: TextStyle(
                        color: Midnight.ink,
                        fontSize: wide ? 18 : 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      key: const Key('store_home.see_all'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _openAll(context),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        child: Text(
                          'عرض الكل',
                          style: TextStyle(
                            fontSize: wide ? 12.5 : 10.5,
                            color: _violet,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _grid(context, home.newProducts),
              ] else if (state.latestProducts.isNotEmpty) ...[
                // No flash and no new items: the store's own products, newest
                // first, under a plain heading instead of an empty home.
                Row(
                  children: [
                    Text(
                      'المنتجات',
                      style: TextStyle(
                        color: Midnight.ink,
                        fontSize: wide ? 18 : 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      key: const Key('store_home.see_all'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _openAll(context),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        child: Text(
                          'عرض الكل',
                          style: TextStyle(
                            fontSize: wide ? 12.5 : 10.5,
                            color: _violet,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _grid(context, state.latestProducts),
              ] else
                const EmptyState(
                  icon: Icons.storefront_outlined,
                  title: 'لسه مفيش منتجات',
                  message: 'المتجر لسه بيجهّز أول منتجاته.',
                  hint: 'ارجع تاني قريب، أو اتفرج على الأقسام فوق.',
                ),
            ],
          );
          return AppFrame(child: list);
        },
      ),
    );
  }

  /// The flash offers: as many cards as the offers, never two cards stranded
  /// in a wide row with empty cells beside them.
  Widget _flashRow(
    BuildContext context,
    List<StoreProduct> products, {
    required bool wide,
  }) {
    final columns = products.length.clamp(2, wide ? 4 : 2);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: columns * 272.0),
        child: GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.78,
          children: _cards(context, products),
        ),
      ),
    );
  }

  Widget _grid(
    BuildContext context,
    List<StoreProduct> products, {
    int maxColumns = 5,
  }) => LayoutBuilder(
    builder: (context, box) {
      // Wide screens get more columns instead of two stretched cards.
      final width = box.maxWidth;
      final columns =
          (width >= 1200
                  ? 5
                  : width >= 900
                  ? 4
                  : width >= 620
                  ? 3
                  : 2)
              .clamp(2, maxColumns);
      final ratio = switch (columns) {
        2 => 0.78,
        3 => 0.86,
        4 => 0.92,
        _ => 1.0,
      };
      return GridView.count(
        crossAxisCount: columns,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: ratio,
        children: _cards(context, products),
      );
    },
  );

  /// The category tiles: a scroll strip on a phone, a wrapped set of tiles
  /// when the page is wide enough to show them all.
  Widget _categories(
    BuildContext context,
    List<StoreCategory> categories, {
    required bool wide,
  }) {
    final size = wide ? 104.0 : 76.0;
    final height = wide ? 116.0 : 92.0;
    final tiles = [
      for (var i = 0; i < categories.length; i++)
        SizedBox(
          width: size,
          height: height,
          child: _CategoryTile(
            category: categories[i],
            tint: _categoryTint(i),
            wide: wide,
            onTap: () => _openListing(context, categories[i]),
          ),
        ),
    ];
    if (!wide) {
      return SizedBox(
        height: height,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.zero,
          itemCount: tiles.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) => tiles[i],
        ),
      );
    }
    return Wrap(spacing: 10, runSpacing: 10, children: tiles);
  }

  List<Widget> _cards(BuildContext context, List<StoreProduct> products) => [
    for (final p in products)
      StoreProductCard(
        product: p,
        isFavorite: context
            .read<StoreCatalogCubit>()
            .state
            .favoriteIds
            .contains(p.id),
        onFavorite: () => context.read<StoreCatalogCubit>().toggleFavorite(p),
        onTap: () => _openProduct(context, p.id),
      ),
  ];
}

Color get _violet => MidnightTint.violet.acc;

/// The flash countdown chips (٠٤ : ٥٩ : ٣٢), computed at build time.
class _Countdown extends StatelessWidget {
  const _Countdown({required this.endsAt});

  final DateTime endsAt;

  @override
  Widget build(BuildContext context) {
    final left = endsAt.difference(DateTime.now());
    // A flash sale whose end has passed shows ٠٠:٠٠:٠٠ chips, which read as
    // empty boxes. Say it is over instead.
    if (left.inSeconds <= 0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
        decoration: BoxDecoration(
          color: Midnight.glass2,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: Midnight.line),
        ),
        child: Text(
          'انتهى العرض',
          key: const Key('flash.ended'),
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
            color: Midnight.muted,
          ),
        ),
      );
    }
    String two(int v) => arabicDigits(v.toString().padLeft(2, '0'));
    final parts = [
      two(left.inHours.clamp(0, 99)),
      two(left.inMinutes.remainder(60).clamp(0, 59)),
      two(left.inSeconds.remainder(60).clamp(0, 59)),
    ];
    return Row(
      children: [
        for (var i = 0; i < parts.length; i++) ...[
          if (i > 0) const Text(' : ', style: TextStyle(fontSize: 10)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            decoration: BoxDecoration(
              color: Midnight.glass2,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: Midnight.line),
            ),
            child: Text(
              parts[i],
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: _violet,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// The dashboard banner: a real image with the title, subtitle and button
/// the store owner set. Falls back to the gradient while the image loads.
class _ImageBanner extends StatelessWidget {
  const _ImageBanner({required this.banner, required this.onTap});

  final StoreBanner banner;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 186,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(
              color: MidnightTint.violet.acc.withValues(alpha: 0.25),
              child: ContentImage(
                imageUrl: banner.imageUrl,
                color: Midnight.label,
                iconSize: 40,
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x14000000), Color(0xB3000000)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (banner.title.isNotEmpty)
                    Row(
                      children: [
                        Container(
                          key: const Key('store.banner.badge'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: MidnightTint.violet.acc.withValues(
                              alpha: 0.92,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'عرض خاص',
                            style: TextStyle(
                              color: MidnightTint.violet.ink,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  if (banner.title.isNotEmpty) const SizedBox(height: 8),
                  if (banner.title.isNotEmpty)
                    Text(
                      banner.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        height: 1.2,
                        fontWeight: FontWeight.w900,
                        shadows: [
                          Shadow(color: Color(0x66000000), blurRadius: 8),
                        ],
                      ),
                    ),
                  if (banner.subtitle.isNotEmpty) ...[
                    const SizedBox(height: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.34),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        banner.subtitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  if (banner.ctaLabel.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    GestureDetector(
                      key: const Key('store.banner.cta'),
                      onTap: onTap,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(16, 9, 12, 9),
                        decoration: BoxDecoration(
                          gradient: MidnightTint.violet.gradient,
                          borderRadius: BorderRadius.circular(11),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x40000000),
                              blurRadius: 10,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              banner.ctaLabel,
                              style: TextStyle(
                                color: MidnightTint.violet.ink,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              Icons.arrow_back_rounded,
                              size: 15,
                              color: MidnightTint.violet.ink,
                            ),
                          ],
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
    );
  }
}

/// Category tiles cycle through the palette, so a long strip reads as a set of
/// distinct sections instead of one flat row of identical boxes.
MidnightTint _categoryTint(int index) {
  const tints = <MidnightTint>[
    MidnightTint.violetBase,
    MidnightTint.amberBase,
    MidnightTint.skyBase,
    MidnightTint.platformBase,
  ];
  return tints[index % tints.length];
}

/// One category tile of the store home. [wide] raises the icon and the label
/// for the larger page scale.
class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.tint,
    required this.wide,
    required this.onTap,
  });

  final StoreCategory category;
  final MidnightTint tint;
  final bool wide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final box = wide ? 48.0 : 36.0;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 6, vertical: wide ? 12 : 10),
        decoration: BoxDecoration(
          color: Midnight.glass2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Midnight.line),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: box,
              height: box,
              padding: EdgeInsets.all(wide ? 11 : 8),
              decoration: BoxDecoration(
                color: tint.acc.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ContentImage(
                imageUrl: category.imageUrl,
                iconKey: category.iconKey,
                color: tint.acc,
                iconSize: wide ? 22 : 17,
              ),
            ),
            SizedBox(height: wide ? 10 : 8),
            Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: wide ? 12 : 10.5,
                fontWeight: FontWeight.w800,
                color: Midnight.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
