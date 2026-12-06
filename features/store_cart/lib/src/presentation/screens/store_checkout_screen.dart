import 'package:app_core/app_core.dart';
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
    return BlocBuilder<StoreCartCubit, StoreCartState>(
      builder: (context, state) {
        final cubit = context.read<StoreCartCubit>();
        // The confirm outcome wins over the now-empty cart.
        if (state.lastOrder != null) {
          final order = state.lastOrder!;
          return MidnightScaffold(
            tint: MidnightTint.violet,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle_outline, size: 56, color: _violet),
                    const SizedBox(height: 12),
                    Text(
                      'تم تأكيد طلبك',
                      style: TextStyle(
                        color: Midnight.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'رقم الطلب ${order.orderNumber}',
                      style: TextStyle(color: Midnight.label),
                    ),
                    Text(
                      'الإجمالي ${cartFormatPrice(order.total)}',
                      style: TextStyle(color: Midnight.label),
                    ),
                    const SizedBox(height: 16),
                    GradientButton(
                      tint: MidnightTint.violet,
                      label: 'العودة للرئيسية',
                      onPressed: () => ShellHome.backToHome(context),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        final cart = state.cart;
        if (cart == null || cart.entries.isEmpty) {
          return MidnightScaffold(
            tint: MidnightTint.violet,
            child: Center(
              child: Text(
                'السلة فاضية',
                style: TextStyle(color: Midnight.muted),
              ),
            ),
          );
        }
        return MidnightScaffold(
          tint: MidnightTint.violet,
          bottom: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
            decoration: BoxDecoration(
              color: Midnight.bg.withValues(alpha: 0.92),
              border: Border(top: BorderSide(color: Midnight.line)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GradientButton(
                  tint: MidnightTint.violet,
                  label: state.checkingOut
                      ? 'جارٍ تأكيد الطلب…'
                      : 'تأكيد الطلب — ${cartFormatPrice(cart.total)}',
                  onPressed: state.checkingOut
                      ? null
                      : () => cubit.startCheckout(),
                ),
                if (state.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      state.errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        color: SemanticColors.danger,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          child: Column(
            children: [
              const MidnightAppBar(title: 'إتمام الشراء'),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    AppFrameInsets.of(context),
                    0,
                    AppFrameInsets.of(context),
                    16,
                  ),
                  children: [
                    const _SectionTitle('عنوان الشحن'),
                    GlassCard(
                      radius: 18,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Midnight.glass2,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              Icons.home_outlined,
                              size: 20,
                              color: Midnight.ink,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'المنزل',
                                  style: TextStyle(
                                    color: Midnight.ink,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  state.addressLabel,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Midnight.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'تغيير',
                            style: TextStyle(
                              fontSize: 10,
                              color: _violet,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const _SectionTitle('شركة الشحن'),
                    Row(
                      children: [
                        for (final method in ShippingMethod.values)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsetsDirectional.only(end: 8),
                              child: GestureDetector(
                                onTap: () => cubit.selectShipping(method),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: cart.shippingMethod == method
                                        ? MidnightTint.violet.acc.withValues(
                                            alpha: 0.122,
                                          )
                                        : Midnight.glass,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: cart.shippingMethod == method
                                          ? _violet
                                          : Midnight.line,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        method.label,
                                        style: TextStyle(
                                          color: Midnight.ink,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        method.eta,
                                        style: TextStyle(
                                          fontSize: 9,
                                          color: Midnight.muted,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        method.cost == 0
                                            ? 'مجانًا'
                                            : cartFormatPrice(method.cost),
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: method.cost == 0
                                              ? SemanticColors.successSoft
                                              : _violet,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const _SectionTitle('طريقة الدفع'),
                    GlassCard(
                      radius: 18,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Icon(
                            Icons.credit_card,
                            size: 22,
                            color: Midnight.label,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.paymentLabel,
                                  style: TextStyle(
                                    color: Midnight.ink,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'فيزا — تنتهي ٠٩/٢٨',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    color: Midnight.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'تغيير',
                            style: TextStyle(
                              fontSize: 10,
                              color: _violet,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _SectionTitle(
                      'المنتجات (${cartArabicDigits('${cart.itemCount}')})',
                    ),
                    GlassCard(
                      radius: 18,
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          for (final entry in cart.entries)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${entry.name} ×${cartArabicDigits('${entry.quantity}')}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Midnight.label,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    cartFormatPrice(entry.lineTotal),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Midnight.ink,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    GlassCard(
                      radius: 18,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _row(
                            'المجموع الفرعي',
                            cartFormatPrice(cart.subtotal),
                          ),
                          if (cart.seasonDiscount > 0)
                            _row(
                              'خصم تخفيضات الموسم',
                              '-${cartFormatPrice(cart.seasonDiscount)}',
                              green: true,
                            ),
                          _row(
                            'الشحن (${cart.shippingMethod.label})',
                            cart.shippingCost == 0
                                ? 'مجاني'
                                : cartFormatPrice(cart.shippingCost),
                          ),
                          Divider(height: 20, color: Midnight.line),
                          _row(
                            'الإجمالي',
                            cartFormatPrice(cart.total),
                            bold: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _row(
    String label,
    String value, {
    bool bold = false,
    bool green = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: bold ? 14 : 11,
              fontWeight: bold ? FontWeight.w900 : FontWeight.w500,
              color: bold ? Midnight.ink : Midnight.label,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: bold ? 13 : 11,
              fontWeight: FontWeight.w800,
              color: green
                  ? SemanticColors.successSoft
                  : (bold ? _violet : Midnight.ink),
            ),
          ),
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
    padding: const EdgeInsets.only(top: 18, bottom: 12),
    child: Text(
      text,
      style: TextStyle(
        color: Midnight.ink,
        fontSize: 14,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

Color get _violet => MidnightTint.violet.acc;
