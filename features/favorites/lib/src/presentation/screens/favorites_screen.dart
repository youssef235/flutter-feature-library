import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/favorite_item.dart';
import '../../favorites_config.dart';
import '../cubit/favorites_cubit.dart';
import '../cubit/favorites_state.dart';

Color get _amber => Midnight.action;

String _ar(String v) {
  const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return v.split('').map((c) {
    final i = '0123456789'.indexOf(c);
    return i < 0 ? c : d[i];
  }).join();
}

IconData _glyph(String name) {
  if (name.contains('برجر')) return Icons.lunch_dining;
  if (name.contains('شاورما')) return Icons.kebab_dining;
  if (name.contains('شيك') || name.contains('عصير')) {
    return Icons.local_drink_outlined;
  }
  return Icons.restaurant;
}

/// The favorites screen (design restaurant/r14): a count header and a
/// two-column grid of dish cards with price, rating and "أضف للسلة".
/// Arabic-first RTL, pure UI (rule 12).
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, required this.config});

  final FavoritesConfig config;

  @override
  Widget build(BuildContext context) {
    final tint = MidnightTint.app;
    return MidnightScaffold(
      tint: tint,
      child: BlocBuilder<FavoritesCubit, FavoritesState>(
        builder: (context, state) {
          Widget body;
          if (state.status == FavoritesStatus.loading ||
              state.status == FavoritesStatus.initial) {
            body = const Center(child: CircularProgressIndicator());
          } else if (state.items.isEmpty) {
            body = Center(
              child: Text(
                'لسه مفيش أصناف في المفضلة',
                style: TextStyle(color: Midnight.muted),
              ),
            );
          } else {
            final cubit = context.read<FavoritesCubit>();
            // A fixed two-column grid stretched each card on a wide preview
            // until the photo alone was taller than the viewport and the
            // name, price and button sat below the fold. Cap the card width
            // instead and let the column count follow the space, the same way
            // the menu grid does.
            body = GridView.extent(
              maxCrossAxisExtent: 176,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: .86,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              children: [
                for (final item in state.items)
                  _FavoriteCard(
                    item: item,
                    ratingsVisible: config.ratingsVisible,
                    onAddToCart: () => cubit.addToCart(item),
                    onRemove: () => cubit.remove(item.itemId),
                  ),
              ],
            );
          }
          return Column(
            children: [
              MidnightAppBar(
                title: 'المفضلة',
                trailing: state.items.isEmpty
                    ? null
                    : Text(
                        '${_ar('${state.items.length}')} أصناف',
                        style: TextStyle(fontSize: 11, color: Midnight.muted),
                      ),
              ),
              Expanded(child: body),
            ],
          );
        },
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({
    required this.item,
    required this.ratingsVisible,
    required this.onAddToCart,
    required this.onRemove,
  });

  final FavoriteItem item;
  final bool ratingsVisible;
  final VoidCallback onAddToCart;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 18,
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF2A1A0C),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Icon(_glyph(item.itemName), size: 40, color: _amber),
                  ),
                  PositionedDirectional(
                    top: 6,
                    start: 6,
                    // Measured on the live restaurant favourites screen: the
                    // heart reached the tree as a bare «button» with nothing
                    // to say, so a reader could not tell what it removes.
                    child: Semantics(
                      button: true,
                      container: true,
                      label: 'شيل ${item.itemName} من المفضلة',
                      onTap: onRemove,
                      excludeSemantics: true,
                      child: GestureDetector(
                        key: Key('favorites.remove.${item.itemId}'),
                        onTap: onRemove,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: const Color(0xCC0F172A),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(Icons.favorite, size: 15, color: _amber),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.itemName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: Midnight.ink,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              // The card is as narrow as the space allows, so the price gives
              // way instead of pushing the rating out of the row: a long price
              // ellipsises rather than overflowing the card.
              Flexible(
                child: Text(
                  AppMoney.price(item.price),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: _amber,
                  ),
                ),
              ),
              const Spacer(),
              if (ratingsVisible)
                Flexible(
                  child: Text(
                    '★ ${_ar('${item.rating}')}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: Midnight.muted),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          // The dish's name belongs in the button: measured live, every card's
          // button read «أضف للسلة» and named no dish.
          Semantics(
            button: true,
            container: true,
            label: 'ضيف ${item.itemName} للسلة',
            onTap: onAddToCart,
            excludeSemantics: true,
            child: GestureDetector(
              key: Key('favorites.addToCart.${item.itemId}'),
              onTap: onAddToCart,
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: Midnight.glass2,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: Midnight.line),
                ),
                child: Text(
                  'أضف للسلة',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Midnight.ink,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
