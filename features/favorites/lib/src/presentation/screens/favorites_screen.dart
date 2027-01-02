import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/favorite_item.dart';
import '../../favorites_config.dart';
import '../cubit/favorites_cubit.dart';
import '../cubit/favorites_state.dart';
import '../../favorites_strings.dart';

Color get _amber => Midnight.action;

/// True when [lowered] names one of [words]. Arabic writes the article on the
/// word («البرجر»), so an Arabic word is looked for inside the name; a Latin
/// word has to be a whole word, or «Chocolate Cake» reads as a cola.
bool _says(String lowered, List<String> words) {
  final tokens = lowered.split(_latinSplit).toSet();
  return words.any((w) => _arabicLetter.hasMatch(w)
      ? lowered.contains(w)
      : tokens.contains(w));
}

final _arabicLetter = RegExp(r'[\u0600-\u06FF]');
final _latinSplit = RegExp(r'[^a-z0-9]+');

/// Dish glyph from a dish's name, in the app's own language: a favourite
/// written in English used to fall back to the generic glyph.
IconData _glyph(String name) {
  final lowered = name.toLowerCase();
  bool says(List<String> words) => _says(lowered, words);
  if (says(['برجر', 'burger'])) return Icons.lunch_dining;
  if (says(['شاورما', 'shawarma'])) return Icons.kebab_dining;
  if (says(['شيك', 'عصير', 'shake', 'juice'])) {
    return Icons.local_drink_outlined;
  }
  return Icons.restaurant;
}

/// The favorites screen (design restaurant/r14): a count header and a
/// two-column grid of dish cards with price, rating and "أضف للسلة".
/// Arabic-first RTL, pure UI (rule 12).
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, required this.config, this.strings});

  /// Null reads the app's own language at build time.
  final FavoritesStrings? strings;

  final FavoritesConfig config;

  @override
  Widget build(BuildContext context) {
    final tint = MidnightTint.app;
    final s = strings ?? FavoritesStrings.forAppLanguage;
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
              child: Text(s.empty, style: TextStyle(color: Midnight.muted)),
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
                    s: s,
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
                title: s.title,
                trailing: state.items.isEmpty
                    ? null
                    : Text(
                        s.count(state.items.length),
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
    required this.s,
  });

  final FavoriteItem item;
  final FavoritesStrings s;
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
                      label: s.remove(item.itemName),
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
              // The price is the number a customer is deciding on, so it gets
              // the room first: three quarters of the row against the rating's
              // one. Splitting the row evenly cut «125 EGP» down to «125 E…»
              // in English, where the symbol is three letters and not two.
              Flexible(
                flex: 3,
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
              if (ratingsVisible) ...[
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    '★ ${AppMoney.digits('${item.rating}')}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: Midnight.muted),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          // The dish's name belongs in the button: measured live, every card's
          // button read «أضف للسلة» and named no dish.
          Semantics(
            button: true,
            container: true,
            label: s.addToCartNamed(item.itemName),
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
                  s.addToCart,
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
