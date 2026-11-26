import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_product.dart';
import '../../store_catalog_config.dart';
import '../cubit/store_catalog_cubit.dart';
import '../widgets/store_format.dart';
import '../widgets/store_product_card.dart';
import 'store_categories_screen.dart';
import 'store_listing_screen.dart';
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
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => BlocProvider.value(
          value: cubit, child: const StoreListingScreen()),
    ));
  }

  void _openProduct(BuildContext context, String productId) {
    final cubit = context.read<StoreCatalogCubit>();
    cubit.openProduct(productId);
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => BlocProvider.value(
          value: cubit, child: const StoreProductScreen()),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<StoreCatalogCubit, StoreCatalogState>(
            builder: (context, state) {
              final home = state.home;
              if (home == null) {
                if (state.status == StoreCatalogStatus.failure) {
                  return Center(
                      child: Text(state.errorMessage ?? 'حصل خطأ'));
                }
                return const Center(child: CircularProgressIndicator());
              }
              return ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(home.storeName,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w900)),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Badge(
                            smallSize: 7,
                            child: Icon(Icons.notifications_outlined)),
                      ),
                    ],
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {},
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 13, vertical: 11),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest
                            .withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: Theme.of(context).dividerColor),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search, size: 18),
                          const SizedBox(width: 9),
                          Text('دوّر على منتج أو ماركة...',
                              style: TextStyle(
                                  fontSize: 12.5,
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.color)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [
                        Colors.deepPurple.withValues(alpha: 0.35),
                        Colors.deepPurple.withValues(alpha: 0.15),
                      ]),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                          color: Colors.deepPurple.withValues(alpha: 0.4)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('تخفيضات نهاية الموسم',
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 4),
                        const Text('لحد ٥٠٪ على تشكيلة الشتا',
                            style: TextStyle(fontSize: 11)),
                        const SizedBox(height: 8),
                        FilledButton.tonal(
                          onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                  builder: (_) => BlocProvider.value(
                                      value: context
                                          .read<StoreCatalogCubit>(),
                                      child:
                                          const StoreCategoriesScreen()))),
                          child: const Text('تسوّق دلوقتي',
                              style: TextStyle(fontSize: 10.5)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 64,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (final c in home.categories.take(4))
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: ActionChip(
                              label: Text(c.name,
                                  style: const TextStyle(fontSize: 10)),
                              onPressed: () => _openListing(context, c),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (config.flashSaleEnabled) ...[
                    Row(
                      children: [
                        const Text('عروض الفلاش',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w800)),
                        const Spacer(),
                        _Countdown(endsAt: home.flashEndsAt),
                      ],
                    ),
                    const SizedBox(height: 9),
                    SizedBox(
                      height: 150,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: home.flashProducts.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(width: 10),
                        itemBuilder: (context, i) => SizedBox(
                          width: 150,
                          child: StoreProductCard(
                            product: home.flashProducts[i],
                            onTap: () => _openProduct(
                                context, home.flashProducts[i].id),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    children: [
                      const Text('وصل حديثًا',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      TextButton(
                        onPressed: () {},
                        child: const Text('عرض الكل',
                            style: TextStyle(fontSize: 10.5)),
                      ),
                    ],
                  ),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.95,
                    children: [
                      for (final p in home.newProducts)
                        StoreProductCard(
                            product: p,
                            onTap: () => _openProduct(context, p.id)),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The flash countdown chips (٠٤ : ٥٩ : ٣٢), computed at build time.
class _Countdown extends StatelessWidget {
  const _Countdown({required this.endsAt});

  final DateTime endsAt;

  @override
  Widget build(BuildContext context) {
    final left = endsAt.difference(DateTime.now());
    String two(int v) => arabicDigits(v.toString().padLeft(2, '0'));
    final parts = [
      two(left.inHours.clamp(0, 99)),
      two(left.inMinutes.remainder(60).clamp(0, 59)),
      two(left.inSeconds.remainder(60).clamp(0, 59)),
    ];
    return Row(
      children: [
        for (var i = 0; i < parts.length; i++) ...[
          if (i > 0)
            const Text(' : ', style: TextStyle(fontSize: 9.5)),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 6, vertical: 3.5),
            decoration: BoxDecoration(
              color: Theme.of(context)
                  .colorScheme
                  .surfaceContainerHighest,
              borderRadius: BorderRadius.circular(7),
              border:
                  Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Text(parts[i],
                style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.deepPurple)),
          ),
        ],
      ],
    );
  }
}
