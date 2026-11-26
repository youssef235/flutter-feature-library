import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_favorite.dart';
import '../cubit/store_favorites_cubit.dart';

/// Western digits -> Arabic-Indic, matching the designs' numbers.
/// Local copy: features never import each other (rule 11).
String _digits(String value) {
  const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.split('').map((c) {
    final i = '0123456789'.indexOf(c);
    return i < 0 ? c : d[i];
  }).join();
}

String _price(num price) {
  final grouped = price.round().toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}٬');
  return '${_digits(grouped)} ج';
}

/// "٦ منتجات" / "منتج واحد" / "منتجين".
String countLabel(int n) {
  if (n == 1) return 'منتج واحد';
  if (n == 2) return 'منتجين';
  return '${_digits('$n')} منتجات';
}

/// The so1 favorites screen: the المفضلة header with the product count
/// and the 2-column product grid; the heart removes a card.
class StoreFavoritesScreen extends StatelessWidget {
  const StoreFavoritesScreen({
    super.key,
    required this.userId,
    this.gridColumns = 2,
  });

  final String userId;

  /// Mirrors StoreFavoritesConfig.gridColumns (rule 9).
  final int gridColumns;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(centerTitle: true, title: const Text('المفضلة')),
        body: BlocBuilder<StoreFavoritesCubit, StoreFavoritesState>(
          builder: (context, state) {
            if (state.status == StoreFavoritesStatus.loading ||
                state.status == StoreFavoritesStatus.idle) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == StoreFavoritesStatus.failure) {
              return Center(child: Text(state.errorMessage ?? 'حصل خطأ'));
            }
            final cubit = context.read<StoreFavoritesCubit>();
            if (state.favorites.isEmpty) {
              return const Center(
                  child: Text('لسه مضفتش حاجة للمفضلة'));
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                  child: Text(countLabel(state.count),
                      style: const TextStyle(
                          fontSize: 12, color: Colors.grey)),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(14),
                    gridDelegate:
                        SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: gridColumns,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.78,
                    ),
                    itemCount: state.favorites.length,
                    itemBuilder: (context, i) => _FavoriteCard(
                      product: state.favorites[i],
                      removing:
                          state.removingId == state.favorites[i].productId,
                      onHeart: () => cubit.remove(
                          userId, state.favorites[i].productId),
                      onTap: () => cubit
                          .openProduct(state.favorites[i].productId),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({
    required this.product,
    required this.removing,
    required this.onHeart,
    required this.onTap,
  });

  final StoreFavoriteProduct product;
  final bool removing;
  final VoidCallback onHeart;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: AlignmentDirectional.topEnd,
                child: removing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.favorite,
                            color: Colors.red, size: 20),
                        onPressed: onHeart,
                      ),
              ),
              const Spacer(),
              Text(product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w700)),
              Text(product.brand,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      const TextStyle(fontSize: 10, color: Colors.grey)),
              const SizedBox(height: 4),
              Text(_price(product.price),
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w900)),
            ],
          ),
        ),
      ),
    );
  }
}
