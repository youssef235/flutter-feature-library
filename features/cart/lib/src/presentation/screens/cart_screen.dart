import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../cart_config.dart';
import '../cubit/cart_cubit.dart';
import '../cubit/cart_state.dart';
import '../widgets/cart_entry_tile.dart';
import '../widgets/cart_format.dart';
import '../widgets/cart_summary.dart';
import '../widgets/coupon_field.dart';

/// The cart in the Atelier language: entry rows split by hairlines, the promo
/// line, the totals and the one filled action. Arabic-first RTL, pure UI
/// (rule 12).
class CartScreen extends StatelessWidget {
  const CartScreen({
    super.key,
    this.config = const CartConfig(),
    required this.onAddMore,
    required this.onCheckout,
  });

  final CartConfig config;

  /// Host navigation back to the menu ("إضافة المزيد من المنيو").
  final VoidCallback onAddMore;

  /// Host navigation into checkout after the cubit emits the event.
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        final hasEntries = !state.cart.isEmpty;
        Widget body;
        if (state.status == CartStatus.loading ||
            state.status == CartStatus.initial) {
          body = const Center(child: CircularProgressIndicator());
        } else if (!hasEntries) {
          body = Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'سلتك فاضية',
                    key: const Key('cart.empty.title'),
                    textAlign: TextAlign.center,
                    style: MidnightType.section.copyWith(color: Midnight.ink),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'لسه مضفتش أي منتج.',
                    textAlign: TextAlign.center,
                    style: MidnightType.body.copyWith(
                      fontSize: 11,
                      color: Midnight.muted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'اتفرج على المنتجات، وأي حاجة تضيفها هتلاقيها هنا.',
                    key: const Key('cart.empty.hint'),
                    textAlign: TextAlign.center,
                    style: MidnightType.body.copyWith(
                      fontSize: 11,
                      color: Midnight.muted,
                    ),
                  ),
                ],
              ),
            ),
          );
        } else {
          final cart = state.cart;
          body = ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              for (var i = 0; i < cart.entries.length; i++)
                CartEntryTile(
                  entry: cart.entries[i],
                  onQuantityChanged: (q) =>
                      context.read<CartCubit>().setQuantity(i, q),
                ),
              if (config.couponsEnabled)
                CouponField(
                  errorText: state.couponError,
                  onApply: (code) =>
                      context.read<CartCubit>().applyCoupon(code),
                ),
              CartSummary(cart: cart, config: config),
            ],
          );
        }
        return MidnightScaffold(
          tint: MidnightTint.amber,
          bottom: !hasEntries
              ? null
              : Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Material(
                        key: const Key('cart.checkout'),
                        color: Midnight.accent,
                        borderRadius: BorderRadius.circular(2),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(2),
                          onTap: () {
                            context.read<CartCubit>().checkout();
                            onCheckout();
                          },
                          child: SizedBox(
                            height: 48,
                            child: Center(
                              child: Text(
                                'إتمام الطلب — '
                                '${cartPrice(state.cart.total)}',
                                style: MidnightType.bodyStrong.copyWith(
                                  color: Midnight.bg,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        key: const Key('cart.addMore'),
                        behavior: HitTestBehavior.opaque,
                        onTap: onAddMore,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Text(
                            'إضافة المزيد من المنيو',
                            style: MidnightType.body.copyWith(
                              color: Midnight.muted,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
          child: Column(
            children: [
              MidnightAppBar(
                title: 'السلة',
                trailing: !hasEntries
                    ? null
                    : GestureDetector(
                        key: const Key('cart.clear'),
                        onTap: () => context.read<CartCubit>().clearAll(),
                        child: Text(
                          'تفريغ',
                          style: MidnightType.body.copyWith(
                            color: Midnight.accent,
                          ),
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
