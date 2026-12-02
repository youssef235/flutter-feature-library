import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../catalog_config.dart';
import '../cubit/catalog_cubit.dart';
import '../cubit/catalog_state.dart';
import '../widgets/category_tabs.dart';
import '../widgets/menu_item_card.dart';
import '../widgets/restaurant_header.dart';

/// The restaurant menu (design restaurant/r2): header, category tabs,
/// dish cards. Arabic-first RTL, pure UI (rule 12): renders
/// [CatalogState] and forwards taps to the cubit / host navigation.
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
          final name = state.menu?.restaurant.name ?? '';
          return Column(
            children: [
              MidnightAppBar(
                title: name,
                trailing: onSearch == null
                    ? null
                    : GestureDetector(
                        onTap: onSearch,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: Midnight.glass2,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Midnight.line),
                          ),
                          child: Icon(
                            Icons.search,
                            size: 18,
                            color: Midnight.ink,
                          ),
                        ),
                      ),
              ),
              Expanded(
                child: switch (state.status) {
                  CatalogStatus.initial || CatalogStatus.loading =>
                    const Center(child: CircularProgressIndicator()),
                  CatalogStatus.failure => ErrorRetry(
                    message: state.errorMessage ?? 'حصلت مشكلة',
                    onRetry: context.read<CatalogCubit>().retry,
                  ),
                  CatalogStatus.ready => Column(
                    children: [
                      RestaurantHeader(
                        restaurant: state.menu!.restaurant,
                        showRating: config.showRatings,
                      ),
                      CategoryTabs(
                        categories: state.menu!.categories,
                        selectedId: state.selectedCategoryId,
                        onSelected: (id) =>
                            context.read<CatalogCubit>().selectCategory(id),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: state.visibleItems.isEmpty
                            ? const EmptyState(
                                icon: Icons.restaurant_menu_rounded,
                                message: 'لسه مفيش أصناف في القسم ده.',
                              )
                            : ListView(
                                padding: const EdgeInsets.only(bottom: 16),
                                children: [
                                  for (final item in state.visibleItems)
                                    MenuItemCard(
                                      item: item,
                                      onTap: () {
                                        context.read<CatalogCubit>().openItem(
                                          item.id,
                                        );
                                        onItemTap(item.id);
                                      },
                                    ),
                                ],
                              ),
                      ),
                    ],
                  ),
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
