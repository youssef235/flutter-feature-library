import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';
import '../widgets/orders_format.dart';

/// The confirmation screen in the Atelier language: kicker with the order
/// number, one display line, a three-dot status strip, hairline recap rows
/// and one filled action. Arabic-first RTL, pure UI (rule 12). The host
/// wires [onTrack] (rule 11).
class OrderConfirmScreen extends StatelessWidget {
  const OrderConfirmScreen({super.key, required this.onBackHome, this.onTrack});

  /// Host navigation back to the app's home.
  final VoidCallback onBackHome;

  /// Host navigation to live tracking; the button is hidden without it.
  final VoidCallback? onTrack;

  Widget _step(String label, {required bool done}) => Expanded(
    child: Column(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          label,
          style: text.labelMedium?.copyWith(
            color: done ? scheme.onSurface : scheme.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );

  Widget _stat(String value, String label) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          style: text.labelLarge?.copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    ),
  );

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Text(
          label,
          style: text.bodyMedium?.copyWith(
            fontSize: 11,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: text.labelLarge?.copyWith(
                color: scheme.onSurface,
                fontFeatures: MidnightType.tabular,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, state) {
        final order = state.lastPlaced;
        if (order == null) {
          return MidnightScaffold(
            child: Center(
              child: Text(
                'مفيش طلب حديث',
                style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
          );
        }
        return MidnightScaffold(
          bottom: Column(
            children: [
              if (onTrack != null)
                Material(
                  key: const Key('orders.trackLive'),
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(2),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(2),
                    onTap: onTrack,
                    child: SizedBox(
                      height: 48,
                      child: Center(
                        child: Text(
                          'تتبع الطلب مباشرة',
                          style: text.labelLarge?.copyWith(
                            color: scheme.surface,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              GestureDetector(
                key: const Key('orders.backHome'),
                behavior: HitTestBehavior.opaque,
                onTap: onBackHome,
                child: Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    'العودة للرئيسية',
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            children: [
              Row(
                children: [
                  Text(
                    order.orderNumber,
                    textDirection: TextDirection.ltr,
                    style: text.labelMedium?.copyWith(
                      color: scheme.primary,
                      fontFeatures: MidnightType.tabular,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      order.restaurantName,
                      style: text.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'تم استلام طلبك!',
                style: MidnightType.displayXl.copyWith(color: scheme.onSurface),
              ),
              const SizedBox(height: 10),
              Text(
                order.isPickup
                    ? 'أكّد المطعم طلبك وبدأ التحضير.\nهنبعتلك إشعار أول ما طلبك يبقى جاهز للاستلام.'
                    : 'أكّد المطعم طلبك وبدأ التحضير.\nهنبعتلك إشعار أول ما الطيار يتحرك.',
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: order.isPickup
                    ? [
                        _step('تم الطلب', done: true),
                        _step('جاهز للاستلام', done: false),
                      ]
                    : [
                        _step('تم الطلب', done: true),
                        _step('التحضير', done: true),
                        _step('التوصيل', done: false),
                      ],
              ),
              const SizedBox(height: 24),
              _row(
                'عدد الأصناف',
                '${ordersDigits('${order.itemCount}')} أصناف',
              ),
              _row(
                'الإجمالي المدفوع',
                '${ordersPrice(order.total)} — ${order.paymentLabel}',
              ),
              if (order.isPickup)
                _row('الاستلام من', 'الفرع')
              else
                _row('التوصيل إلى', order.addressLabel),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: scheme.outlineVariant),
                    bottom: BorderSide(color: scheme.outlineVariant),
                  ),
                ),
                child: Row(
                  children: [
                    _stat('١٥ دقيقة', 'وقت التحضير'),
                    if (!order.isPickup) ...[
                      _stat('٣٠ دقيقة', 'الوصول المتوقع'),
                      _stat('يُخصص قريبًا', 'الطيار'),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
