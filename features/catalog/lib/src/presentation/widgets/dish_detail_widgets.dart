import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/dish_selection.dart';
import 'catalog_format.dart';

/// A small square hairline label: إجباري / اختياري.
class _Tag extends StatelessWidget {
  const _Tag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(border: Border.all(color: Midnight.line)),
    child: Text(
      label,
      style: MidnightType.label.copyWith(
        color: Midnight.muted,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}

/// A section heading with its rule: title, tag, then a hairline.
class _SectionHead extends StatelessWidget {
  const _SectionHead({required this.title, required this.tag});

  final String title;
  final String tag;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: MidnightType.section.copyWith(color: Midnight.ink),
            ),
            const SizedBox(width: 10),
            _Tag(tag),
          ],
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}

/// The required-size selector: square tiles, the chosen one filled with ink.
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHead(title: 'الحجم', tag: 'إجباري'),
        Row(
          children: [
            for (final size in selection.item.sizes)
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: GestureDetector(
                    key: Key('catalog.size.${size.id}'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onSelected(size.id),
                    child: Container(
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: size.id == selection.sizeId
                            ? Midnight.ink
                            : null,
                        border: Border.all(
                          color: size.id == selection.sizeId
                              ? Midnight.ink
                              : Midnight.line,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            size.label,
                            style: MidnightType.bodyStrong.copyWith(
                              color: size.id == selection.sizeId
                                  ? Midnight.bg
                                  : Midnight.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            catalogPrice(size.price),
                            style: MidnightType.label.copyWith(
                              color: size.id == selection.sizeId
                                  ? Midnight.bg
                                  : Midnight.muted,
                              fontFeatures: MidnightType.tabular,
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
        const SizedBox(height: 20),
      ],
    );
  }
}

/// The optional extras: rows separated by hairlines, a square checkbox at the
/// start, the surcharge at the end.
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
    if (selection.item.extras.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHead(title: 'إضافات', tag: 'اختياري'),
        for (final extra in selection.item.extras)
          GestureDetector(
            key: Key('catalog.extra.${extra.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => onToggled(extra.id),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0x00000000))),
              ),
              child: Row(
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selection.extraIds.contains(extra.id)
                          ? Midnight.action
                          : null,
                      border: Border.all(
                        color: selection.extraIds.contains(extra.id)
                            ? Midnight.action
                            : Midnight.line,
                      ),
                    ),
                    child: selection.extraIds.contains(extra.id)
                        ? Icon(Icons.check, size: 12, color: Midnight.bg)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      extra.label,
                      style: MidnightType.body.copyWith(color: Midnight.ink),
                    ),
                  ),
                  Text(
                    '+${catalogPrice(extra.price)}',
                    style: MidnightType.label.copyWith(
                      color: Midnight.action,
                      fontWeight: FontWeight.w600,
                      fontFeatures: MidnightType.tabular,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Quantity stepper plus the one filled action, with the live total.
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
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Row(
        children: [
          Row(
            children: [
              step(
                const Key('catalog.quantity.plus'),
                Icons.add,
                () => onQuantityChanged(selection.quantity + 1),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  catalogDigits('${selection.quantity}'),
                  style: MidnightType.bodyStrong.copyWith(
                    color: Midnight.ink,
                    fontFeatures: MidnightType.tabular,
                  ),
                ),
              ),
              step(
                const Key('catalog.quantity.minus'),
                Icons.remove,
                () => onQuantityChanged(selection.quantity - 1),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Material(
                  key: const Key('catalog.addToCart'),
                  color: selection.canAddToCart
                      ? Midnight.action
                      : Midnight.action.withValues(alpha: .4),
                  borderRadius: BorderRadius.circular(2),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(2),
                    onTap: selection.canAddToCart ? onAdd : null,
                    child: SizedBox(
                      height: 48,
                      child: Center(
                        child: Text(
                          'إضافة للسلة — ${catalogPrice(selection.totalPrice)}',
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
    );
  }
}
