import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/checkout.dart';
import '../../orders_config.dart';
import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';
import '../widgets/checkout_sections.dart';
import '../widgets/orders_format.dart';

/// The checkout in the Atelier language: numbered sections, hairline rows
/// instead of cards, an underlined note field and one filled action.
/// Arabic-first RTL, pure UI (rule 12). The host may supply
/// [onChangeAddress] / [onChangePayment] to show the تغيير links (rule 11:
/// it wires the other features).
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

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, state) {
        final draft = state.draft;
        Widget body;
        if (draft == null) {
          body = Center(
            child: Text(
              'ابدأ الطلب من السلة',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          );
        } else {
          final pickup = draft.speed == DeliverySpeed.pickup;
          final parts = (draft.addressLabel ?? '').split(' — ');
          var section = 0;
          final addressNumber = pickup ? null : ++section;
          final speedNumber = ++section;
          final paymentNumber = ++section;
          body = ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            children: [
              if (!pickup) ...[
                OrdersHeading('عنوان التوصيل', number: addressNumber),
                _InfoRow(
                  title: draft.canConfirm ? parts.first : 'أضف عنوان التوصيل',
                  subtitle: draft.canConfirm
                      ? (parts.length > 1 ? parts.sublist(1).join(' — ') : '')
                      : 'مطلوب لإتمام الطلب',
                  onChange: onChangeAddress,
                ),
                const SizedBox(height: 20),
              ],
              DeliverySpeedPicker(
                number: speedNumber,
                selected: draft.speed,
                pickupEnabled: config.pickupEnabled,
                onSelected: (speed) =>
                    context.read<OrdersCubit>().selectSpeed(speed),
              ),
              const SizedBox(height: 22),
              OrdersHeading('طريقة الدفع', number: paymentNumber),
              _InfoRow(
                title: draft.paymentLabel,
                subtitle:
                    draft.paymentLabel == CheckoutDraft.defaultPaymentLabel
                    ? 'ادفع نقدًا عند وصول الطلب'
                    : '',
                onChange: onChangePayment,
              ),
              if (config.notesEnabled) ...[
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.only(bottom: 6),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: scheme.outlineVariant),
                    ),
                  ),
                  child: TextField(
                    key: const Key('orders.notes'),
                    style: text.bodyMedium?.copyWith(color: scheme.onSurface),
                    decoration: InputDecoration(
                      hintText: 'ملاحظات للمطعم أو الطيار (اختياري)...',
                      hintStyle: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (notes) =>
                        context.read<OrdersCubit>().setNotes(notes),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              CheckoutSummary(draft: draft),
            ],
          );
        }
        return MidnightScaffold(
          tint: MidnightTint.app,
          bottom: draft == null
              ? null
              : Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (state.status == OrdersStatus.failure &&
                          state.errorMessage != null)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(bottom: 8),
                          child: Text(
                            state.errorMessage!,
                            key: const Key('orders.confirm.error'),
                            textAlign: TextAlign.center,
                            style: text.bodyMedium?.copyWith(
                              color: scheme.primary,
                            ),
                          ),
                        ),
                      Material(
                    key: const Key('orders.confirm'),
                    color: state.status == OrdersStatus.placing ||
                            !draft.canConfirm
                        ? scheme.primary.withValues(alpha: .4)
                        : scheme.primary,
                    borderRadius: BorderRadius.circular(2),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(2),
                      onTap: state.status == OrdersStatus.placing ||
                              !draft.canConfirm
                          ? null
                          : () => context.read<OrdersCubit>().confirm(),
                      child: SizedBox(
                        height: 48,
                        child: Center(
                          child: Text(
                            'تأكيد الطلب — ${ordersPrice(draft.total)}',
                            style: text.labelLarge?.copyWith(
                              color: scheme.surface,
                            ),
                          ),
                        ),
                      ),
                    ),
                      ),
                    ],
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

/// A hairline row: a title, a muted second line and an optional accent link.
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.title,
    required this.subtitle,
    this.onChange,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: text.labelLarge?.copyWith(color: scheme.onSurface),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: text.bodyMedium?.copyWith(
                      fontSize: 11,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onChange != null)
            GestureDetector(
              onTap: onChange,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 12),
                child: Text(
                  'تغيير',
                  style: text.bodyMedium?.copyWith(color: scheme.primary),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
