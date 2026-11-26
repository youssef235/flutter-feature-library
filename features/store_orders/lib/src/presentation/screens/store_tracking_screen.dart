import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_order.dart';
import '../cubit/store_orders_cubit.dart';
import 'store_orders_screen.dart' show arabicDigits, formatPrice;

/// The s12 tracking screen: courier + tracking number, the vertical
/// timeline, the product lines and the totals block.
class StoreTrackingScreen extends StatelessWidget {
  const StoreTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(centerTitle: true, title: const Text('تتبع الطلب')),
        body: BlocBuilder<StoreOrdersCubit, StoreOrdersState>(
          builder: (context, state) {
            if (state.detailStatus == StoreOrdersStatus.loading ||
                state.detailStatus == StoreOrdersStatus.idle) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.detailStatus == StoreOrdersStatus.failure ||
                state.detail == null) {
              return Center(child: Text(state.errorMessage ?? 'حصل خطأ'));
            }
            final order = state.detail!;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('طلب #${order.number}',
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('شحنتك ${order.statusLabel}',
                    style:
                        const TextStyle(fontSize: 12, color: Colors.grey)),
                if (order.courier.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.local_shipping_outlined),
                      title: Text(
                          '${order.courier} — رقم التتبع ${order.trackingNumber}',
                          style: const TextStyle(fontSize: 12)),
                      subtitle: Text(order.etaLabel,
                          style: const TextStyle(fontSize: 11)),
                    ),
                  ),
                ],
                if (order.steps.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  for (var i = 0; i < order.steps.length; i++)
                    _StepTile(
                      step: order.steps[i],
                      last: i == order.steps.length - 1,
                    ),
                ],
                if (order.lines.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Text('المنتجات',
                      style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  for (final line in order.lines) _LineTile(line: line),
                  const SizedBox(height: 10),
                  _Totals(order: order),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({required this.step, required this.last});

  final StoreOrderStep step;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (step.state) {
      StoreOrderStepState.done =>
        (Icons.check_circle, Colors.green),
      StoreOrderStepState.current =>
        (Icons.radio_button_checked, Colors.orange),
      StoreOrderStepState.pending =>
        (Icons.radio_button_off, Colors.grey),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(icon, size: 20, color: color),
            if (!last)
              Container(width: 1.5, height: 34, color: Colors.grey[300]),
          ],
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(step.title,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: step.state == StoreOrderStepState.pending
                          ? Colors.grey
                          : null)),
              if (step.subtitle.isNotEmpty)
                Text(step.subtitle,
                    style:
                        const TextStyle(fontSize: 11, color: Colors.grey)),
              if (step.atLabel.isNotEmpty)
                Text(step.atLabel,
                    style:
                        const TextStyle(fontSize: 10, color: Colors.grey)),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ],
    );
  }
}

class _LineTile extends StatelessWidget {
  const _LineTile({required this.line});

  final StoreOrderLine line;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.name, style: const TextStyle(fontSize: 12)),
                Text(
                    '${line.optionsLabel} ×${arabicDigits('${line.quantity}')}',
                    style:
                        const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
          ),
          Text(formatPrice(line.lineTotal),
              style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _Totals extends StatelessWidget {
  const _Totals({required this.order});

  final StoreOrderDetail order;

  @override
  Widget build(BuildContext context) {
    Widget row(String label, String value, {bool bold = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              Expanded(
                  child: Text(label,
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              bold ? FontWeight.w800 : FontWeight.w400))),
              Text(value,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          bold ? FontWeight.w900 : FontWeight.w600)),
            ],
          ),
        );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            row('المجموع الفرعي', formatPrice(order.subtotal)),
            row('خصم التخفيضات', '-${formatPrice(order.seasonDiscount)}'),
            row('الشحن', formatPrice(order.shippingCost)),
            const Divider(),
            row('الإجمالي', formatPrice(order.total), bold: true),
          ],
        ),
      ),
    );
  }
}
