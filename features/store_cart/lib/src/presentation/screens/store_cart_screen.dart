import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/store_cart_cubit.dart';
import '../widgets/store_cart_format.dart';
import 'store_checkout_screen.dart';

Color get _violet => MidnightTint.violet.acc;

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
            body = ErrorRetry(
              message: state.errorMessage ?? 'حصل خطأ',
              onRetry: context.read<StoreCartCubit>().retry,
            );
          } else if (cart == null || cart.entries.isEmpty) {
            body = EmptyState(
              keyName: 'cart.empty',
              icon: Icons.shopping_bag_outlined,
              title: 'سلتك فاضية',
              message: 'لسه مضفتش أي منتج.',
              hint: 'اتفرج على المنتجات، وأي حاجة تضيفها هتلاقيها هنا.',
              actionLabel: 'اتفرج على المنتجات',
              onAction: () => Navigator.of(context).maybePop(),
              tint: MidnightTint.violet,
              badge: true,
            );
          } else {
            final progress = cart.freeShippingThreshold <= 0
                ? 1.0
                : ((cart.subtotal - cart.seasonDiscount) /
                          cart.freeShippingThreshold)
                      .clamp(0.0, 1.0);
            // The screen already centers its content in a 560px column, so
            // the list keeps the phone's own padding.
            body = ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              children: [
                if (cart.remainingForFreeShipping > 0) ...[
                  GlassCard(
                    radius: 14,
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.local_shipping_outlined,
                              size: 16,
                              color: _violet,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'الشحن المجاني',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Midnight.ink,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              'فاضل ${cartFormatPrice(cart.remainingForFreeShipping)}',
                              key: const Key('cart.shipping.remaining'),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: _violet,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 9),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 5,
                            color: _violet,
                            backgroundColor: Midnight.glass2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                for (final entry in cart.entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GlassCard(
                      radius: 18,
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              color: MidnightTint.violet.acc.withValues(
                                alpha: 0.180,
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: ContentImage(
                              imageUrl: entry.imageUrl,
                              iconKey: entry.iconKey,
                              iconSize: 30,
                              color: _violet,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        entry.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Midnight.ink,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          height: 1.35,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    GestureDetector(
                                      key: Key('cart.item.remove.${entry.id}'),
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => cubit.remove(entry.id),
                                      child: Padding(
                                        padding: const EdgeInsets.all(4),
                                        child: Icon(
                                          Icons.delete_outline,
                                          size: 18,
                                          color: SemanticColors.danger,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (entry.sizeLabel.isNotEmpty ||
                                    entry.colorLabel.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      [
                                        if (entry.sizeLabel.isNotEmpty)
                                          'مقاس ${entry.sizeLabel}',
                                        if (entry.colorLabel.isNotEmpty)
                                          entry.colorLabel,
                                      ].join(' — '),
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Midnight.muted,
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Text(
                                      cartFormatPrice(entry.lineTotal),
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w900,
                                        color: _violet,
                                      ),
                                    ),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.all(4),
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
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                // The promo-code row is hidden until applying a coupon is
                // backed by the server (no decorative control).
                const SizedBox(height: 6),
                GlassCard(
                  radius: 18,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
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
                      Divider(height: 18, color: Midnight.line),
                      _SummaryRow(
                        label: 'الإجمالي',
                        value: cartFormatPrice(cart.total),
                        bold: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Center(
                  child: TextButton(
                    key: const Key('cart.keep-shopping'),
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: Text(
                      'متابعة التسوق',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: _violet,
                      ),
                    ),
                  ),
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
                      color: SemanticColors.danger,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: body,
                  ),
                ),
              ),
              if (state.status == StoreCartStatus.ready &&
                  cart != null &&
                  cart.entries.isNotEmpty)
                _CheckoutBar(
                  total: cart.total,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BlocProvider.value(
                        value: cubit,
                        child: const StoreCheckoutScreen(),
                      ),
                    ),
                  ),
                ),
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
                  ? SemanticColors.successSoft
                  : (bold ? _violet : Midnight.ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// The pinned total and the one primary action of the cart.
class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({required this.total, required this.onPressed});

  final double total;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Midnight.bg,
        border: Border(top: BorderSide(color: Midnight.line)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'الإجمالي',
                    style: TextStyle(fontSize: 9.5, color: Midnight.muted),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    cartFormatPrice(total),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: Midnight.ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: GradientButton(
                  tint: MidnightTint.violet,
                  label: 'إتمام الشراء',
                  onPressed: onPressed,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
