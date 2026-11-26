import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/store_cart_cubit.dart';
import '../widgets/store_cart_format.dart';
import 'store_checkout_screen.dart';

/// The s6 cart: free-shipping progress, item lines with steppers, promo
/// affordance, summary, and the إتمام الشراء button.
class StoreCartScreen extends StatelessWidget {
  const StoreCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: const Text('سلة التسوق'),
          actions: [
            TextButton(
              onPressed: () => context.read<StoreCartCubit>().clear(),
              child: const Text('تفريغ'),
            ),
          ],
        ),
        body: BlocBuilder<StoreCartCubit, StoreCartState>(
          builder: (context, state) {
            if (state.status == StoreCartStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == StoreCartStatus.failure) {
              return Center(child: Text(state.errorMessage ?? 'حصل خطأ'));
            }
            final cart = state.cart;
            if (cart == null || cart.entries.isEmpty) {
              return const Center(child: Text('السلة فاضية'));
            }
            final cubit = context.read<StoreCartCubit>();
            final progress = cart.freeShippingThreshold <= 0
                ? 1.0
                : ((cart.subtotal - cart.seasonDiscount) /
                        cart.freeShippingThreshold)
                    .clamp(0.0, 1.0);
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (cart.remainingForFreeShipping > 0) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'فاضل ${cartFormatPrice(cart.remainingForFreeShipping)} لشحن مجاني',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(value: progress),
                  const SizedBox(height: 12),
                ],
                for (final entry in cart.entries)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(entry.name,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800)),
                                if (entry.sizeLabel.isNotEmpty ||
                                    entry.colorLabel.isNotEmpty)
                                  Padding(
                                    padding:
                                        const EdgeInsets.only(top: 3),
                                    child: Text(
                                      [
                                        if (entry.sizeLabel.isNotEmpty)
                                          'مقاس ${entry.sizeLabel}',
                                        if (entry.colorLabel.isNotEmpty)
                                          entry.colorLabel,
                                      ].join(' — '),
                                      style: const TextStyle(
                                          fontSize: 9.5,
                                          color: Colors.grey),
                                    ),
                                  ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                      cartFormatPrice(entry.lineTotal),
                                      style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800)),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove, size: 16),
                                onPressed: () => cubit.changeQuantity(
                                    entry.id, entry.quantity - 1),
                              ),
                              Text(cartArabicDigits('${entry.quantity}'),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800)),
                              IconButton(
                                icon: const Icon(Icons.add, size: 16),
                                onPressed: () => cubit.changeQuantity(
                                    entry.id, entry.quantity + 1),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.local_offer_outlined, size: 16),
                  label: const Text('عندك كود خصم؟ تطبيق'),
                ),
                const SizedBox(height: 12),
                _SummaryRow(
                    label: 'المجموع الفرعي',
                    value: cartFormatPrice(cart.subtotal)),
                if (cart.seasonDiscount > 0)
                  _SummaryRow(
                      label: 'خصم تخفيضات الموسم',
                      value: '-${cartFormatPrice(cart.seasonDiscount)}'),
                _SummaryRow(
                  label: 'الشحن',
                  value: cart.shippingCost == 0
                      ? 'مجاني'
                      : cartFormatPrice(cart.shippingCost),
                ),
                const Divider(height: 18),
                _SummaryRow(
                  label: 'الإجمالي',
                  value: cartFormatPrice(cart.total),
                  bold: true,
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => BlocProvider.value(
                              value: cubit,
                              child: const StoreCheckoutScreen()))),
                  child: Text('إتمام الشراء — ${cartFormatPrice(cart.total)}'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: const Text('متابعة التسوق'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(
      {required this.label, required this.value, this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
        fontSize: bold ? 13 : 11,
        fontWeight: bold ? FontWeight.w800 : FontWeight.w400);
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
