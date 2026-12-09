import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_cart.dart';
import '../cubit/store_cart_cubit.dart';
import '../widgets/store_cart_format.dart';

/// The checkout in the Atelier language: hairline sections, one accent on the
/// confirm action. Pure UI (rule 12).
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
            tint: MidnightTint.app,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border.all(color: Midnight.action),
                      ),
                      child: Icon(Icons.check, size: 30, color: Midnight.action),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'تم تأكيد طلبك',
                      style: MidnightType.brand.copyWith(color: Midnight.ink),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'رقم الطلب ${order.orderNumber}',
                      style: MidnightType.body.copyWith(color: Midnight.muted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'الإجمالي ${cartFormatPrice(order.total)}',
                      style: MidnightType.body.copyWith(color: Midnight.muted),
                    ),
                    const SizedBox(height: 22),
                    Material(
                      color: Midnight.action,
                      borderRadius: BorderRadius.circular(2),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(2),
                        onTap: () => ShellHome.backToHome(context),
                        child: SizedBox(
                          height: 48,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              child: Text(
                                'العودة للرئيسية',
                                style: MidnightType.bodyStrong.copyWith(
                                  color: Midnight.bg,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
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
            tint: MidnightTint.app,
            child: Center(
              child: Text(
                'السلة فاضية',
                style: MidnightType.body.copyWith(color: Midnight.muted),
              ),
            ),
          );
        }
        return MidnightScaffold(
          tint: MidnightTint.app,
          bottom: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
            decoration: BoxDecoration(
              color: Midnight.bg,
              border: Border(top: BorderSide(color: Midnight.line)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Material(
                  color: Midnight.action,
                  borderRadius: BorderRadius.circular(2),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(2),
                    onTap: state.checkingOut
                        ? null
                        : () => cubit.startCheckout(),
                    child: SizedBox(
                      height: 48,
                      child: Center(
                        child: state.checkingOut
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Midnight.bg,
                                  ),
                                ),
                              )
                            : Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    'تأكيد الطلب — ${cartFormatPrice(cart.total)}',
                                    maxLines: 1,
                                    style: MidnightType.bodyStrong.copyWith(
                                      color: Midnight.bg,
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
                if (state.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      state.errorMessage!,
                      textAlign: TextAlign.center,
                      style: MidnightType.label.copyWith(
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
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(
                        AppFrameInsets.of(context),
                        0,
                        AppFrameInsets.of(context),
                        20,
                      ),
                      children: [
                        const _SectionTitle('عنوان الشحن'),
                        Row(
                          children: [
                            Icon(
                              Icons.home_outlined,
                              size: 18,
                              color: Midnight.muted,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'المنزل',
                                    style: MidnightType.bodyStrong.copyWith(
                                      color: Midnight.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    state.addressLabel.isEmpty
                                        ? 'مفيش عنوان لسه — دوس تغيير'
                                        : state.addressLabel,
                                    style: MidnightType.label.copyWith(
                                      color: Midnight.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              key: const Key('checkout.change-address'),
                              onPressed: () => _editAddress(context, cubit),
                              style: TextButton.styleFrom(
                                minimumSize: const Size(44, 36),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              ),
                              child: Text(
                                'تغيير',
                                style: MidnightType.link.copyWith(
                                  color: Midnight.action,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Divider(height: 1, thickness: 1, color: Midnight.line),
                        const _SectionTitle('مدينة التوصيل'),
                        Row(
                          children: [
                            Icon(
                              Icons.location_city_outlined,
                              size: 18,
                              color: Midnight.muted,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    state.selectedCity?.name ??
                                        'مفيش مدينة مختارة',
                                    style: MidnightType.bodyStrong.copyWith(
                                      color: Midnight.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    state.cities.isEmpty
                                        ? 'المالك لسه مضيفش مدن توصيل، '
                                              'والتوصيل مش هيشتغل من غير مدينة.'
                                        : state.cart?.needsCity == true
                                        ? 'اختار المدينة عشان نحسب سعر التوصيل.'
                                        : state.cart?.shippingMethod ==
                                              ShippingMethod.pickup
                                        ? 'الاستلام من الفرع مش محتاج مدينة.'
                                        : 'سعر التوصيل '
                                              '${cartFormatPrice(state.selectedCity?.price ?? 0)}',
                                    style: MidnightType.label.copyWith(
                                      color: Midnight.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              key: const Key('checkout.change-city'),
                              onPressed: () => _pickCity(context, cubit, state),
                              style: TextButton.styleFrom(
                                minimumSize: const Size(44, 36),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              ),
                              child: Text(
                                'اختار',
                                style: MidnightType.link.copyWith(
                                  color: Midnight.action,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Divider(height: 1, thickness: 1, color: Midnight.line),
                        const _SectionTitle('طريقة الدفع'),
                        // The methods the server offers this user, never an
                        // invented card. No methods keeps cash on delivery.
                        for (final method in state.paymentMethods.isEmpty
                            ? const ['الدفع عند الاستلام']
                            : state.paymentMethods)
                          Column(
                            children: [
                              InkWell(
                                key: Key('checkout.payment.$method'),
                                onTap: () => cubit.selectPayment(method),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    children: [
                                      // A square selector: the atelier
                                      // language has no circles but the
                                      // colour swatches.
                                      Container(
                                        width: 18,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: state.paymentLabel == method
                                                ? Midnight.action
                                                : Midnight.line,
                                          ),
                                        ),
                                        child: state.paymentLabel == method
                                            ? Center(
                                                child: Container(
                                                  width: 8,
                                                  height: 8,
                                                  color: Midnight.action,
                                                ),
                                              )
                                            : null,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          method,
                                          style: MidnightType.body.copyWith(
                                            color: Midnight.ink,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: Midnight.line,
                              ),
                            ],
                          ),
                        // The online card is listed even when the store has
                        // no payment keys: a hidden option left the owner
                        // with no way to see that card payment was never
                        // offered, and no way to learn what it needs.
                        if (!state.paymentMethods.any(
                          (m) => m.contains('بطاقة') || m.contains('Paymob'),
                        ))
                          Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 18,
                                      height: 18,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Midnight.line,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'بطاقة — الدفع أونلاين على Paymob',
                                            style: MidnightType.body.copyWith(
                                              color: Midnight.muted,
                                            ),
                                          ),
                                          Text(
                                            'محتاج مفاتيح Paymob من لوحة التحكم',
                                            key: const Key(
                                              'checkout.card.unavailable',
                                            ),
                                            style: MidnightType.micro.copyWith(
                                              color: Midnight.muted,
                                              letterSpacing: 0,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: Midnight.line,
                              ),
                            ],
                          ),
                        _SectionTitle(
                          'المنتجات (${cartArabicDigits('${cart.entries.length}')})',
                        ),
                        for (final entry in cart.entries)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.name,
                                        style: MidnightType.body.copyWith(
                                          color: Midnight.muted,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      // The line price is the line total, so
                                      // the unit price is spelled out: a
                                      // reader adding the rows up is never
                                      // off by a quantity.
                                      if (entry.quantity > 1)
                                        Text(
                                          '${cartArabicDigits('${entry.quantity}')} قطع · ${cartFormatPrice(entry.unitPrice)} للقطعة',
                                          style: MidnightType.micro.copyWith(
                                            color: Midnight.muted,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                Text(
                                  cartFormatPrice(entry.lineTotal),
                                  style: MidnightType.bodyStrong.copyWith(
                                    color: Midnight.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        Divider(height: 1, thickness: 1, color: Midnight.line),
                        const SizedBox(height: 10),
                        _row('المجموع الفرعي', cartFormatPrice(cart.subtotal)),
                        if (cart.seasonDiscount > 0)
                          _row(
                            'خصم تخفيضات الموسم',
                            '${cartFormatPrice(cart.seasonDiscount)}',
                            accent: true,
                          ),
                        _row(
                          'الشحن',
                          cart.shippingCost == 0
                              ? 'مجاني'
                              : cartFormatPrice(cart.shippingCost),
                        ),
                        const SizedBox(height: 4),
                        Divider(height: 1, thickness: 1, color: Midnight.line),
                        const SizedBox(height: 4),
                        _row(
                          'الإجمالي',
                          cartFormatPrice(cart.total),
                          bold: true,
                        ),
                      ],
                    ),
                  ),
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
    bool accent = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: bold
                ? MidnightType.bodyStrong.copyWith(color: Midnight.ink)
                : MidnightType.label.copyWith(color: Midnight.muted),
          ),
          Text(
            value,
            style: bold
                ? MidnightType.bodyStrong.copyWith(color: Midnight.ink)
                : MidnightType.body.copyWith(
                    color: accent ? Midnight.action : Midnight.ink,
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
    padding: const EdgeInsets.only(top: 20, bottom: 10),
    child: Text(
      text,
      style: MidnightType.section.copyWith(color: Midnight.ink),
    ),
  );
}


/// The city the delivery is priced for. The list is the owner's, in the order
/// they added it, and a city carries the price the server will charge.
Future<void> _pickCity(
  BuildContext context,
  StoreCartCubit cubit,
  StoreCartState state,
) async {
  final picked = await showDialog<StoreShippingCity>(
    context: context,
    builder: (_) =>
        _CityDialog(cities: state.cities, current: state.selectedCity),
  );
  if (picked != null) await cubit.selectCity(picked);
}

class _CityDialog extends StatelessWidget {
  const _CityDialog({required this.cities, required this.current});

  final List<StoreShippingCity> cities;
  final StoreShippingCity? current;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('مدينة التوصيل'),
    content: SizedBox(
      width: 320,
      child: cities.isEmpty
          ? const Text('مفيش مدن توصيل لسه. صاحب المتجر لازم يضيف مدينة الأول.')
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final city in cities)
                  InkWell(
                    key: Key('checkout.city.${city.id}'),
                    onTap: () => Navigator.of(context).pop(city),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Icon(
                            city.id == current?.id
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            size: 18,
                            color: Midnight.muted,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              city.name,
                              style: MidnightType.bodyStrong.copyWith(
                                color: Midnight.ink,
                              ),
                            ),
                          ),
                          Text(
                            cartFormatPrice(city.price),
                            style: MidnightType.label.copyWith(
                              color: Midnight.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('إلغاء'),
      ),
    ],
  );
}

/// The shipping address belongs to the user: it is picked from the addresses
/// the server already holds, or typed once and saved to the server with the
/// city it belongs to, so the next order does not type it again.
Future<void> _editAddress(BuildContext context, StoreCartCubit cubit) async {
  final answer = await showDialog<(String, String)>(
    context: context,
    builder: (_) => _AddressDialog(
      initial: cubit.state.addressLabel,
      saved: cubit.state.addresses,
    ),
  );
  if (answer == null) return;
  final (kind, value) = answer;
  if (kind == 'saved') {
    final match = cubit.state.addresses
        .where((a) => a.id == value)
        .firstOrNull;
    if (match != null) await cubit.selectSavedAddress(match);
  } else {
    await cubit.saveAddress(value);
  }
}

/// Owns its text controller: the field outlives the future the caller awaits,
/// so the dialog disposes it, not the caller.
class _AddressDialog extends StatefulWidget {
  const _AddressDialog({required this.initial, required this.saved});

  final String initial;

  /// The addresses the server holds; tapping one picks it as it is.
  final List<StoreAddress> saved;

  @override
  State<_AddressDialog> createState() => _AddressDialogState();
}

class _AddressDialogState extends State<_AddressDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    Navigator.of(context).pop(('new', text));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('عنوان الشحن'),
    content: SizedBox(
      width: 340,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final address in widget.saved)
            InkWell(
              key: Key('checkout.address.saved.${address.id}'),
              onTap: () => Navigator.of(context).pop(('saved', address.id)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      address.label,
                      style: MidnightType.bodyStrong.copyWith(
                        color: Midnight.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      address.cityName.isEmpty
                          ? address.details
                          : '${address.details} · ${address.cityName}',
                      style: MidnightType.label.copyWith(
                        color: Midnight.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (widget.saved.isNotEmpty)
            Divider(height: 1, thickness: 1, color: Midnight.line),
          const SizedBox(height: 10),
          TextField(
            key: const Key('checkout.address-field'),
            controller: _controller,
            autofocus: true,
            minLines: 1,
            maxLines: 3,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              hintText: 'عنوان جديد: الشارع، رقم المبنى، علامة مميزة',
            ),
            onSubmitted: (_) => _save(),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('إلغاء'),
      ),
      TextButton(
        key: const Key('checkout.address-save'),
        onPressed: _save,
        child: const Text('حفظ'),
      ),
    ],
  );
}
