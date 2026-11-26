import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_cart.dart';
import '../cubit/store_cart_cubit.dart';
import '../widgets/store_cart_format.dart';

/// The s7 checkout: address card, shipping options, payment card, the
/// items recap, the summary, and تأكيد الطلب.
class StoreCheckoutScreen extends StatelessWidget {
  const StoreCheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(centerTitle: true, title: const Text('إتمام الشراء')),
        body: BlocBuilder<StoreCartCubit, StoreCartState>(
          builder: (context, state) {
            final cubit = context.read<StoreCartCubit>();
            // The confirm outcome wins over the now-empty cart.
            if (state.lastOrder != null) {
              final order = state.lastOrder!;
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_outline, size: 56),
                      const SizedBox(height: 12),
                      const Text('تم تأكيد طلبك',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      Text('رقم الطلب ${order.orderNumber}'),
                      Text('الإجمالي ${cartFormatPrice(order.total)}'),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () =>
                            Navigator.of(context).popUntil((r) => r.isFirst),
                        child: const Text('العودة للرئيسية'),
                      ),
                    ],
                  ),
                ),
              );
            }
            final cart = state.cart;
            if (cart == null || cart.entries.isEmpty) {
              return const Center(child: Text('السلة فاضية'));
            }
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const _SectionTitle('عنوان الشحن'),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.home_outlined),
                    title: const Text('المنزل',
                        style: TextStyle(
                            fontSize: 12.5, fontWeight: FontWeight.w800)),
                    subtitle: Text(state.addressLabel,
                        style: const TextStyle(fontSize: 10)),
                    trailing: TextButton(
                      onPressed: () {},
                      child: const Text('تغيير',
                          style: TextStyle(fontSize: 10)),
                    ),
                  ),
                ),
                const _SectionTitle('شركة الشحن'),
                Row(
                  children: [
                    for (final method in ShippingMethod.values)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: ChoiceChip(
                            selected: cart.shippingMethod == method,
                            onSelected: (_) =>
                                cubit.selectShipping(method),
                            label: Column(
                              children: [
                                Text(method.label,
                                    style: const TextStyle(fontSize: 11)),
                                Text(method.eta,
                                    style: const TextStyle(
                                        fontSize: 9, color: Colors.grey)),
                                Text(
                                  method.cost == 0
                                      ? 'مجانًا'
                                      : cartFormatPrice(method.cost),
                                  style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const _SectionTitle('طريقة الدفع'),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.credit_card),
                    title: Text(state.paymentLabel,
                        style: const TextStyle(fontSize: 12)),
                    subtitle: const Text('فيزا — تنتهي ٠٩/٢٨',
                        style: TextStyle(fontSize: 9.5)),
                    trailing: TextButton(
                      onPressed: () {},
                      child: const Text('تغيير',
                          style: TextStyle(fontSize: 10)),
                    ),
                  ),
                ),
                _SectionTitle(
                    'المنتجات (${cartArabicDigits('${cart.itemCount}')})'),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        for (final entry in cart.entries)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${entry.name} ×${cartArabicDigits('${entry.quantity}')}',
                                    style: const TextStyle(fontSize: 11),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(cartFormatPrice(entry.unitPrice),
                                    style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                _row('المجموع الفرعي', cartFormatPrice(cart.subtotal)),
                if (cart.seasonDiscount > 0)
                  _row('خصم تخفيضات الموسم',
                      '-${cartFormatPrice(cart.seasonDiscount)}'),
                _row(
                  'الشحن (${cart.shippingMethod.label})',
                  cart.shippingCost == 0
                      ? 'مجاني'
                      : cartFormatPrice(cart.shippingCost),
                ),
                const Divider(height: 18),
                _row('الإجمالي', cartFormatPrice(cart.total), bold: true),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: state.checkingOut
                      ? null
                      : () => cubit.confirmOrder(),
                  child: Text(state.checkingOut
                      ? 'جارٍ تأكيد الطلب…'
                      : 'تأكيد الطلب — ${cartFormatPrice(cart.total)}'),
                ),
                if (state.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(state.errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 11)),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 8),
        child: Text(text,
            style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.w800)),
      );
}
