import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/cart.dart';
import 'cart_format.dart';

/// One cart entry (design r5): glyph tile, name, customization summary,
/// line total, quantity stepper. Pure UI (rule 12).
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
    final tint = MidnightTint.amber;
    Widget step(Key key, IconData icon, bool filled, VoidCallback onTap) =>
        GestureDetector(
          key: key,
          onTap: onTap,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              gradient: filled ? tint.gradient : null,
              color: filled ? null : Midnight.glass2,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 14,
              color: filled ? tint.ink : Midnight.muted,
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      child: GlassCard(
        radius: 18,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: MidnightTint.amber.acc.withValues(alpha: 0.200),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                cartItemIcon(entry.itemId),
                size: 30,
                color: tint.acc,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.itemName,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: Midnight.ink,
                    ),
                  ),
                  if (entry.customizationSummary.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      entry.customizationSummary,
                      style: TextStyle(fontSize: 9.5, color: Midnight.muted),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Midnight.glass,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Midnight.line),
                        ),
                        child: Row(
                          children: [
                            step(
                              Key('cart.entry.${entry.itemId}.plus'),
                              Icons.add,
                              true,
                              () => onQuantityChanged(entry.quantity + 1),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              cartDigits('${entry.quantity}'),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: Midnight.ink,
                              ),
                            ),
                            const SizedBox(width: 10),
                            step(
                              Key('cart.entry.${entry.itemId}.minus'),
                              Icons.remove,
                              false,
                              () => onQuantityChanged(entry.quantity - 1),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Text(
                        cartPrice(entry.lineTotal),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: tint.acc,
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
    );
  }
}
