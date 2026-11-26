import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/store_catalog_cubit.dart';
import '../widgets/store_format.dart';

/// The product detail (design s4): image with discount badge, name,
/// brand — category, rating and sold counts, price with strikethrough,
/// EU size chips, color chips, description, quantity stepper, and
/// أضف للسلة with the live total.
class StoreProductScreen extends StatefulWidget {
  const StoreProductScreen({super.key});

  @override
  State<StoreProductScreen> createState() => _StoreProductScreenState();
}

class _StoreProductScreenState extends State<StoreProductScreen> {
  String? _size;
  String? _color;
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar:
            AppBar(title: const Text('تفاصيل المنتج'), centerTitle: true),
        body: BlocBuilder<StoreCatalogCubit, StoreCatalogState>(
          builder: (context, state) {
            final p = state.selectedProduct;
            if (p == null) {
              if (state.detailStatus == StoreCatalogStatus.failure) {
                return Center(
                    child: Text(state.errorMessage ?? 'حصل خطأ'));
              }
              return const Center(child: CircularProgressIndicator());
            }
            _size ??= p.sizes.firstOrNull;
            _color ??= p.colors.firstOrNull;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Stack(
                  children: [
                    Container(
                      height: 160,
                      decoration: BoxDecoration(
                        color: Colors.deepPurple.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Center(
                          child: Icon(Icons.shopping_bag_outlined,
                              color: Colors.deepPurple, size: 52)),
                    ),
                    if (p.discountPercent != null)
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                              '-${arabicDigits('${p.discountPercent}')}٪',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(p.name,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text('${p.brand} — ${p.categoryId}',
                    style: TextStyle(
                        fontSize: 11,
                        color:
                            Theme.of(context).textTheme.bodySmall?.color)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.star, size: 14, color: Colors.amber),
                    Text(
                        ' ${arabicDigits(p.rating.toStringAsFixed(1))} '
                        '(${formatCount(p.ratingCount)} تقييم)',
                        style: const TextStyle(fontSize: 11)),
                    const Spacer(),
                    Text('بيع ${formatCount(p.soldCount)}+ مرة',
                        style: TextStyle(
                            fontSize: 11,
                            color: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.color)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(formatPrice(p.price),
                        style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            color: Colors.deepPurple)),
                    if (p.oldPrice != null) ...[
                      const SizedBox(width: 8),
                      Text(formatPrice(p.oldPrice!),
                          style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.color,
                              decoration: TextDecoration.lineThrough)),
                    ],
                  ],
                ),
                if (p.sizes.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text('المقاس EU — اختر مقاسك',
                      style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final s in p.sizes)
                        ChoiceChip(
                          label: Text(s),
                          selected: _size == s,
                          onSelected: (_) => setState(() => _size = s),
                        ),
                    ],
                  ),
                ],
                if (p.colors.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text('اللون',
                      style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final c in p.colors)
                        ChoiceChip(
                          label: Text(c),
                          selected: _color == c,
                          onSelected: (_) => setState(() => _color = c),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                Text(p.description,
                    style: const TextStyle(fontSize: 12, height: 1.8)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    IconButton.outlined(
                      onPressed: _quantity > 1
                          ? () => setState(() => _quantity--)
                          : null,
                      icon: const Icon(Icons.remove),
                    ),
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(arabicDigits('$_quantity'),
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800)),
                    ),
                    IconButton.outlined(
                      onPressed: () => setState(() => _quantity++),
                      icon: const Icon(Icons.add),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          context.read<StoreCatalogCubit>().addToCart(
                                sizeLabel: _size ?? '',
                                colorLabel: _color ?? '',
                                quantity: _quantity,
                              );
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('اتضاف للسلة')));
                        },
                        child: Text(
                            'أضف للسلة — ${formatPrice(p.price * _quantity)}'),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
