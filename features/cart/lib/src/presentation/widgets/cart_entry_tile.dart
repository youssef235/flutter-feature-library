import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/cart.dart';
import 'cart_format.dart';
import '../../cart_strings.dart';

/// One cart entry in the language of `design/restaurant/r5-cart.html`: a 54
/// tile, the name at 12.5/800, the customization at 9.5 muted, then the price
/// in the accent colour with the stepper pill pushed to the far edge.
class CartEntryTile extends StatelessWidget {
  const CartEntryTile({
    super.key,
    required this.entry,
    required this.onQuantityChanged,
    this.s,
  });

  final CartEntry entry;

  /// Null reads the app's own language.
  final CartStrings? s;
  final ValueChanged<int> onQuantityChanged;

  @override
  Widget build(BuildContext context) {
    // Measured on the live restaurant cart: the two squares on the line
    // reached the tree as bare «button» nodes with nothing to say, so a reader
    // could not tell the plus from the minus or which dish either changed.
    final stepButton =
        (Key key, IconData icon, String label, VoidCallback onTap) => Semantics(
          button: true,
          container: true,
          label: label,
          onTap: onTap,
          excludeSemantics: true,
          child: GestureDetector(
            key: key,
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              width: 18,
              height: 18,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Midnight.ink.withValues(alpha: .07),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(icon, size: 13, color: Midnight.ink),
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            key: Key('cart.entry.${entry.itemId}.tile'),
            width: 54,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Midnight.ink.withValues(alpha: .05),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Midnight.line),
            ),
            child: Icon(Icons.restaurant_menu, size: 22, color: Midnight.muted),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.itemName,
                  style: MidnightType.bodyStrong.copyWith(
                    color: Midnight.ink,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (entry.customizationSummary.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    entry.customizationSummary,
                    style: MidnightType.body.copyWith(
                      fontSize: 11,
                      color: Midnight.muted,
                    ),
                  ),
                ],
                const SizedBox(height: 7),
                Row(
                  children: [
                    Text(
                      cartPrice(entry.lineTotal),
                      style: MidnightType.bodyStrong.copyWith(
                        color: Midnight.action,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        fontFeatures: MidnightType.tabular,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Midnight.ink.withValues(alpha: .04),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: Midnight.line),
                      ),
                      child: Row(
                        children: [
                          stepButton(
                            Key('cart.entry.${entry.itemId}.minus'),
                            Icons.remove,
                            (s ?? CartStrings.forAppLanguage).decrease(
                              entry.itemName,
                            ),
                            () => onQuantityChanged(entry.quantity - 1),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 9),
                            child: Text(
                              cartDigits('${entry.quantity}'),
                              style: MidnightType.bodyStrong.copyWith(
                                color: Midnight.ink,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                fontFeatures: MidnightType.tabular,
                              ),
                            ),
                          ),
                          stepButton(
                            Key('cart.entry.${entry.itemId}.plus'),
                            Icons.add,
                            (s ?? CartStrings.forAppLanguage).increase(
                              entry.itemName,
                            ),
                            () => onQuantityChanged(entry.quantity + 1),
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
    );
  }
}
