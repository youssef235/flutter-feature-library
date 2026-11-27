import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/store_cart_cubit.dart';
import '../widgets/store_cart_format.dart';
import 'store_checkout_screen.dart';

Color get _violet => MidnightTint.violet.acc;

IconData _itemIcon(String name) {
  if (name.contains('ساعة')) return Icons.watch_outlined;
  if (name.contains('تيشيرت') || name.contains('جاكيت')) {
    return Icons.checkroom;
  }
  if (name.contains('سماعة')) return Icons.headphones;
  if (name.contains('شنطة')) return Icons.shopping_bag_outlined;
  return Icons.snowshoeing;
}

/// The s6 cart: free-shipping progress, item lines with steppers, promo
/// affordance, summary, and the إتمام الشراء button. Pure UI (rule 12).
class StoreCartScreen extends StatelessWidget {
  const StoreCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MidnightScaffold(
      tint: MidnightTint.violet,
      child: BlocBuilder<StoreCartCubit, StoreCartState>(
        builder: (context, state) {
          final cubit = context.read<StoreCartCubit>();
          final cart = state.cart;
          Widget body;
          if (state.status == StoreCartStatus.loading) {
            body = const Center(child: CircularProgressIndicator());
          } else if (state.status == StoreCartStatus.failure) {
            body = Center(
              child: Text(
                state.errorMessage ?? 'حصل خطأ',
                style: TextStyle(color: Midnight.muted),
              ),
            );
          } else if (cart == null || cart.entries.isEmpty) {
            body = Center(
              child: Text(
                'السلة فاضية',
                style: TextStyle(color: Midnight.muted),
              ),
            );
          } else {
            final progress = cart.freeShippingThreshold <= 0
                ? 1.0
                : ((cart.subtotal - cart.seasonDiscount) /
                          cart.freeShippingThreshold)
                      .clamp(0.0, 1.0);
            body = ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              children: [
                if (cart.remainingForFreeShipping > 0) ...[
                  GlassCard(
                    radius: 14,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.local_shipping_outlined,
                          size: 16,
                          color: _violet,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'فاضل ${cartFormatPrice(cart.remainingForFreeShipping)} لشحن مجاني',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: Midnight.label,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 5,
                              color: _violet,
                              backgroundColor: Midnight.glass2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                for (final entry in cart.entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GlassCard(
                      radius: 18,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: MidnightTint.violet.acc.withValues(
                                alpha: 0.180,
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              _itemIcon(entry.name),
                              size: 26,
                              color: _violet,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.name,
                                  style: TextStyle(
                                    color: Midnight.ink,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (entry.sizeLabel.isNotEmpty ||
                                    entry.colorLabel.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      [
                                        if (entry.sizeLabel.isNotEmpty)
                                          'مقاس ${entry.sizeLabel}',
                                        if (entry.colorLabel.isNotEmpty)
                                          entry.colorLabel,
                                      ].join(' — '),
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        color: Midnight.muted,
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        color: Midnight.glass2,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: Midnight.line,
                                        ),
                                      ),
                                      child: Row(
                                        textDirection: TextDirection.ltr,
                                        children: [
                                          _Step(
                                            Icons.remove,
                                            () => cubit.changeQuantity(
                                              entry.id,
                                              entry.quantity - 1,
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                            ),
                                            child: Text(
                                              cartArabicDigits(
                                                '${entry.quantity}',
                                              ),
                                              style: TextStyle(
                                                color: Midnight.ink,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          _Step(
                                            Icons.add,
                                            () => cubit.changeQuantity(
                                              entry.id,
                                              entry.quantity + 1,
                                            ),
                                            filled: true,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      cartFormatPrice(entry.lineTotal),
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
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: MidnightTint.violet.acc.withValues(alpha: 0.400),
                    ),
                    color: Midnight.glass,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.card_giftcard,
                        size: 16,
                        color: Midnight.muted,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'عندك كود خصم؟',
                          style: TextStyle(fontSize: 11, color: Midnight.muted),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          gradient: MidnightTint.violet.gradient,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Text(
                          'تطبيق',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: MidnightTint.violet.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                GlassCard(
                  radius: 18,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _SummaryRow(
                        label: 'المجموع الفرعي',
                        value: cartFormatPrice(cart.subtotal),
                      ),
                      if (cart.seasonDiscount > 0)
                        _SummaryRow(
                          label: 'خصم تخفيضات الموسم',
                          value: '-${cartFormatPrice(cart.seasonDiscount)}',
                          green: true,
                        ),
                      _SummaryRow(
                        label: 'الشحن',
                        value: cart.shippingCost == 0
                            ? 'مجاني'
                            : cartFormatPrice(cart.shippingCost),
                      ),
                      Divider(height: 22, color: Midnight.line),
                      _SummaryRow(
                        label: 'الإجمالي',
                        value: cartFormatPrice(cart.total),
                        bold: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                GradientButton(
                  tint: MidnightTint.violet,
                  label: 'إتمام الشراء — ${cartFormatPrice(cart.total)}',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BlocProvider.value(
                        value: cubit,
                        child: const StoreCheckoutScreen(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                GradientButton(
                  tint: MidnightTint.violet,
                  ghost: true,
                  label: 'متابعة التسوق',
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            );
          }
          return Column(
            children: [
              MidnightAppBar(
                title: 'سلة التسوق',
                trailing: GestureDetector(
                  onTap: () => cubit.clear(),
                  child: const Text(
                    'تفريغ',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFFF87171),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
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

class _Step extends StatelessWidget {
  const _Step(this.icon, this.onTap, {this.filled = false});
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: filled ? _violet : Midnight.glass2,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        icon,
        size: 14,
        color: filled ? MidnightTint.violet.ink : Midnight.label,
      ),
    ),
  );
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.green = false,
  });

  final String label;
  final String value;
  final bool bold;
  final bool green;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: bold ? 14 : 11,
              fontWeight: bold ? FontWeight.w900 : FontWeight.w500,
              color: bold ? Midnight.ink : Midnight.label,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: bold ? 13 : 11,
              fontWeight: FontWeight.w800,
              color: green
                  ? const Color(0xFF4ADE80)
                  : (bold ? _violet : Midnight.ink),
            ),
          ),
        ],
      ),
    );
  }
}
