import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_order.dart';
import '../cubit/store_orders_cubit.dart';
import 'store_orders_screen.dart' show arabicDigits, formatPrice;

Color get _violet => MidnightTint.violet.acc;

IconData _lineIcon(StoreOrderLine l) {
  final n = l.productId + l.name;
  if (n.contains('watch') || n.contains('ساعة')) return Icons.watch_outlined;
  if (n.contains('tee') || n.contains('تيشيرت')) return Icons.checkroom;
  if (n.contains('buds') || n.contains('سماعة')) return Icons.headphones;
  return Icons.snowshoeing;
}

/// The s12 tracking screen: courier + tracking number, the vertical
/// timeline, the product lines and the totals block. Pure UI (rule 12).
class StoreTrackingScreen extends StatelessWidget {
  const StoreTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StoreOrdersCubit, StoreOrdersState>(
      builder: (context, state) {
        final order = state.detail;
        final title = order == null ? 'تتبع الطلب' : 'طلب #${order.number}';
        Widget body;
        if (state.detailStatus == StoreOrdersStatus.loading ||
            state.detailStatus == StoreOrdersStatus.idle) {
          body = const Center(child: CircularProgressIndicator());
        } else if (state.detailStatus == StoreOrdersStatus.failure ||
            order == null) {
          body = Center(
            child: Text(
              state.errorMessage ?? 'حصل خطأ',
              style: TextStyle(color: Midnight.muted),
            ),
          );
        } else {
          body = ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              if (order.courier.isNotEmpty)
                GlassCard(
                  radius: 18,
                  child: Row(
                    children: [
                      Icon(
                        Icons.local_shipping_outlined,
                        color: _violet,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'شحنتك ${order.statusLabel}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Midnight.ink,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${order.courier} — رقم التتبع ${order.trackingNumber}',
                              style: TextStyle(
                                fontSize: 10,
                                color: Midnight.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: MidnightTint.violet.acc.withValues(
                            alpha: 0.180,
                          ),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Text(
                          order.etaLabel,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Midnight.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (order.steps.isNotEmpty) ...[
                const SizedBox(height: 14),
                GlassCard(
                  radius: 20,
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
                  child: Column(
                    children: [
                      for (var i = 0; i < order.steps.length; i++)
                        _StepTile(
                          step: order.steps[i],
                          last: i == order.steps.length - 1,
                        ),
                    ],
                  ),
                ),
              ],
              if (order.lines.isNotEmpty) ...[
                const SizedBox(height: 14),
                GlassCard(
                  radius: 20,
                  child: Column(
                    children: [
                      for (final line in order.lines) _LineTile(line: line),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _Totals(order: order),
              ],
            ],
          );
        }
        return MidnightScaffold(
          tint: MidnightTint.violet,
          child: Column(
            children: [
              MidnightAppBar(title: title),
              Expanded(child: body),
            ],
          ),
        );
      },
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({required this.step, required this.last});

  final StoreOrderStep step;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final done = step.state == StoreOrderStepState.done;
    final current = step.state == StoreOrderStepState.current;
    final pending = step.state == StoreOrderStepState.pending;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done
                        ? const Color(0xFF8B5CF6)
                        : current
                        ? MidnightTint.violet.acc.withValues(alpha: 0.200)
                        : const Color(0xFF232A40),
                    border: current
                        ? Border.all(color: _violet, width: 2)
                        : null,
                  ),
                  child: done
                      ? const Icon(Icons.check, size: 13, color: Colors.white)
                      : null,
                ),
                if (!last)
                  Expanded(child: Container(width: 2, color: Midnight.line)),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: current
                          ? _violet
                          : pending
                          ? Midnight.label
                          : Midnight.ink,
                    ),
                  ),
                  if (step.subtitle.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      step.subtitle,
                      style: TextStyle(fontSize: 10, color: Midnight.muted),
                    ),
                  ],
                  if (step.atLabel.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      step.atLabel,
                      style: TextStyle(fontSize: 9.5, color: Midnight.muted),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LineTile extends StatelessWidget {
  const _LineTile({required this.line});

  final StoreOrderLine line;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF1B1433),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_lineIcon(line), size: 22, color: _violet),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.name,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Midnight.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${line.optionsLabel} ×${arabicDigits('${line.quantity}')}',
                  style: TextStyle(fontSize: 10, color: Midnight.muted),
                ),
              ],
            ),
          ),
          Text(
            formatPrice(line.lineTotal),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: _violet,
            ),
          ),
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
    Widget row(String label, String value, {bool bold = false, Color? color}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: bold ? 14 : 12,
                    fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                    color: bold ? Midnight.ink : Midnight.label,
                  ),
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: bold ? 15 : 12,
                  fontWeight: FontWeight.w900,
                  color: color ?? (bold ? _violet : Midnight.ink),
                ),
              ),
            ],
          ),
        );
    return GlassCard(
      radius: 20,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          row('المجموع الفرعي', formatPrice(order.subtotal)),
          row(
            'خصم التخفيضات',
            '-${formatPrice(order.seasonDiscount)}',
            color: const Color(0xFF34D399),
          ),
          row('الشحن', formatPrice(order.shippingCost)),
          Divider(color: Midnight.line, height: 14),
          row('الإجمالي', formatPrice(order.total), bold: true),
        ],
      ),
    );
  }
}
