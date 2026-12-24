import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/repositories/store_catalog_repository.dart';
import '../../store_catalog_strings.dart';
import '../cubit/store_catalog_cubit.dart';
import '../widgets/store_format.dart';
import '../widgets/store_sign_in_prompt.dart';
import '../widgets/store_grid.dart';
import '../widgets/store_product_card.dart';
import 'store_product_screen.dart';

/// One category's listing (design s3): title with count, sort chips
/// (الأكثر مبيعًا / السعر ↓ / الأحدث), filters affordance, 2-col grid.
class StoreListingScreen extends StatelessWidget {
  const StoreListingScreen({super.key, this.strings});

  /// Null reads the app's own language at build time.
  final StoreCatalogStrings? strings;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? StoreCatalogStrings.forAppLanguage;
    return ScreenRefresh(
      onRefresh: () => context.read<StoreCatalogCubit>().refreshListing(),
      color: Midnight.action,
      backgroundColor: Midnight.surface,
      child: MidnightScaffold(
        tint: MidnightTint.app,
        child: BlocBuilder<StoreCatalogCubit, StoreCatalogState>(
          builder: (context, state) {
            final c = state.listingCategory;
            final cubit = context.read<StoreCatalogCubit>();
            Widget body;
            if (state.listingStatus == StoreCatalogStatus.loading) {
              body = const Center(child: CircularProgressIndicator());
            } else if (state.listingStatus == StoreCatalogStatus.failure) {
              body = ErrorRetry(
                message: state.errorMessage ?? s.error,
                onRetry: context.read<StoreCatalogCubit>().retry,
              );
            } else {
              final width = MediaQuery.sizeOf(context).width;
              final columns = storeGridColumns(width);
              final inset = AppFrameInsets.forWidth(width, maxWidth: 1120);
              body = Column(
                children: [
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: inset),
                      children: [
                        for (final sort in StoreSort.values)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: GestureDetector(
                              onTap: () => cubit.changeSort(sort),
                              child: _SortChip(
                                label: sort.arabicLabel,
                                on: state.listingSort == sort,
                              ),
                            ),
                          ),
                        _SortChip(
                          label: s.filters,
                          on: false,
                          icon: Icons.tune,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: columns,
                      padding: EdgeInsets.fromLTRB(inset, 12, inset, 20),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: storeGridRatio(columns),
                      children: [
                        for (final p in state.listingProducts)
                          StoreProductCard(
                            product: p,
                            isFavorite: state.favoriteIds.contains(p.id),
                            onFavorite: cubit.canFavorite
                                ? () {
                                    if (!cubit.toggleFavorite(p)) {
                                      showFavoriteSignInPrompt(
                                        context,
                                        signInRoute: cubit.signInRoute,
                                      );
                                    }
                                  }
                                : null,
                            onTap: () {
                              cubit.openProduct(p.id);
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => BlocProvider.value(
                                    value: cubit,
                                    child: const StoreProductScreen(),
                                  ),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ],
              );
            }
            return Column(
              children: [
                MidnightAppBar(
                  title: state.listingAll
                      ? s.allProducts
                      : (c?.name ?? s.products),
                  trailing: c == null
                      ? null
                      : Text(
                          s.productCount(formatCount(c.productCount)),
                          style: MidnightType.micro.copyWith(
                            color: Midnight.muted,
                          ),
                        ),
                ),
                Expanded(child: body),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SortChip extends StatelessWidget {
  const _SortChip({required this.label, required this.on, this.icon});
  final String label;
  final bool on;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      border: Border.all(color: on ? Midnight.action : Midnight.line),
    ),
    child: Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 13, color: Midnight.muted),
          const SizedBox(width: 5),
        ],
        Text(
          label,
          style: MidnightType.label.copyWith(
            color: on ? Midnight.action : Midnight.muted,
            fontWeight: on ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}
