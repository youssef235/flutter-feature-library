import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
  });

  final CatalogConfig config;

  /// Host navigation to the dish detail route; the cubit's selection is
  /// already open when this fires.
  final ValueChanged<String> onItemTap;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: BlocSelector<CatalogCubit, CatalogState, String>(
            selector: (state) => state.menu?.restaurant.name ?? '',
            builder: (context, name) => Text(name),
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: BlocBuilder<CatalogCubit, CatalogState>(
            builder: (context, state) {
              return switch (state.status) {
                CatalogStatus.initial ||
                CatalogStatus.loading =>
                  const Center(child: CircularProgressIndicator()),
                CatalogStatus.failure => Center(
                    child: Text(state.errorMessage ?? 'حصلت مشكلة')),
                CatalogStatus.ready => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RestaurantHeader(
                          restaurant: state.menu!.restaurant,
                          showRating: config.showRatings),
                      CategoryTabs(
                        categories: state.menu!.categories,
                        selectedId: state.selectedCategoryId,
                        onSelected: (id) =>
                            context.read<CatalogCubit>().selectCategory(id),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView(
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
        ),
      ),
    );
  }
}
