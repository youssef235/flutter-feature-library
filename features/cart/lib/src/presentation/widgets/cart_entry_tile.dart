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
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              gradient: filled ? tint.gradient : null,
              color: filled ? null : Midnight.glass2,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              size: 20,
              color: filled ? tint.ink : Midnight.muted,
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
      child: GlassCard(
        radius: 20,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    tint.acc.withValues(alpha: 0.32),
                    tint.acc.withValues(alpha: 0.10),
                  ],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                cartItemIcon(entry.itemId),
                size: 40,
                color: tint.acc,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.itemName,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Midnight.ink,
                    ),
                  ),
                  if (entry.customizationSummary.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      entry.customizationSummary,
                      style: TextStyle(fontSize: 12, color: Midnight.muted),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Midnight.glass,
                          borderRadius: BorderRadius.circular(14),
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
                            const SizedBox(width: 12),
                            Text(
                              cartDigits('${entry.quantity}'),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: Midnight.ink,
                              ),
                            ),
                            const SizedBox(width: 12),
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
                          fontSize: 16,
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
