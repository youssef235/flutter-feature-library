import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../catalog_config.dart';
import '../cubit/catalog_cubit.dart';
import '../cubit/catalog_state.dart';
import '../widgets/catalog_format.dart';
import '../widgets/dish_detail_widgets.dart';

/// The dish detail screen (design restaurant/r3): hero, description,
/// required size, optional extras, quantity, and the add-to-cart bar
/// with the live total. Arabic-first RTL, pure UI (rule 12).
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
    return BlocBuilder<CatalogCubit, CatalogState>(
      builder: (context, state) {
        final selection = state.selection;
        Widget body;
        if (selection == null) {
          body = Center(
            child: Text(
              'اختار طبق من المنيو',
              style: TextStyle(color: Midnight.muted),
            ),
          );
        } else {
          final item = selection.item;
          body = ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            children: [
              Container(
                height: 150,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: MidnightTint.amber.acc.withValues(alpha: 0.333),
                  ),
                  gradient: const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [Color(0xFF4A2C0E), Color(0xFF1F1408)],
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: ContentImage(
                  imageUrl: item.imageUrl,
                  iconKey: item.iconKey,
                  iconSize: 64,
                  color: MidnightTint.amber.acc,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      item.name,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Midnight.ink,
                      ),
                    ),
                  ),
                  if (item.badge != null) ...[
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: MidnightTint.amber.acc.withValues(alpha: 0.149),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.badge!,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: MidnightTint.amber.acc,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                children: [
                  if (config.showRatings && item.rating != null)
                    Text(
                      '★ ${catalogDigits('${item.rating}')} (${catalogDigits('${item.ratingCount ?? 0}')} تقييم)',
                      style: TextStyle(fontSize: 10, color: Midnight.muted),
                    ),
                  Text(
                    catalogDigits(state.menu?.restaurant.deliveryTime ?? ''),
                    style: TextStyle(fontSize: 10, color: Midnight.muted),
                  ),
                  if (config.showCalories && item.calories != null)
                    Text(
                      '${catalogDigits('${item.calories}')} سعر حراري',
                      style: TextStyle(fontSize: 10, color: Midnight.muted),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                item.description,
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.8,
                  color: Midnight.muted,
                ),
              ),
              const SizedBox(height: 18),
              if (item.sizes.isNotEmpty)
                SizeSelector(
                  selection: selection,
                  onSelected: (id) =>
                      context.read<CatalogCubit>().selectSize(id),
                ),
              ExtraSelector(
                selection: selection,
                onToggled: (id) => context.read<CatalogCubit>().toggleExtra(id),
              ),
            ],
          );
        }
        return MidnightScaffold(
          tint: MidnightTint.amber,
          bottom: selection == null
              ? null
              : AddToCartBar(
                  selection: selection,
                  onQuantityChanged: (q) =>
                      context.read<CatalogCubit>().setQuantity(q),
                  onAdd: () {
                    context.read<CatalogCubit>().addToCart();
                    onAdded();
                  },
                ),
          child: Column(
            children: [
              const MidnightAppBar(title: 'تفاصيل الطبق'),
              Expanded(child: body),
            ],
          ),
        );
      },
    );
  }
}
