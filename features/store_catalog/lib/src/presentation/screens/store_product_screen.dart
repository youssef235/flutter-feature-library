import 'package:app_core/app_core.dart';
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

  static Color _swatch(String label) {
    if (label.contains('بنفسج')) return const Color(0xFF8B5CF6);
    if (label.contains('أزرق') || label.contains('سماوي')) {
      return const Color(0xFF0EA5E9);
    }
    if (label.contains('أبيض')) return const Color(0xFFE5E7EB);
    if (label.contains('أسود') || label.contains('كحلي')) {
      return const Color(0xFF111827);
    }
    if (label.contains('أحمر') || label.contains('وردي')) {
      return const Color(0xFFF43F5E);
    }
    if (label.contains('أخضر')) return const Color(0xFF22C55E);
    if (label.contains('بني') || label.contains('جمل')) {
      return const Color(0xFF92400E);
    }
    return const Color(0xFF64748B);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StoreCatalogCubit, StoreCatalogState>(
      builder: (context, state) {
        final p = state.selectedProduct;
        if (p == null) {
          return MidnightScaffold(
            tint: MidnightTint.violet,
            child: Center(
              child: state.detailStatus == StoreCatalogStatus.failure
                  ? ErrorRetry(
                      message: state.errorMessage ?? 'حصل خطأ',
                      onRetry: context.read<StoreCatalogCubit>().retry,
                    )
                  : const CircularProgressIndicator(),
            ),
          );
        }
        _size ??= p.sizes.firstOrNull;
        _color ??= p.colors.firstOrNull;
        return MidnightScaffold(
          tint: MidnightTint.violet,
          bottom: Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
            decoration: BoxDecoration(
              color: Midnight.bg.withValues(alpha: 0.92),
              border: Border(top: BorderSide(color: Midnight.line)),
            ),
            child: Row(
              children: [
                GlassCard(
                  radius: 16,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Row(
                    textDirection: TextDirection.ltr,
                    children: [
                      _Step(
                        Icons.remove,
                        _quantity > 1,
                        () => setState(() => _quantity--),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          arabicDigits('$_quantity'),
                          style: TextStyle(
                            color: Midnight.ink,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      _Step(
                        Icons.add,
                        true,
                        () => setState(() => _quantity++),
                        filled: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GradientButton(
                    tint: MidnightTint.violet,
                    label: 'أضف للسلة — ${formatPrice(p.price * _quantity)}',
                    onPressed: () {
                      context.read<StoreCatalogCubit>().addToCart(
                        sizeLabel: _size ?? '',
                        colorLabel: _color ?? '',
                        quantity: _quantity,
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('اتضاف للسلة')),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          child: Column(
            children: [
              MidnightAppBar(
                title: 'تفاصيل المنتج',
                trailing: context.read<StoreCatalogCubit>().cartRoute == null
                    ? null
                    : GestureDetector(
                        key: const Key('store_product.cart'),
                        onTap: () => Navigator.of(context).pushNamed(
                          context.read<StoreCatalogCubit>().cartRoute!,
                        ),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: Midnight.glass2,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Midnight.line),
                          ),
                          child: Icon(
                            Icons.shopping_cart_outlined,
                            size: 16,
                            color: Midnight.ink,
                          ),
                        ),
                      ),
              ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                      children: [
                        Stack(
                          children: [
                            Container(
                              height: 280,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topRight,
                                  end: Alignment.bottomLeft,
                                  colors: [
                                    MidnightTint.violet.acc.withValues(
                                      alpha: 0.302,
                                    ),
                                    MidnightTint.violet.acc.withValues(
                                      alpha: 0.078,
                                    ),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: MidnightTint.violet.acc.withValues(
                                    alpha: 0.200,
                                  ),
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: ContentImage(
                                imageUrl: p.imageUrl,
                                iconKey: p.iconKey,
                                color: const Color(0xFF8B5CF6),
                                iconSize: 84,
                              ),
                            ),
                            PositionedDirectional(
                              top: 12,
                              start: 12,
                              child: GestureDetector(
                                key: const Key('store_product.heart'),
                                behavior: HitTestBehavior.opaque,
                                onTap: () => context
                                    .read<StoreCatalogCubit>()
                                    .toggleFavorite(p),
                                child: Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: const Color(0x66000000),
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: Icon(
                                    state.favoriteIds.contains(p.id)
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    size: 16,
                                    color: state.favoriteIds.contains(p.id)
                                        ? _violet
                                        : Midnight.label,
                                  ),
                                ),
                              ),
                            ),
                            if (p.discountPercent != null)
                              PositionedDirectional(
                                top: 12,
                                end: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEF4444),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: Text(
                                    '-${arabicDigits('${p.discountPercent}')}٪',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          p.name,
                          style: TextStyle(
                            color: Midnight.ink,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: MidnightTint.violet.acc.withValues(
                                alpha: 0.140,
                              ),
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: Text(
                              p.brand,
                              style: TextStyle(
                                fontSize: 10,
                                color: _violet,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: MidnightTint.amber.acc,
                            ),
                            Text(
                              ' ${arabicDigits(p.rating.toStringAsFixed(1))} '
                              '(${formatCount(p.ratingCount)} تقييم)',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: Midnight.label,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'بيع ${formatCount(p.soldCount)}+ مرة',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: Midnight.muted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Text(
                              formatPrice(p.price),
                              key: const Key('product.price'),
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                                color: _violet,
                              ),
                            ),
                            if (p.oldPrice != null) ...[
                              const SizedBox(width: 10),
                              Text(
                                formatPrice(p.oldPrice!),
                                key: const Key('product.old-price'),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Midnight.muted,
                                  decoration: TextDecoration.lineThrough,
                                  decorationColor: Midnight.muted,
                                ),
                              ),
                            ],
                            if (p.oldPrice != null &&
                                p.oldPrice! > p.price) ...[
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: _violet.withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'وفّر ${arabicDigits((100 - (p.price / p.oldPrice!) * 100).round().toString())}٪',
                                  key: const Key('product.discount'),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: _violet,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (p.sizes.isNotEmpty) ...[
                          const SizedBox(height: 22),
                          Text(
                            'المقاس EU — اختر مقاسك',
                            style: TextStyle(
                              color: Midnight.ink,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              for (final s in p.sizes)
                                GestureDetector(
                                  onTap: () => setState(() => _size = s),
                                  child: Container(
                                    width: 44,
                                    height: 44,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      gradient: _size == s
                                          ? MidnightTint.violet.gradient
                                          : null,
                                      color: _size == s
                                          ? null
                                          : Midnight.glass2,
                                      borderRadius: BorderRadius.circular(13),
                                      border: Border.all(
                                        color: _size == s
                                            ? Colors.transparent
                                            : Midnight.line,
                                      ),
                                    ),
                                    child: Text(
                                      s,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: _size == s
                                            ? MidnightTint.violet.ink
                                            : Midnight.ink,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                        if (p.colors.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Text(
                                'اللون',
                                style: TextStyle(
                                  color: Midnight.ink,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if ((_color ?? '').isNotEmpty) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Midnight.glass2,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(color: Midnight.line),
                                  ),
                                  child: Text(
                                    _color!,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: Midnight.label,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 12,
                            children: [
                              for (final c in p.colors)
                                GestureDetector(
                                  onTap: () => setState(() => _color = c),
                                  child: Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: _swatch(c),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: _color == c
                                            ? _violet
                                            : Midnight.line,
                                        width: _color == c ? 3 : 1,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 18),
                        GlassCard(
                          radius: 16,
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'الوصف',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Midnight.ink,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                p.description,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  height: 1.9,
                                  color: Midnight.label,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

Color get _violet => MidnightTint.violet.acc;

class _Step extends StatelessWidget {
  const _Step(this.icon, this.enabled, this.onTap, {this.filled = false});
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: enabled ? onTap : null,
    child: Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: filled ? _violet : Midnight.glass2,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Icon(
        icon,
        size: 15,
        color: filled ? MidnightTint.violet.ink : Midnight.label,
      ),
    ),
  );
}
