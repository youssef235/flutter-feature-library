import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_product.dart';
import '../../store_catalog_strings.dart';
import '../cubit/store_catalog_cubit.dart';
import '../widgets/store_format.dart';
import '../widgets/store_grid.dart';
import 'store_listing_screen.dart';

/// The categories directory (design s2): الأقسام, the season-offer strip,
/// and one row per department with its product count.
class StoreCategoriesScreen extends StatelessWidget {
  const StoreCategoriesScreen({super.key, this.strings});

  /// Null reads the app's own language at build time.
  final StoreCatalogStrings? strings;

  void _open(BuildContext context, StoreCategory category) {
    final cubit = context.read<StoreCatalogCubit>();
    cubit.openCategory(category);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: StoreListingScreen(strings: strings),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = strings ?? StoreCatalogStrings.forAppLanguage;
    return ScreenRefresh(
      onRefresh: () => context.read<StoreCatalogCubit>().refresh(),
      color: Midnight.action,
      backgroundColor: Midnight.surface,
      child: MidnightScaffold(
        tint: MidnightTint.app,
        child: Column(
          children: [
            MidnightAppBar(title: s.categories),
            Expanded(
              child: BlocBuilder<StoreCatalogCubit, StoreCatalogState>(
                builder: (context, state) {
                  final home = state.home;
                  if (home == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  // The strip's number is the products this store really has,
                  // summed from the same categories the grid below shows.
                  final totalProducts = home.categories.fold<int>(
                    0,
                    (sum, c) => sum + c.productCount,
                  );
                  final width = MediaQuery.sizeOf(context).width;
                  final columns = storeGridColumns(width);
                  final inset = AppFrameInsets.forWidth(width, maxWidth: 1120);
                  return ListView(
                    padding: EdgeInsets.fromLTRB(inset, 4, inset, 24),
                    children: [
                      // The season strip is a hairline block, not a gradient
                      // banner: the atelier language has no gradients.
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Midnight.line),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.seasonSale,
                                    style: MidnightType.bodyStrong.copyWith(
                                      color: Midnight.ink,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _stripLine(home, totalProducts, s),
                                    style: MidnightType.label.copyWith(
                                      color: Midnight.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: Midnight.action),
                              ),
                              child: Text(
                                s.shop,
                                style: MidnightType.label.copyWith(
                                  color: Midnight.action,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      GridView.count(
                        crossAxisCount: columns,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: .70,
                        children: [
                          for (final c in home.categories)
                            GestureDetector(
                              onTap: () => _open(context, c),
                              behavior: HitTestBehavior.opaque,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AspectRatio(
                                    aspectRatio: 1,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Midnight.line,
                                        ),
                                      ),
                                      child: ContentImage(
                                        imageUrl: c.imageUrl,
                                        iconKey: c.iconKey,
                                        iconSize: 40,
                                        color: Midnight.muted,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    AppMoney.serverText(c.name),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: MidnightType.bodyStrong.copyWith(
                                      color: Midnight.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    AppMoney.serverText(c.subtitle),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: MidnightType.micro.copyWith(
                                      color: Midnight.muted,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    s.productCount(formatCount(c.productCount)),
                                    style: MidnightType.label.copyWith(
                                      color: Midnight.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The strip's second line, built only from numbers the store's own data
/// backs: the product count is the sum of the category rows below, and the
/// discount is the highest one among the offers the home carries. A store
/// with neither shows a plain line, never a made-up percentage.
String _stripLine(StoreHome home, int totalProducts, StoreCatalogStrings s) {
  final parts = <String>[];
  if (totalProducts > 0) {
    parts.add(s.productCount(formatCount(totalProducts)));
  }
  final offers = <StoreProduct>[
    ...home.flashProducts,
    ...home.newProducts,
    ...home.featuredProducts,
  ];
  final maxDiscount = offers
      .map((p) => p.discountPercent ?? 0)
      .fold<int>(0, (a, b) => a > b ? a : b);
  if (maxDiscount > 0) {
    parts.add(s.discountsUpTo(formatCount(maxDiscount)));
  }
  if (parts.isEmpty) return s.curated;
  return parts.join(' · ');
}
