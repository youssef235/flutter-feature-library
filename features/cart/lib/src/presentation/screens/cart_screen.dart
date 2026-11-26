import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../cart_config.dart';
import '../cubit/cart_cubit.dart';
import '../cubit/cart_state.dart';
import '../widgets/cart_entry_tile.dart';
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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('السلة'),
          centerTitle: true,
          actions: [
            BlocSelector<CartCubit, CartState, bool>(
              selector: (state) => !state.cart.isEmpty,
              builder: (context, hasEntries) => hasEntries
                  ? TextButton(
                      key: const Key('cart.clear'),
                      onPressed: () => context.read<CartCubit>().clearAll(),
                      child: const Text('تفريغ'),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
        body: SafeArea(
          child: BlocBuilder<CartCubit, CartState>(
            builder: (context, state) {
              if (state.status == CartStatus.loading ||
                  state.status == CartStatus.initial) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.cart.isEmpty) {
                return const Center(child: Text('سلتك فاضية لسه'));
              }
              final cart = state.cart;
              return ListView(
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
                  TextButton(
                    key: const Key('cart.addMore'),
                    onPressed: onAddMore,
                    child: const Text('إضافة المزيد من المنيو'),
                  ),
                  const SizedBox(height: 80),
                ],
              );
            },
          ),
        ),
        bottomNavigationBar: BlocBuilder<CartCubit, CartState>(
          builder: (context, state) {
            if (state.cart.isEmpty) return const SizedBox.shrink();
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  key: const Key('cart.checkout'),
                  onPressed: () {
                    context.read<CartCubit>().checkout();
                    onCheckout();
                  },
                  child: Text(
                      'إتمام الطلب — ${state.cart.total.toStringAsFixed(0)} ج'),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
