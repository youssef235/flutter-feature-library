import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/cart.dart';
import 'cart_format.dart';

/// One cart entry in the Atelier language: name, customization, a square
/// stepper and the line total, separated by a hairline. No card, no art.
class CartEntryTile extends StatelessWidget {
  const CartEntryTile({
    super.key,
    required this.entry,
    required this.onQuantityChanged,
  });

  final CartEntry entry;
  final ValueChanged<int> onQuantityChanged;

  @override
  Widget build(BuildContext context) {
    Widget step(Key key, IconData icon, VoidCallback onTap) => GestureDetector(
      key: key,
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(border: Border.all(color: Midnight.line)),
        child: Icon(icon, size: 14, color: Midnight.ink),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.itemName,
                        style: MidnightType.bodyStrong.copyWith(
                          color: Midnight.ink,
                        ),
                      ),
                      if (entry.customizationSummary.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          entry.customizationSummary,
                          style: MidnightType.body.copyWith(
                            fontSize: 10,
                            color: Midnight.muted,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          step(
                            Key('cart.entry.${entry.itemId}.plus'),
                            Icons.add,
                            () => onQuantityChanged(entry.quantity + 1),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              cartDigits('${entry.quantity}'),
                              style: MidnightType.bodyStrong.copyWith(
                                color: Midnight.ink,
                                fontFeatures: MidnightType.tabular,
                              ),
                            ),
                          ),
                          step(
                            Key('cart.entry.${entry.itemId}.minus'),
                            Icons.remove,
                            () => onQuantityChanged(entry.quantity - 1),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  cartPrice(entry.lineTotal),
                  style: MidnightType.bodyStrong.copyWith(
                    color: Midnight.ink,
                    fontFeatures: MidnightType.tabular,
                  ),
                ),
              ],
            ),
          ),
          Container(height: 1, color: Midnight.line),
        ],
      ),
    );
  }
}
