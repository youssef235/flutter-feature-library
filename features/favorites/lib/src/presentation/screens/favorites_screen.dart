import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/favorite_item.dart';
import '../../favorites_config.dart';
import '../cubit/favorites_cubit.dart';
import '../cubit/favorites_state.dart';

/// The favorites screen (design restaurant/r14): a count header and one
/// card per dish with price, rating and "أضف للسلة". Arabic-first RTL,
/// pure UI (rule 12).
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, required this.config});

  final FavoritesConfig config;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('المفضلة'), centerTitle: true),
        body: SafeArea(
          child: BlocBuilder<FavoritesCubit, FavoritesState>(
            builder: (context, state) {
              if (state.status == FavoritesStatus.loading ||
                  state.status == FavoritesStatus.initial) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.items.isEmpty) {
                return const Center(
                    child: Text('لسه مفيش أصناف في المفضلة'));
              }
              final cubit = context.read<FavoritesCubit>();
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('${state.items.length} أصناف',
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  for (final item in state.items)
                    _FavoriteCard(
                      item: item,
                      ratingsVisible: config.ratingsVisible,
                      onAddToCart: () => cubit.addToCart(item),
                      onRemove: () => cubit.remove(item.itemId),
                    ),
                ],
              );
            },
          ),
        ),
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
    final theme = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(item.itemName, style: theme.titleMedium)),
                IconButton(
                  key: Key('favorites.remove.${item.itemId}'),
                  icon: const Icon(Icons.favorite, size: 20),
                  onPressed: onRemove,
                ),
              ],
            ),
            Text('${item.price.toStringAsFixed(0)} ج',
                style: theme.bodyMedium),
            if (ratingsVisible)
              Text('★ ${item.rating}', style: theme.bodySmall),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: Key('favorites.addToCart.${item.itemId}'),
                onPressed: onAddToCart,
                child: const Text('أضف للسلة'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
