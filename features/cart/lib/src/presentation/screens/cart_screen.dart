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

/// The cart screen (design restaurant/r5): entries with quantity
/// steppers, clear action, promo field, totals card, checkout bar.
/// Arabic-first RTL, pure UI (rule 12).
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
    final tint = MidnightTint.amber;
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        final hasEntries = !state.cart.isEmpty;
        Widget body;
        if (state.status == CartStatus.loading ||
            state.status == CartStatus.initial) {
          body = const Center(child: CircularProgressIndicator());
        } else if (!hasEntries) {
          body = EmptyState(
            keyName: 'cart.empty',
            icon: Icons.shopping_basket_outlined,
            title: 'سلتك فاضية',
            message: 'لسه مضفتش أي منتج.',
            hint: 'اتفرج على المنتجات، وأي حاجة تضيفها هتلاقيها هنا.',
            tint: MidnightTint.amber,
            badge: true,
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
          tint: tint,
          bottom: !hasEntries
              ? null
              : Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GradientButton(
                        key: const Key('cart.checkout'),
                        tint: tint,
                        label: 'إتمام الطلب — ${cartPrice(state.cart.total)}',
                        onPressed: () {
                          context.read<CartCubit>().checkout();
                          onCheckout();
                        },
                      ),
                      const SizedBox(height: 10),
                      KeyedSubtree(
                        key: const Key('cart.addMore'),
                        child: GradientButton(
                          tint: tint,
                          ghost: true,
                          label: 'إضافة المزيد من المنيو',
                          onPressed: onAddMore,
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
                        child: const Text(
                          'تفريغ',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: SemanticColors.danger,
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
