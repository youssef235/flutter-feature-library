import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../catalog_config.dart';
import '../cubit/catalog_cubit.dart';
import '../cubit/catalog_state.dart';
import '../widgets/catalog_format.dart';
import '../widgets/dish_detail_widgets.dart';

/// The dish detail screen in the Atelier language: square photo, name,
/// facts, description, the required size, the optional extras and the bar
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
              style: MidnightType.body.copyWith(color: Midnight.muted),
            ),
          );
        } else {
          final item = selection.item;
          final facts = MidnightType.label.copyWith(
            color: Midnight.muted,
            fontSize: 10.5,
          );
          body = ListView(
            padding: EdgeInsets.zero,
            children: [
              if (item.imageUrl != null)
                SizedBox(
                  height: 220,
                  width: double.infinity,
                  child: ColoredBox(
                    color: Midnight.placeholder,
                    child: ContentImage(
                      imageUrl: item.imageUrl,
                      iconKey: item.iconKey,
                      color: Midnight.muted,
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.badge != null) ...[
                      Text(
                        item.badge!,
                        style: MidnightType.label.copyWith(
                          color: Midnight.accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                    Text(
                      item.name,
                      style: MidnightType.displayXl.copyWith(
                        fontSize: 20,
                        height: 1.35,
                        color: Midnight.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 16,
                      runSpacing: 4,
                      children: [
                        if (config.showRatings && item.rating != null)
                          Text(
                            '★ ${catalogDigits('${item.rating}')} '
                            '(${catalogDigits('${item.ratingCount ?? 0}')} تقييم)',
                            style: facts,
                          ),
                        Text(
                          catalogDigits(
                            state.menu?.restaurant.deliveryTime ?? '',
                          ),
                          style: facts,
                        ),
                        if (config.showCalories && item.calories != null)
                          Text(
                            '${catalogDigits('${item.calories}')} سعر حراري',
                            style: facts,
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      item.description,
                      style: MidnightType.body.copyWith(
                        color: Midnight.muted,
                        height: 1.7,
                      ),
                    ),
                    const SizedBox(height: 22),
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
                    const SizedBox(height: 20),
                  ],
                ),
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
