import 'package:app_core/app_core.dart';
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
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (m) => '${m[1]}٬',
  );
  return '${_digits(grouped)} ج';
}

/// "٦ منتجات" / "منتج واحد" / "منتجين".
String countLabel(int n) {
  if (n == 1) return 'منتج واحد';
  if (n == 2) return 'منتجين';
  return '${_digits('$n')} منتجات';
}

Color get _violet => MidnightTint.violet.acc;

IconData _icon(StoreFavoriteProduct p) {
  final n = '${p.productId} ${p.name}';
  if (n.contains('bag') || n.contains('شنطة'))
    return Icons.shopping_bag_outlined;
  if (n.contains('buds') || n.contains('سماعة') || n.contains('head')) {
    return Icons.headphones;
  }
  if (n.contains('watch') || n.contains('ساعة')) return Icons.watch_outlined;
  if (n.contains('tee') || n.contains('تيشيرت')) return Icons.checkroom;
  return Icons.snowshoeing;
}

/// The so1 favorites screen: the المفضلة header with the product count
/// and the 2-column product grid; the heart removes a card.
/// Pure UI (rule 12).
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
    return BlocBuilder<StoreFavoritesCubit, StoreFavoritesState>(
      builder: (context, state) {
        final cubit = context.read<StoreFavoritesCubit>();
        Widget body;
        if (state.status == StoreFavoritesStatus.loading ||
            state.status == StoreFavoritesStatus.idle) {
          body = const Center(child: CircularProgressIndicator());
        } else if (state.status == StoreFavoritesStatus.failure) {
          body = Center(
            child: Text(
              state.errorMessage ?? 'حصل خطأ',
              style: TextStyle(color: Midnight.muted),
            ),
          );
        } else if (state.favorites.isEmpty) {
          body = Center(
            child: Text(
              'لسه مضفتش حاجة للمفضلة',
              style: TextStyle(color: Midnight.muted),
            ),
          );
        } else {
          body = GridView.builder(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: gridColumns,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.84,
            ),
            itemCount: state.favorites.length,
            itemBuilder: (context, i) => _FavoriteCard(
              product: state.favorites[i],
              removing: state.removingId == state.favorites[i].productId,
              onHeart: () => cubit.remove(userId, state.favorites[i].productId),
              onTap: () => cubit.openProduct(state.favorites[i].productId),
            ),
          );
        }
        return MidnightScaffold(
          tint: MidnightTint.violet,
          child: Column(
            children: [
              MidnightAppBar(
                title: 'المفضلة',
                trailing: state.favorites.isEmpty
                    ? null
                    : Text(
                        countLabel(state.count),
                        style: TextStyle(fontSize: 11, color: Midnight.muted),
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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Midnight.glass,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Midnight.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [Color(0xFF241A45), Color(0xFF15102B)],
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(_icon(product), size: 46, color: _violet),
                    PositionedDirectional(
                      top: 8,
                      start: 8,
                      child: GestureDetector(
                        onTap: removing ? null : onHeart,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: const Color(0x99000000),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: removing
                              ? const Padding(
                                  padding: EdgeInsets.all(7),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.favorite,
                                  color: Color(0xFFF87171),
                                  size: 15,
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Midnight.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    product.brand,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 9.5, color: Midnight.muted),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: const Color(0xFF8B5CF6),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Icon(
                          Icons.shopping_cart_outlined,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _price(product.price),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w900,
                          color: _violet,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
