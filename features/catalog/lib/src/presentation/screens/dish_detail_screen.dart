import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../catalog_config.dart';
import '../cubit/catalog_cubit.dart';
import '../cubit/catalog_state.dart';
import '../widgets/dish_detail_widgets.dart';

/// The dish detail screen (design restaurant/r3): description, required
/// size, optional extras, quantity, and the add-to-cart bar with the
/// live total. Arabic-first RTL, pure UI (rule 12).
class DishDetailScreen extends StatelessWidget {
  const DishDetailScreen({
    super.key,
    this.config = const CatalogConfig(),
    required this.onAdded,
  });

  final CatalogConfig config;

  /// Host navigation back after a successful add (the cubit has already
  /// emitted DishAddedToCart).
  final VoidCallback onAdded;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('تفاصيل الطبق'), centerTitle: true),
        body: SafeArea(
          child: BlocBuilder<CatalogCubit, CatalogState>(
            builder: (context, state) {
              final selection = state.selection;
              if (selection == null) {
                return const Center(child: Text('اختار طبق من المنيو'));
              }
              final item = selection.item;
              final theme = Theme.of(context);
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(children: [
                    Expanded(
                        child: Text(item.name,
                            style: theme.textTheme.headlineSmall)),
                    if (item.badge != null)
                      Text(item.badge!, style: theme.textTheme.labelSmall),
                  ]),
                  const SizedBox(height: 8),
                  Wrap(spacing: 12, children: [
                    if (config.showRatings && item.rating != null)
                      Text('★ ${item.rating} (${item.ratingCount ?? 0} تقييم)',
                          style: theme.textTheme.bodySmall),
                    Text(state.menu?.restaurant.deliveryTime ?? '',
                        style: theme.textTheme.bodySmall),
                    if (config.showCalories && item.calories != null)
                      Text('${item.calories} سعر حراري',
                          style: theme.textTheme.bodySmall),
                  ]),
                  const SizedBox(height: 12),
                  Text(item.description, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 16),
                  if (item.sizes.isNotEmpty)
                    SizeSelector(
                      selection: selection,
                      onSelected: (id) =>
                          context.read<CatalogCubit>().selectSize(id),
                    ),
                  ExtraSelector(
                    selection: selection,
                    onToggled: (id) =>
                        context.read<CatalogCubit>().toggleExtra(id),
                  ),
                ],
              );
            },
          ),
        ),
        bottomNavigationBar: BlocBuilder<CatalogCubit, CatalogState>(
          builder: (context, state) {
            final selection = state.selection;
            if (selection == null) return const SizedBox.shrink();
            return AddToCartBar(
              selection: selection,
              onQuantityChanged: (q) =>
                  context.read<CatalogCubit>().setQuantity(q),
              onAdd: () {
                context.read<CatalogCubit>().addToCart();
                onAdded();
              },
            );
          },
        ),
      ),
    );
  }
}
