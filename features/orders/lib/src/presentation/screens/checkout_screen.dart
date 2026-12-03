import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../orders_config.dart';
import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';
import '../widgets/checkout_sections.dart';
import '../widgets/orders_format.dart';

/// The checkout screen (design restaurant/r6): address, delivery speed,
/// payment, notes, totals, confirm bar. Arabic-first RTL, pure UI
/// (rule 12). The host may supply [onChangeAddress] / [onChangePayment]
/// to show the تغيير links (rule 11: it wires the other features).
class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({
    super.key,
    this.config = const OrdersConfig(),
    this.onChangeAddress,
    this.onChangePayment,
  });

  final OrdersConfig config;
  final VoidCallback? onChangeAddress;
  final VoidCallback? onChangePayment;

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onChange,
  }) {
    return GlassCard(
      radius: 18,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFF16261F),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, size: 24, color: ordersAmber),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: Midnight.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12.5, color: Midnight.muted),
                ),
              ],
            ),
          ),
          if (onChange != null)
            GestureDetector(
              onTap: onChange,
              child: const Text(
                'تغيير',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: ordersAmber,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tint = MidnightTint.amber;
    return BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, state) {
        final draft = state.draft;
        Widget body;
        if (draft == null) {
          body = Center(
            child: Text(
              'ابدأ الطلب من السلة',
              style: TextStyle(color: Midnight.muted),
            ),
          );
        } else {
          final parts = (draft.addressLabel ?? '').split(' — ');
          body = ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            children: [
              const OrdersHeading('عنوان التوصيل'),
              _infoCard(
                icon: Icons.location_on,
                title: draft.canConfirm ? parts.first : 'أضف عنوان التوصيل',
                subtitle: draft.canConfirm
                    ? (parts.length > 1 ? parts.sublist(1).join(' — ') : '')
                    : 'مطلوب لإتمام الطلب',
                onChange: onChangeAddress,
              ),
              const SizedBox(height: 14),
              DeliverySpeedPicker(
                selected: draft.speed,
                pickupEnabled: config.pickupEnabled,
                onSelected: (speed) =>
                    context.read<OrdersCubit>().selectSpeed(speed),
              ),
              const SizedBox(height: 14),
              const OrdersHeading('طريقة الدفع'),
              _infoCard(
                icon: Icons.credit_card,
                title: draft.paymentLabel,
                subtitle: 'ادفع نقدًا عند وصول الطلب',
                onChange: onChangePayment,
              ),
              if (config.notesEnabled) ...[
                const SizedBox(height: 12),
                TextField(
                  key: const Key('orders.notes'),
                  style: TextStyle(fontSize: 14.5, color: Midnight.ink),
                  decoration: InputDecoration(
                    hintText: 'ملاحظات للمطعم أو الطيار (اختياري)...',
                    hintStyle: TextStyle(fontSize: 13.5, color: Midnight.muted),
                    filled: true,
                    fillColor: Midnight.glass,
                    contentPadding: const EdgeInsets.all(16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide(color: Midnight.line),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide(color: Midnight.line),
                    ),
                  ),
                  onChanged: (notes) =>
                      context.read<OrdersCubit>().setNotes(notes),
                ),
              ],
              const SizedBox(height: 12),
              CheckoutSummary(draft: draft),
            ],
          );
        }
        return MidnightScaffold(
          tint: tint,
          bottom: draft == null
              ? null
              : Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: GradientButton(
                    key: const Key('orders.confirm'),
                    tint: tint,
                    label: 'تأكيد الطلب — ${ordersPrice(draft.total)}',
                    onPressed:
                        state.status == OrdersStatus.placing ||
                            !draft.canConfirm
                        ? null
                        : () => context.read<OrdersCubit>().confirm(),
                  ),
                ),
          child: Column(
            children: [
              const MidnightAppBar(title: 'إتمام الطلب'),
              Expanded(child: body),
            ],
          ),
        );
      },
    );
  }
}
