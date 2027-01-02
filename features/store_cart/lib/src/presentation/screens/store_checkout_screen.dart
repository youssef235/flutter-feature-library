import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_cart.dart';
import '../../store_cart_strings.dart';
import '../cubit/store_cart_cubit.dart';
import '../widgets/store_cart_format.dart';

/// The checkout in the Atelier language: hairline sections, one accent on the
/// confirm action. Pure UI (rule 12).
class StoreCheckoutScreen extends StatelessWidget {
  const StoreCheckoutScreen({super.key, this.strings});

  /// Null reads the app's own language at build time.
  final StoreCartStrings? strings;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? StoreCartStrings.forAppLanguage;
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
                      child: Icon(
                        Icons.check,
                        size: 30,
                        color: Midnight.action,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      s.orderConfirmed,
                      style: MidnightType.brand.copyWith(color: Midnight.ink),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.orderNumber(order.orderNumber),
                      style: MidnightType.body.copyWith(color: Midnight.muted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.totalWith(cartFormatPrice(order.total)),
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
                                s.backToHome,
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
                s.emptyCart,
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
                                    !cart.shippingPriced
                                        ? s.confirmOrder
                                        : s.confirmOrderWithTotal(
                                            cartFormatPrice(cart.total),
                                          ),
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
              MidnightAppBar(title: s.checkout),
              Expanded(
                child: _CheckoutBody(
                  sections: [
                    _SectionTitle(s.shippingAddress),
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
                                s.homeAddress,
                                style: MidnightType.bodyStrong.copyWith(
                                  color: Midnight.ink,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                state.addressLabel.isEmpty
                                    ? s.noAddressYet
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
                          onPressed: () => _editAddress(context, cubit, s),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(44, 36),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: Text(
                            s.change,
                            style: MidnightType.link.copyWith(
                              color: Midnight.action,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Divider(height: 1, thickness: 1, color: Midnight.line),
                    _SectionTitle(
                      state.cities.isEmpty ? s.pickupMethod : s.deliveryCity,
                    ),
                    if (state.cities.isEmpty)
                      _PickupRow(message: s.ownerNoCities, s: s)
                    else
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
                                  state.selectedCity?.name ?? s.noCityChosen,
                                  style: MidnightType.bodyStrong.copyWith(
                                    color: Midnight.ink,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  state.cities.isEmpty
                                      ? s.ownerNoCitiesNoDelivery
                                      : state.cart?.needsCity == true
                                      ? s.pickCityForPrice
                                      : state.cart?.shippingMethod ==
                                            ShippingMethod.pickup
                                      ? s.pickupNeedsNoCity
                                      : '${s.deliveryPrice} '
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
                            onPressed: () =>
                                _pickCity(context, cubit, state, s),
                            style: TextButton.styleFrom(
                              minimumSize: const Size(44, 36),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                            ),
                            child: Text(
                              state.selectedCity == null ? s.choose : s.change,
                              style: MidnightType.link.copyWith(
                                color: Midnight.action,
                              ),
                            ),
                          ),
                        ],
                      ),
                    Divider(height: 1, thickness: 1, color: Midnight.line),
                    _SectionTitle(s.paymentMethod),
                    // The methods the server offers this user, never an
                    // invented card. No methods keeps cash on delivery.
                    for (final method
                        in state.paymentMethods.isEmpty
                            ? [s.cashOnDeliveryOption]
                            : state.paymentMethods)
                      Column(
                        children: [
                          InkWell(
                            key: Key('checkout.payment.$method'),
                            onTap: () => cubit.selectPayment(method),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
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
                    _SectionTitle(
                      s.productsCount(cartArabicDigits('${cart.itemCount}')),
                    ),
                    for (final entry in cart.entries)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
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
                                      s.piecesEach(
                                        cartArabicDigits('${entry.quantity}'),
                                        cartFormatPrice(entry.unitPrice),
                                      ),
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
                  ],
                  summary: [
                    Divider(height: 1, thickness: 1, color: Midnight.line),
                    const SizedBox(height: 10),
                    _row(s.subtotal, cartFormatPrice(cart.subtotal)),
                    if (cart.seasonDiscount > 0)
                      _row(
                        s.seasonDiscount,
                        '${cartFormatPrice(cart.seasonDiscount)}',
                        accent: true,
                      ),
                    _row(
                      s.shipping,
                      // A delivery cart with no city yet has no shipping
                      // price: the server's 0 there is "not priced", not
                      // "free".
                      !cart.shippingPriced
                          ? s.decidedAfterCity
                          : cart.shippingCost == 0
                          ? s.free
                          : cartFormatPrice(cart.shippingCost),
                    ),
                    const SizedBox(height: 4),
                    Divider(height: 1, thickness: 1, color: Midnight.line),
                    const SizedBox(height: 4),
                    _row(
                      s.total,
                      !cart.shippingPriced
                          ? s.decidedAfterCity
                          : cartFormatPrice(cart.total),
                      bold: true,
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
          const SizedBox(width: 12),
          // A value can be a sentence («هيتحدد بعد اختيار المدينة»), not only
          // a price: it wraps at the end of the row instead of overflowing it.
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: bold
                  ? MidnightType.bodyStrong.copyWith(color: Midnight.ink)
                  : MidnightType.body.copyWith(
                      color: accent ? Midnight.action : Midnight.ink,
                    ),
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

/// The checkout's two blocks: what the customer chooses, and the summary they
/// read while choosing it.
///
/// A phone stacks them in one column. A wide screen puts the summary beside
/// the choices: the same column centred in 1280 left most of the window empty,
/// and the summary sat under a strip the customer had to scroll past to read
/// what they were paying.
class _CheckoutBody extends StatelessWidget {
  const _CheckoutBody({required this.sections, required this.summary});

  final List<Widget> sections;
  final List<Widget> summary;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1120),
      child: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= 900;
          // The side inset belongs to this column, not to the window. Padding
          // a 640-wide column with the window's inset left 120px of text on a
          // 1280 screen, and «مفيش مدينة مختارة» read one word per line.
          final side = wide ? 32.0 : 20.0;
          final pad = EdgeInsets.fromLTRB(side, 0, side, 20);
          if (!wide) {
            return ListView(padding: pad, children: [...sections, ...summary]);
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ListView(padding: pad, children: sections),
              ),
              const SizedBox(width: 32),
              SizedBox(
                width: 360,
                child: ListView(padding: pad, children: summary),
              ),
            ],
          );
        },
      ),
    ),
  );
}

/// The city the delivery is priced for. The list is the owner's, in the order
/// they added it, and a city carries the price the server will charge.
Future<void> _pickCity(
  BuildContext context,
  StoreCartCubit cubit,
  StoreCartState state,
  StoreCartStrings s,
) async {
  // A list with nothing in it is not a dialog: a button that opens a sheet of
  // no choices asks the customer to pick from nothing.
  if (state.cities.isEmpty) return;
  final picked = await showDialog<StoreShippingCity>(
    context: context,
    builder: (_) =>
        _CityDialog(cities: state.cities, current: state.selectedCity, s: s),
  );
  if (picked != null) await cubit.selectCity(picked);
}

/// The shipping line for a store that delivers nowhere yet: the order is
/// collected from the branch, so there is nothing to pick and no button that
/// would open an empty list.
class _PickupRow extends StatelessWidget {
  const _PickupRow({required this.message, this.s});

  final String message;

  /// Null reads the app's own language.
  final StoreCartStrings? s;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      children: [
        Icon(Icons.storefront_outlined, size: 18, color: Midnight.muted),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                (s ?? StoreCartStrings.forAppLanguage).pickupFromBranch,
                style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
              ),
              const SizedBox(height: 4),
              Text(
                message,
                style: MidnightType.label.copyWith(color: Midnight.muted),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _CityDialog extends StatelessWidget {
  const _CityDialog({required this.cities, required this.current, this.s});

  /// Null reads the app's own language.
  final StoreCartStrings? s;

  final List<StoreShippingCity> cities;
  final StoreShippingCity? current;

  @override
  Widget build(BuildContext context) {
    final t = s ?? StoreCartStrings.forAppLanguage;
    // The dialog's own direction follows the app, not the Arabic-first frame
    // around it, exactly as the shipping-address dialog beside it does: in an
    // English app this one put the title and the city rows on the wrong side
    // (31 Dec 2026).
    return Directionality(
      textDirection: AppMoney.language.isArabic
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: AlertDialog(
        title: Text(t.deliveryCity),
        content: SizedBox(
          width: 320,
          child: cities.isEmpty
              ? Text(t.noCitiesYet)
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
            child: Text(t.cancel),
          ),
        ],
      ),
    );
  }
}

/// The shipping address belongs to the user: it is picked from the addresses
/// the server already holds, or typed once and saved to the server with the
/// city it belongs to, so the next order does not type it again.
Future<void> _editAddress(
  BuildContext context,
  StoreCartCubit cubit,
  StoreCartStrings s,
) async {
  final answer = await showDialog<(String, String, String)>(
    context: context,
    builder: (_) => _AddressDialog(
      initial: cubit.state.addressLabel,
      saved: cubit.state.addresses,
      s: s,
    ),
  );
  if (answer == null) return;
  final (kind, value, phone) = answer;
  if (kind == 'saved') {
    final match = cubit.state.addresses.where((a) => a.id == value).firstOrNull;
    if (match != null) await cubit.selectSavedAddress(match);
  } else {
    await cubit.saveAddress(value, phone: phone);
  }
}

/// Owns its text controller: the field outlives the future the caller awaits,
/// so the dialog disposes it, not the caller.
class _AddressDialog extends StatefulWidget {
  const _AddressDialog({required this.initial, required this.saved, this.s});

  /// Null reads the app's own language.
  final StoreCartStrings? s;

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
  final _phoneController = TextEditingController();

  /// The delivery needs both halves; an empty one is refused with a reason
  /// instead of a Save that silently does nothing.
  bool _refused = false;

  @override
  void dispose() {
    _controller.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _save() {
    final text = _controller.text.trim();
    final phone = _phoneController.text.trim();
    if (text.isEmpty || phone.isEmpty) {
      setState(() => _refused = true);
      return;
    }
    Navigator.of(context).pop(('new', text, phone));
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.s ?? StoreCartStrings.forAppLanguage;
    // The dialog's own direction follows the app, not the Arabic-first frame
    // around it: in an English app the field's placeholder sat on the right
    // and wrapped the wrong way.
    return Directionality(
      textDirection: AppMoney.language.isArabic
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: AlertDialog(
        title: Text(t.shippingAddress),
        content: SizedBox(
          width: 340,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final address in widget.saved)
                InkWell(
                  key: Key('checkout.address.saved.${address.id}'),
                  onTap: () => Navigator.of(context).pop((
                    'saved',
                    address.id,
                    address.phone,
                  )),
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
                decoration: InputDecoration(hintText: t.newAddressHint),
                onSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('checkout.address-phone'),
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: t.addressPhoneLabel,
                  hintText: t.addressPhoneHint,
                ),
                onSubmitted: (_) => _save(),
              ),
              if (_refused) ...[
                const SizedBox(height: 8),
                Text(
                  t.addressPhoneRequired,
                  style: MidnightType.label.copyWith(
                    color: SemanticColors.danger,
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(t.cancel),
          ),
          TextButton(
            key: const Key('checkout.address-save'),
            onPressed: _save,
            child: Text(t.save),
          ),
        ],
      ),
    );
  }
}
