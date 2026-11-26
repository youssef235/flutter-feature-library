import 'package:material_ui/material_ui.dart';

import '../../domain/entities/dish_selection.dart';

/// The required-size selector on the dish detail screen (design r3).
/// Pure UI (rule 12).
class SizeSelector extends StatelessWidget {
  const SizeSelector({super.key, required this.selection, required this.onSelected});

  final DishSelection selection;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Text('الحجم', style: theme.textTheme.titleSmall),
          const SizedBox(width: 8),
          Text('إجباري', style: theme.textTheme.labelSmall),
        ]),
        const SizedBox(height: 8),
        RadioGroup<String>(
          groupValue: selection.sizeId,
          onChanged: (id) => onSelected(id!),
          child: Column(
            children: [
              for (final size in selection.item.sizes)
                RadioListTile<String>(
                  key: Key('catalog.size.${size.id}'),
                  title: Text(size.label),
                  secondary: Text('${size.price.toStringAsFixed(0)} ج'),
                  value: size.id,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The optional extras checklist on the dish detail screen (design r3).
/// Pure UI (rule 12).
class ExtraSelector extends StatelessWidget {
  const ExtraSelector({super.key, required this.selection, required this.onToggled});

  final DishSelection selection;
  final ValueChanged<String> onToggled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (selection.item.extras.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Text('إضافات', style: theme.textTheme.titleSmall),
          const SizedBox(width: 8),
          Text('اختياري', style: theme.textTheme.labelSmall),
        ]),
        const SizedBox(height: 8),
        for (final extra in selection.item.extras)
          CheckboxListTile(
            key: Key('catalog.extra.${extra.id}'),
            title: Text(extra.label),
            secondary: Text('+${extra.price.toStringAsFixed(0)} ج'),
            value: selection.extraIds.contains(extra.id),
            onChanged: (_) => onToggled(extra.id),
          ),
      ],
    );
  }
}

/// Quantity stepper + add-to-cart bar with the live total (design r3).
/// Pure UI (rule 12).
class AddToCartBar extends StatelessWidget {
  const AddToCartBar({
    super.key,
    required this.selection,
    required this.onQuantityChanged,
    required this.onAdd,
  });

  final DishSelection selection;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            IconButton(
              key: const Key('catalog.quantity.minus'),
              onPressed: () => onQuantityChanged(selection.quantity - 1),
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text('${selection.quantity}',
                style: Theme.of(context).textTheme.titleMedium),
            IconButton(
              key: const Key('catalog.quantity.plus'),
              onPressed: () => onQuantityChanged(selection.quantity + 1),
              icon: const Icon(Icons.add_circle_outline),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                key: const Key('catalog.addToCart'),
                onPressed: selection.canAddToCart ? onAdd : null,
                child: Text(
                    'إضافة للسلة — ${selection.totalPrice.toStringAsFixed(0)} ج'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
