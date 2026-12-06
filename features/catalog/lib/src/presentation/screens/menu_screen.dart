import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../catalog_config.dart';
import '../cubit/catalog_cubit.dart';
import '../cubit/catalog_state.dart';
import '../widgets/category_tabs.dart';
import '../widgets/menu_item_card.dart';
import '../widgets/restaurant_header.dart';

/// The restaurant menu in the Atelier language: the restaurant block, the
/// sticky category rail and the dish rows. Arabic-first RTL, pure UI
/// (rule 12): renders [CatalogState] and forwards taps to the cubit / host
/// navigation.
class MenuScreen extends StatelessWidget {
  const MenuScreen({
    super.key,
    this.config = const CatalogConfig(),
    required this.onItemTap,
    this.onSearch,
    this.cartBar,
  });

  final CatalogConfig config;

  /// Host navigation to the dish detail route; the cubit's selection is
  /// already open when this fires.
  final ValueChanged<String> onItemTap;

  /// Host hook for the search button (shown only when provided).
  final VoidCallback? onSearch;

  /// Pinned cart summary bar ("عرض السلة — ٣ أصناف"), built by the host
  /// from the cart feature's events (features never import each other,
  /// rule 11).
  final Widget? cartBar;

  @override
  Widget build(BuildContext context) {
    return MidnightScaffold(
      tint: MidnightTint.amber,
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
            CatalogStatus.ready => Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(inset, 14, inset, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: RestaurantHeader(
                          restaurant: state.menu!.restaurant,
                          showRating: config.showRatings,
                        ),
                      ),
                      if (onSearch != null) ...[
                        const SizedBox(width: 12),
                        _SearchButton(onTap: onSearch!),
                      ],
                    ],
                  ),
                ),
                CategoryTabs(
                  categories: state.menu!.categories,
                  selectedId: state.selectedCategoryId,
                  onSelected: (id) =>
                      context.read<CatalogCubit>().selectCategory(id),
                  inset: inset,
                ),
                Expanded(
                  child: state.visibleItems.isEmpty
                      ? const _MenuEmpty()
                      : ListView(
                          padding: const EdgeInsets.only(bottom: 16),
                          children: [
                            for (final item in state.visibleItems)
                              MenuItemCard(
                                item: item,
                                onTap: () {
                                  context.read<CatalogCubit>().openItem(item.id);
                                  onItemTap(item.id);
                                },
                              ),
                          ],
                        ),
                ),
              ],
            ),
          };
        },
      ),
    );
  }
}

/// A square hairline affordance, the one button the menu header carries.
class _SearchButton extends StatelessWidget {
  const _SearchButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(border: Border.all(color: Midnight.line)),
        child: Icon(Icons.search, size: 16, color: Midnight.ink),
      ),
    );
  }
}

/// The empty category block: two lines, no illustration, no card.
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
              style: MidnightType.section.copyWith(color: Midnight.ink),
            ),
            const SizedBox(height: 6),
            Text(
              'جرّب قسم تاني',
              textAlign: TextAlign.center,
              style: MidnightType.body.copyWith(
                fontSize: 11,
                color: Midnight.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
