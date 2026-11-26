import 'package:material_ui/material_ui.dart';

import '../../domain/entities/cart.dart';

/// One cart entry (design r5): name, customization summary, line total,
/// quantity stepper. Pure UI (rule 12).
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
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.itemName, style: theme.textTheme.titleMedium),
                  if (entry.customizationSummary.isNotEmpty)
                    Text(entry.customizationSummary,
                        style: theme.textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text('${entry.lineTotal.toStringAsFixed(0)} ج',
                      style: theme.textTheme.titleSmall),
                ],
              ),
            ),
            IconButton(
              key: Key('cart.entry.${entry.itemId}.minus'),
              onPressed: () => onQuantityChanged(entry.quantity - 1),
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text('${entry.quantity}', style: theme.textTheme.titleMedium),
            IconButton(
              key: Key('cart.entry.${entry.itemId}.plus'),
              onPressed: () => onQuantityChanged(entry.quantity + 1),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ),
    );
  }
}
