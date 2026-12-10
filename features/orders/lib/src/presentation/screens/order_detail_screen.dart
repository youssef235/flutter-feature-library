import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/order.dart';
import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';
import '../widgets/checkout_sections.dart';
import '../widgets/orders_format.dart';

/// The order detail screen (design restaurant/r11): header, items,
/// paid totals, address and payment, actions. Arabic-first RTL, pure UI
/// (rule 12). The host wires [onTrack], [onReorder] and [onHelp]
/// (rule 11); an action without a callback is not drawn.
/// The order step the payments side adds once Paymob settles an order. The
/// detail screen trusts it, and only it, for the paid status.
const String paidOnlineStep = 'اتدفع أونلاين';

class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({
    super.key,
    required this.onTrack,
    this.onReorder,
    this.onHelp,
  });

  /// Host navigation to the tracking screen for an ongoing order.
  final VoidCallback onTrack;
  final ValueChanged<Order>? onReorder;
  final ValueChanged<Order>? onHelp;

  Widget _fact(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Text(
          label,
          style: text.bodyMedium?.copyWith(
            fontSize: 11,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: text.labelLarge?.copyWith(color: scheme.onSurface),
          ),
        ),
      ],
    ),
  );

  Widget _bar({
    required String label,
    required VoidCallback onTap,
    Key? key,
    bool filled = false,
  }) => Material(
    key: key,
    color: filled ? scheme.primary : null,
    borderRadius: BorderRadius.circular(2),
    child: InkWell(
      borderRadius: BorderRadius.circular(2),
      onTap: onTap,
      child: Container(
        height: 46,
        alignment: Alignment.center,
        decoration: filled
            ? null
            : BoxDecoration(border: Border.all(color: scheme.outlineVariant)),
        child: Text(
          label,
          style: text.labelLarge?.copyWith(
            color: filled ? scheme.surface : scheme.onSurface,
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, state) {
        final order = state.selected;
        Widget body;
        if (order == null) {
          body = Center(
            child: Text(
              'اختار طلب من السجل',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          );
        } else {
          body = ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              Row(
                children: [
                  Text(
                    'طلب',
                    style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    order.orderNumber,
                    textDirection: TextDirection.ltr,
                    style: text.labelMedium?.copyWith(
                      color: scheme.primary,
                      fontFeatures: MidnightType.tabular,
                    ),
                  ),
                  const Spacer(),
                  StatusPill(status: order.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                order.restaurantName,
                style: MidnightType.displayXl.copyWith(color: scheme.onSurface),
              ),
              const SizedBox(height: 6),
              Text(
                order.placedLabel,
                style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 18),
              OrdersHeading('الأصناف (${ordersDigits('${order.itemCount}')})'),
              Column(
                children: [
                  for (final line in order.lines)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: scheme.outlineVariant),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    line.label,
                                    style: text.labelLarge?.copyWith(
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                  if (line.customization != null)
                                    Text(
                                      line.customization!,
                                      style: text.labelMedium?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Text(
                              ordersPrice(line.lineTotal),
                              style: text.labelLarge?.copyWith(
                                color: scheme.onSurface,
                                fontFeatures: MidnightType.tabular,
                              ),
                            ),
                          ],
                        ),
                      ),
                ],
              ),
              const SizedBox(height: 16),
              OrderTotalsCard(order: order),
              const SizedBox(height: 14),
              _fact('العنوان', order.addressLabel),
              _fact('الدفع', order.paymentLabel),
              // Only the gateway's own paid step makes an order paid; a
              // delivered order on cash on delivery says nothing here.
              if (order.steps.any(
                (s) =>
                    s.label == paidOnlineStep &&
                    s.state == TrackingStepState.done,
              ))
                _fact('حالة الدفع', 'تم الدفع بنجاح'),
              if (order.notes != null) _fact('ملاحظات', order.notes!),
              const SizedBox(height: 16),
              if (order.status.isOngoing) ...[
                _bar(
                  key: const Key('orders.track'),
                  label: 'تتبع الطلب',
                  filled: true,
                  onTap: onTrack,
                ),
                const SizedBox(height: 10),
              ],
              Row(
                children: [
                  if (onReorder != null)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(end: 10),
                        child: _bar(
                          key: const Key('orders.reorder'),
                          label: 'إعادة الطلب',
                          onTap: () => onReorder!(order),
                        ),
                      ),
                    ),
                  if (onHelp != null)
                    Expanded(
                      child: _bar(
                        key: const Key('orders.help'),
                        label: 'مساعدة',
                        onTap: () => onHelp!(order),
                      ),
                    ),
                ],
              ),
            ],
          );
        }
        return MidnightScaffold(
          tint: MidnightTint.app,
          child: Column(
            children: [
              const MidnightAppBar(title: 'تفاصيل الطلب'),
              Expanded(child: body),
            ],
          ),
        );
      },
    );
  }
}
