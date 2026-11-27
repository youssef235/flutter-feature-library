import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/dish_selection.dart';
import 'catalog_format.dart';

Color get _amber => MidnightTint.amber.acc;

class _Tag extends StatelessWidget {
  const _Tag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: label == 'إجباري'
          ? MidnightTint.amber.acc.withValues(alpha: 0.149)
          : Midnight.glass2,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 9,
        fontWeight: FontWeight.w800,
        color: label == 'إجباري' ? _amber : Midnight.muted,
      ),
    ),
  );
}

/// The required-size selector on the dish detail screen (design r3):
/// three side-by-side tiles. Pure UI (rule 12).
class SizeSelector extends StatelessWidget {
  const SizeSelector({
    super.key,
    required this.selection,
    required this.onSelected,
  });

  final DishSelection selection;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final tint = MidnightTint.amber;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'الحجم',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Midnight.ink,
              ),
            ),
            const SizedBox(width: 10),
            const _Tag('إجباري'),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final size in selection.item.sizes)
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: GestureDetector(
                    key: Key('catalog.size.${size.id}'),
                    onTap: () => onSelected(size.id),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        gradient: size.id == selection.sizeId
                            ? tint.gradient
                            : null,
                        color: size.id == selection.sizeId
                            ? null
                            : Midnight.glass,
                        borderRadius: BorderRadius.circular(14),
                        border: size.id == selection.sizeId
                            ? null
                            : Border.all(color: Midnight.line),
                      ),
                      child: Column(
                        children: [
                          Text(
                            size.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: size.id == selection.sizeId
                                  ? tint.ink
                                  : Midnight.ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            catalogPrice(size.price),
                            style: TextStyle(
                              fontSize: 10,
                              color: size.id == selection.sizeId
                                  ? tint.ink
                                  : Midnight.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}

/// The optional extras checklist on the dish detail screen (design r3).
/// Pure UI (rule 12).
class ExtraSelector extends StatelessWidget {
  const ExtraSelector({
    super.key,
    required this.selection,
    required this.onToggled,
  });

  final DishSelection selection;
  final ValueChanged<String> onToggled;

  @override
  Widget build(BuildContext context) {
    final tint = MidnightTint.amber;
    if (selection.item.extras.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'إضافات',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Midnight.ink,
              ),
            ),
            const SizedBox(width: 10),
            const _Tag('اختياري'),
          ],
        ),
        const SizedBox(height: 10),
        for (final extra in selection.item.extras)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GestureDetector(
              key: Key('catalog.extra.${extra.id}'),
              onTap: () => onToggled(extra.id),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Midnight.glass,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Midnight.line),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        gradient: selection.extraIds.contains(extra.id)
                            ? tint.gradient
                            : null,
                        borderRadius: BorderRadius.circular(7),
                        border: selection.extraIds.contains(extra.id)
                            ? null
                            : Border.all(color: const Color(0x33FFFFFF)),
                      ),
                      child: selection.extraIds.contains(extra.id)
                          ? Icon(Icons.check, size: 14, color: tint.ink)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        extra.label,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Midnight.ink,
                        ),
                      ),
                    ),
                    Text(
                      '+${catalogPrice(extra.price)}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: _amber,
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
    final tint = MidnightTint.amber;
    Widget step(Key key, IconData icon, bool filled, VoidCallback onTap) =>
        GestureDetector(
          key: key,
          onTap: onTap,
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              gradient: filled ? tint.gradient : null,
              color: filled ? null : Midnight.glass2,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              icon,
              size: 16,
              color: filled ? tint.ink : Midnight.muted,
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Midnight.glass,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Midnight.line),
            ),
            child: Row(
              children: [
                step(
                  const Key('catalog.quantity.plus'),
                  Icons.add,
                  true,
                  () => onQuantityChanged(selection.quantity + 1),
                ),
                const SizedBox(width: 12),
                Text(
                  catalogDigits('${selection.quantity}'),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Midnight.ink,
                  ),
                ),
                const SizedBox(width: 12),
                step(
                  const Key('catalog.quantity.minus'),
                  Icons.remove,
                  false,
                  () => onQuantityChanged(selection.quantity - 1),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GradientButton(
              key: const Key('catalog.addToCart'),
              tint: tint,
              label: 'إضافة للسلة — ${catalogPrice(selection.totalPrice)}',
              onPressed: selection.canAddToCart ? onAdd : null,
            ),
          ),
        ],
      ),
    );
  }
}
