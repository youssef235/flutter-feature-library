import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../store_cart_strings.dart';
import '../cubit/store_cart_cubit.dart';
import '../widgets/store_cart_format.dart';
import 'store_checkout_screen.dart';

/// The cart in the Atelier language: hairlines instead of cards, square
/// thumbnails, one accent on the checkout action. Pure UI (rule 12).
class StoreCartScreen extends StatelessWidget {
  const StoreCartScreen({super.key, this.strings});

  /// Null reads the app's own language at build time.
  final StoreCartStrings? strings;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? StoreCartStrings.forAppLanguage;
    return MidnightScaffold(
      tint: MidnightTint.app,
      child: BlocBuilder<StoreCartCubit, StoreCartState>(
        builder: (context, state) {
          final cubit = context.read<StoreCartCubit>();
          final cart = state.cart;
          Widget body;
          if (state.status == StoreCartStatus.loading) {
            body = const Center(child: CircularProgressIndicator());
          } else if (state.status == StoreCartStatus.failure) {
            body = ErrorRetry(
              message: state.errorMessage ?? s.error,
              onRetry: context.read<StoreCartCubit>().retry,
            );
          } else if (cart == null || cart.entries.isEmpty) {
            body = EmptyState(
              keyName: 'cart.empty',
              icon: Icons.shopping_bag_outlined,
              title: s.emptyTitle,
              message: s.emptyMessage,
              hint: s.emptyHint,
              actionLabel: s.emptyAction,
              onAction: () => Navigator.of(context).maybePop(),
              tint: MidnightTint.app,
              badge: true,
            );
          } else {
            final progress = cart.freeShippingThreshold <= 0
                ? 1.0
                : ((cart.subtotal - cart.seasonDiscount) /
                          cart.freeShippingThreshold)
                      .clamp(0.0, 1.0);
            body = ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              children: [
                if (cart.remainingForFreeShipping > 0) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Icons.local_shipping_outlined,
                        size: 16,
                        color: Midnight.muted,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        s.freeShipping,
                        style: MidnightType.bodyStrong.copyWith(
                          color: Midnight.ink,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        s.remainingForFreeShipping(
                          cartFormatPrice(cart.remainingForFreeShipping),
                        ),
                        key: const Key('cart.shipping.remaining'),
                        style: MidnightType.label.copyWith(
                          color: Midnight.action,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: progress,
                    minHeight: 3,
                    color: Midnight.action,
                    backgroundColor: Midnight.line,
                  ),
                ],
                const SizedBox(height: 18),
                Divider(height: 1, thickness: 1, color: Midnight.line),
                for (final entry in cart.entries) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          color: Midnight.action.withValues(alpha: 0.06),
                          child: ContentImage(
                            imageUrl: entry.imageUrl,
                            iconKey: entry.iconKey,
                            iconSize: 26,
                            color: Midnight.action,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      // The product name is the shop's text;
                                      // its numbers follow the app.
                                      AppMoney.serverText(entry.name),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: MidnightType.bodyStrong.copyWith(
                                        color: Midnight.ink,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Semantics(
                                    button: true,
                                    label: s.deleteItem(cartSpokenName(entry)),
                                    child: GestureDetector(
                                      key: Key('cart.item.remove.${entry.id}'),
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => cubit.remove(entry.id),
                                      child: Padding(
                                        padding: const EdgeInsets.all(4),
                                        child: Icon(
                                          Icons.delete_outline,
                                          size: 18,
                                          color: Midnight.muted,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (entry.sizeLabel.isNotEmpty ||
                                  entry.colorLabel.isNotEmpty ||
                                  entry.quantity > 1)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    [
                                      if (entry.sizeLabel.isNotEmpty)
                                        s.size(
                                          AppMoney.normalizeDigits(
                                            entry.sizeLabel,
                                          ),
                                        ),
                                      if (entry.colorLabel.isNotEmpty)
                                        cartIsolate(
                                          AppMoney.serverText(entry.colorLabel),
                                        ),
                                      // The line price is the line total, so
                                      // the unit price is spelled out: a
                                      // reader adding the rows up is never
                                      // off by a quantity.
                                      if (entry.quantity > 1)
                                        '${cartFormatPrice(entry.unitPrice)} × ${cartArabicDigits('${entry.quantity}')}',
                                    ].join(' — '),
                                    style: MidnightType.label.copyWith(
                                      color: Midnight.muted,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Text(
                                    cartFormatPrice(entry.lineTotal),
                                    key: Key('cart.item.total.${entry.id}'),
                                    style: MidnightType.bodyStrong.copyWith(
                                      color: Midnight.ink,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Midnight.line),
                                    ),
                                    child: Row(
                                      textDirection: TextDirection.ltr,
                                      children: [
                                        _Step(
                                          Icons.remove,
                                          s.fewer(cartSpokenName(entry)),
                                          () => cubit.changeQuantity(
                                            entry.id,
                                            entry.quantity - 1,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                          ),
                                          child: Text(
                                            cartArabicDigits(
                                              '${entry.quantity}',
                                            ),
                                            style: MidnightType.bodyStrong
                                                .copyWith(color: Midnight.ink),
                                          ),
                                        ),
                                        _Step(
                                          Icons.add,
                                          s.more(cartSpokenName(entry)),
                                          () => cubit.changeQuantity(
                                            entry.id,
                                            entry.quantity + 1,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, thickness: 1, color: Midnight.line),
                ],
                const SizedBox(height: 20),
                _CouponRow(state: state, cubit: cubit, s: s),
                const SizedBox(height: 16),
                _SummaryRow(
                  label: s.subtotal,
                  value: cartFormatPrice(cart.subtotal),
                ),
                if (cart.seasonDiscount > 0)
                  _SummaryRow(
                    label: s.seasonDiscount,
                    value: '${cartFormatPrice(cart.seasonDiscount)}',
                    accent: true,
                  ),
                if (cart.couponDiscount > 0)
                  _SummaryRow(
                    key: const Key('cart.coupon.discount'),
                    label: s.couponDiscount,
                    value: '−${cartFormatPrice(cart.couponDiscount)}',
                    accent: true,
                  ),
                _SummaryRow(
                  label: s.shipping,
                  // Delivery with no city chosen is not free: it has no price
                  // yet. «مجاني» here was the 0 the server sends when it
                  // cannot price delivery, and it made the total a lie.
                  value: !cart.shippingPriced
                      ? s.decidedAfterCity
                      : cart.shippingCost == 0
                      ? s.free
                      : cartFormatPrice(cart.shippingCost),
                ),
                const SizedBox(height: 6),
                Divider(height: 1, thickness: 1, color: Midnight.line),
                const SizedBox(height: 6),
                _SummaryRow(
                  label: s.total,
                  value: !cart.shippingPriced
                      ? s.decidedAfterCity
                      : cartFormatPrice(cart.total),
                  bold: true,
                ),
                const SizedBox(height: 10),
                Center(
                  child: TextButton(
                    key: const Key('cart.keep-shopping'),
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: Text(
                      s.continueShopping,
                      style: MidnightType.link.copyWith(color: Midnight.ink),
                    ),
                  ),
                ),
              ],
            );
          }
          return Column(
            children: [
              MidnightAppBar(
                title: s.title,
                // Nothing to clear on an empty cart, so no clear action.
                trailing: cart == null || cart.entries.isEmpty
                    ? null
                    : GestureDetector(
                        key: const Key('cart.clear'),
                        onTap: () => cubit.clear(),
                        child: Text(
                          s.clear,
                          style: MidnightType.label.copyWith(
                            color: SemanticColors.danger,
                          ),
                        ),
                      ),
              ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: body,
                  ),
                ),
              ),
              if (state.status == StoreCartStatus.ready &&
                  cart != null &&
                  cart.entries.isNotEmpty)
                _CheckoutBar(
                  s: s,
                  total: !cart.shippingPriced
                      ? s.decidedAfterCity
                      : cartFormatPrice(cart.total),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BlocProvider.value(
                        value: cubit,
                        child: const StoreCheckoutScreen(),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// A stepper step: a hairline square with an ink glyph, never a filled block.
class _Step extends StatelessWidget {
  const _Step(this.icon, this.label, this.onTap);
  final IconData icon;

  /// What a screen reader says. The step is a bare icon, so without this the
  /// cart is a list of totals with no way to change a quantity.
  final String label;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 30,
        height: 30,
        child: Icon(icon, size: 15, color: Midnight.ink),
      ),
    ),
  );
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    super.key,
    required this.label,
    required this.value,
    this.bold = false,
    this.accent = false,
  });

  final String label;
  final String value;
  final bool bold;
  final bool accent;

  @override
  Widget build(BuildContext context) {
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

/// The pinned total and the one primary action of the cart.
class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({required this.total, required this.onPressed, this.s});

  /// Null reads the app's own language.
  final StoreCartStrings? s;

  /// The figure beside «الإجمالي», already formatted: a delivery cart with no
  /// city chosen has no final total to show.
  final String total;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = s ?? StoreCartStrings.forAppLanguage;
    return Container(
      decoration: BoxDecoration(
        color: Midnight.bg,
        border: Border(top: BorderSide(color: Midnight.line)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Row(
            children: [
              // The total may grow to six figures; it shrinks instead of
              // squeezing the action, and the action never clips its label.
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      t.total,
                      style: MidnightType.label.copyWith(color: Midnight.muted),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        total,
                        maxLines: 1,
                        style: MidnightType.bodyStrong.copyWith(
                          color: Midnight.ink,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Material(
                  color: Midnight.action,
                  child: InkWell(
                    onTap: onPressed,
                    child: SizedBox(
                      height: 48,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              t.checkout,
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// سطر كود الخصم: the customer types a code, the server checks it and prices
/// the discount. The row shows the server's own answer, never a guess.
class _CouponRow extends StatefulWidget {
  const _CouponRow({required this.state, required this.cubit, this.s});

  /// Null reads the app's own language.
  final StoreCartStrings? s;

  final StoreCartState state;
  final StoreCartCubit cubit;

  @override
  State<_CouponRow> createState() => _CouponRowState();
}

class _CouponRowState extends State<_CouponRow> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.s ?? StoreCartStrings.forAppLanguage;
    final cart = widget.state.cart;
    final code = cart?.couponCode ?? '';
    // The cart may price a coupon without echoing its code; the discount is
    // still the server's, so the row offers «إزالة» either way.
    final applied = code.isNotEmpty
        ? t.couponCode(code)
        : ((cart?.couponDiscount ?? 0) > 0 ? t.couponApplied : '');
    if (applied.isNotEmpty) {
      return Row(
        children: [
          Expanded(
            child: Text(
              applied,
              key: const Key('cart.coupon.applied'),
              style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
            ),
          ),
          TextButton(
            key: const Key('cart.coupon.remove'),
            onPressed: widget.state.couponBusy
                ? null
                : widget.cubit.removeCoupon,
            child: Text(
              t.remove,
              style: MidnightType.link.copyWith(color: Midnight.accent),
            ),
          ),
        ],
      );
    }
    final error = widget.state.couponError ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                container: true,
                child: TextField(
                  key: const Key('cart.coupon.field'),
                  controller: _controller,
                  textInputAction: TextInputAction.done,
                  onSubmitted: widget.cubit.applyCoupon,
                  style: MidnightType.body.copyWith(color: Midnight.ink),
                  decoration: InputDecoration(
                    hintText: t.couponHint,
                    hintStyle: MidnightType.body.copyWith(
                      color: Midnight.muted,
                    ),
                    isDense: true,
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Midnight.line),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Midnight.accent),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              key: const Key('cart.coupon.apply'),
              onPressed: widget.state.couponBusy
                  ? null
                  : () => widget.cubit.applyCoupon(_controller.text),
              child: Text(
                widget.state.couponBusy ? t.checking : t.apply,
                style: MidnightType.link.copyWith(color: Midnight.accent),
              ),
            ),
          ],
        ),
        if (error.isNotEmpty)
          // Its own node: merged into the field it used to rename the textbox
          // to «هذا الكود غير موجود», so a reader lost the field's own name.
          Semantics(
            container: true,
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                error,
                key: const Key('cart.coupon.error'),
                style: MidnightType.label.copyWith(color: Midnight.ink),
              ),
            ),
          ),
      ],
    );
  }
}
