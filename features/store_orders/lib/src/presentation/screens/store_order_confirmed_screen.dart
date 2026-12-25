import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../store_orders_strings.dart';
import 'store_orders_screen.dart' show arabicDigits, formatPrice;

/// The order confirmation in the Atelier language: a square accent mark, type
/// that carries the news, the recap as hairline rows, one accent action and a
/// quiet link. Pure UI (rule 12): the host supplies the order facts and wires
/// the callbacks (rule 11).
class StoreOrderConfirmedScreen extends StatelessWidget {
  const StoreOrderConfirmedScreen({
    super.key,
    required this.customerName,
    required this.orderNumber,
    required this.itemCount,
    required this.total,
    required this.etaLabel,
    required this.courier,
    this.onTrack,
    this.onContinueShopping,
    this.strings,
  });

  /// Null reads the app's own language at build time.
  final StoreOrdersStrings? strings;

  final String customerName;
  final String orderNumber;
  final int itemCount;
  final double total;
  final String etaLabel;

  /// Kept for the hosts that pass it, never shown: the courier company is
  /// not a step the customer chose, so the recap leaves it out.
  final String courier;
  final VoidCallback? onTrack;
  final VoidCallback? onContinueShopping;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? StoreOrdersStrings.forAppLanguage;
    Widget row(String k, String v, {bool accent = false, bool last = false}) =>
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Text(
                    k,
                    style: MidnightType.label.copyWith(color: Midnight.muted),
                  ),
                  const Spacer(),
                  Text(
                    v,
                    style: MidnightType.bodyStrong.copyWith(
                      color: accent ? Midnight.action : Midnight.ink,
                    ),
                  ),
                ],
              ),
            ),
            if (!last) Divider(height: 1, thickness: 1, color: Midnight.line),
          ],
        );

    return MidnightScaffold(
      tint: MidnightTint.app,
      bottom: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Midnight.line)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              color: Midnight.action,
              child: InkWell(
                onTap: onTrack,
                child: SizedBox(
                  height: 48,
                  child: Center(
                    child: Text(
                      s.trackOrder,
                      style: MidnightType.bodyStrong.copyWith(
                        color: Midnight.bg,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: onContinueShopping,
              child: Text(
                s.continueShopping,
                style: MidnightType.link.copyWith(color: Midnight.ink),
              ),
            ),
          ],
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 44, 20, 20),
        children: [
          Center(
            child: Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: Midnight.action),
              ),
              child: Icon(Icons.check, size: 30, color: Midnight.action),
            ),
          ),
          const SizedBox(height: 22),
          Center(
            child: Text(
              s.confirmed,
              style: MidnightType.displayXl.copyWith(color: Midnight.ink),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            s.thanks(customerName.trim()),
            textAlign: TextAlign.center,
            style: MidnightType.body.copyWith(
              color: Midnight.muted,
              height: 1.8,
            ),
          ),
          const SizedBox(height: 26),
          Divider(height: 1, thickness: 1, color: Midnight.line),
          row(s.orderNumberRow, AppMoney.code(orderNumber), accent: true),
          // The host passes pieces, not lines: say pieces so the count never
          // contradicts the product rows above it.
          row(s.itemsCountRow, arabicDigits('$itemCount')),
          row(s.paidTotalRow, formatPrice(total)),
          row(s.expectedDeliveryRow, etaLabel, last: true),
          Divider(height: 1, thickness: 1, color: Midnight.line),
          const SizedBox(height: 18),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTrack,
            child: Row(
              children: [
                Icon(
                  Icons.local_shipping_outlined,
                  color: Midnight.muted,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.trackLive,
                        style: MidnightType.bodyStrong.copyWith(
                          color: Midnight.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.fromPackingToDoor,
                        style: MidnightType.label.copyWith(
                          color: Midnight.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Transform.flip(
                  flipX: true,
                  child: Icon(
                    Icons.chevron_left,
                    color: Midnight.muted,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
