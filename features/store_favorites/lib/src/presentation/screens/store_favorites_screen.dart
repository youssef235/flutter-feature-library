import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_favorite.dart';
import '../../store_favorites_strings.dart';
import '../cubit/store_favorites_cubit.dart';

/// Western digits -> Arabic-Indic, matching the designs' numbers.
/// Local copy: features never import each other (rule 11).
String _digits(String value) => AppMoney.digits(value);

String _price(num price) => AppMoney.price(price);

/// "٦ منتجات" / "منتج واحد" / "منتجين" — in the app's own language.
String countLabel(int n, [StoreFavoritesStrings? strings]) =>
    (strings ?? StoreFavoritesStrings.forAppLanguage).count(n, _digits('$n'));

/// The so1 favorites screen: the المفضلة header with the product count
/// and the 2-column product grid; the heart removes a card.
/// Pure UI (rule 12).
class StoreFavoritesScreen extends StatelessWidget {
  const StoreFavoritesScreen({
    super.key,
    required this.userId,
    this.gridColumns = 2,
    this.strings,
  });

  /// Null reads the app's own language at build time.
  final StoreFavoritesStrings? strings;

  final String userId;

  /// Mirrors StoreFavoritesConfig.gridColumns (rule 9).
  final int gridColumns;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? StoreFavoritesStrings.forAppLanguage;
    return BlocBuilder<StoreFavoritesCubit, StoreFavoritesState>(
      builder: (context, state) {
        final cubit = context.read<StoreFavoritesCubit>();
        Widget body;
        if (state.status == StoreFavoritesStatus.idle) {
          // Nothing was ever requested (no signed-in user): say so instead
          // of spinning forever.
          body = Center(
            child: Text(
              s.signInToSee,
              style: MidnightType.body.copyWith(color: Midnight.muted),
            ),
          );
        } else if (state.status == StoreFavoritesStatus.loading) {
          body = const Center(child: CircularProgressIndicator());
        } else if (state.status == StoreFavoritesStatus.failure) {
          body = ErrorRetry(
            message: state.errorMessage ?? s.error,
            onRetry: context.read<StoreFavoritesCubit>().retry,
          );
        } else if (state.favorites.isEmpty) {
          body = Center(
            child: Text(
              s.empty,
              style: MidnightType.body.copyWith(color: Midnight.muted),
            ),
          );
        } else {
          body = GridView.builder(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: gridColumns,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.78,
            ),
            itemCount: state.favorites.length,
            itemBuilder: (context, i) => _FavoriteCard(
              s: s,
              product: state.favorites[i],
              removing: state.removingId == state.favorites[i].productId,
              onHeart: () => cubit.remove(userId, state.favorites[i].productId),
              onTap: () => cubit.openProduct(state.favorites[i].productId),
            ),
          );
        }
        return MidnightScaffold(
          tint: MidnightTint.app,
          child: Column(
            children: [
              MidnightAppBar(
                title: s.title,
                trailing: state.favorites.isEmpty
                    ? null
                    : Text(
                        countLabel(state.count, s),
                        style: MidnightType.micro.copyWith(
                          color: Midnight.muted,
                        ),
                      ),
              ),
              Expanded(child: body),
            ],
          ),
        );
      },
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({
    this.s,
    required this.product,
    required this.removing,
    required this.onHeart,
    required this.onTap,
  });

  /// Null reads the app's own language.
  final StoreFavoritesStrings? s;
  final StoreFavoriteProduct product;
  final bool removing;
  final VoidCallback onHeart;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = s ?? StoreFavoritesStrings.forAppLanguage;
    // Measured live on the store preview: the row's tap target reached the
    // tree as a nameless button under a named group, so a reader heard the
    // product and then a button with nothing to say.
    return Semantics(
      button: true,
      label: t.open(product.name),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AspectRatio(
                aspectRatio: 1,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      // Measured live at 390x844: the same products drew a
                      // tinted tile with the department's glyph on the home
                      // rail, and a grey hole with the generic picture glyph
                      // here. Same item, same treatment: the palette's tint,
                      // then the product's own glyph, then the department's.
                      color: Midnight.action.withValues(alpha: 0.06),
                      child: ContentImage(
                        imageUrl: product.imageUrl,
                        iconKey: product.iconKey,
                        categoryIconKey: product.categoryIconKey,
                        color: Midnight.action,
                      ),
                    ),
                    PositionedDirectional(
                      top: 0,
                      start: 0,
                      // Measured live: this heart reached the tree as a bare
                      // «button» with nothing to say, so a reader could not tell
                      // what it removes.
                      child: Semantics(
                        button: true,
                        container: true,
                        label: t.removeNamed(product.name),
                        onTap: removing ? null : onHeart,
                        excludeSemantics: true,
                        child: GestureDetector(
                          onTap: removing ? null : onHeart,
                          behavior: HitTestBehavior.opaque,
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: removing
                                ? const Padding(
                                    padding: EdgeInsets.all(14),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Icon(
                                    Icons.favorite,
                                    color: Midnight.action,
                                    size: 17,
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: MidnightSpace.x2 + 2),
            // The card's label already says the name; measured live, it was
            // read twice («افتح تيشيرت أوفرسايز تيشيرت أوفرسايز ...»).
            ExcludeSemantics(
              child: Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              product.brand,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: MidnightType.micro.copyWith(color: Midnight.muted),
            ),
            const SizedBox(height: MidnightSpace.x2),
            Row(
              children: [
                Flexible(
                  child: Text(
                    _price(product.price),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: MidnightType.bodyStrong.copyWith(
                      color: Midnight.ink,
                      fontFeatures: MidnightType.tabular,
                    ),
                  ),
                ),
                const Spacer(),
                // The remove control sits in the card itself: the heart is a
                // toggle people miss, so the label is the way out of the list.
                GestureDetector(
                  onTap: removing ? null : onHeart,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                    child: Text(
                      t.remove,
                      key: Key('favorite.remove.${product.productId}'),
                      style: MidnightType.body.copyWith(
                        fontSize: 11,
                        color: Midnight.action,
                      ),
                    ),
                  ),
                ),
                // The cart square that used to sit here had no tap at all: a
                // control that does nothing is worse than no control. The card
                // opens the product, which is where adding lives.
              ],
            ),
          ],
        ),
      ),
    );
  }
}
