import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/dish_selection.dart';
import 'catalog_format.dart';
import '../../catalog_strings.dart';

/// A small square hairline label: إجباري / اختياري.
class _Tag extends StatelessWidget {
  const _Tag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
    decoration: BoxDecoration(
      color: Midnight.action.withValues(alpha: .14),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      label,
      style: MidnightType.label.copyWith(
        fontSize: 11,
        color: Midnight.action,
        fontWeight: FontWeight.w800,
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
              style: MidnightType.section.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: Midnight.ink,
              ),
            ),
            const SizedBox(width: 10),
            _Tag(tag),
          ],
        ),
        const SizedBox(height: 8),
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
    this.strings,
  });

  final DishSelection selection;
  final ValueChanged<String> onSelected;

  /// Null reads the app's own language.
  final CatalogStrings? strings;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHead(
          title: (strings ?? CatalogStrings.forAppLanguage).sizeSection,
          tag: (strings ?? CatalogStrings.forAppLanguage).requiredTag,
        ),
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
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: size.id == selection.sizeId
                            ? Midnight.ink
                            : Midnight.glass2,
                        borderRadius: BorderRadius.circular(12),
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
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: size.id == selection.sizeId
                                  ? Midnight.bg
                                  : Midnight.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            catalogPrice(size.price),
                            style: MidnightType.label.copyWith(
                              fontSize: 11,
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
    this.strings,
  });

  final DishSelection selection;
  final ValueChanged<String> onToggled;

  /// Null reads the app's own language.
  final CatalogStrings? strings;

  @override
  Widget build(BuildContext context) {
    if (selection.item.extras.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHead(
          title: (strings ?? CatalogStrings.forAppLanguage).extrasSection,
          tag: (strings ?? CatalogStrings.forAppLanguage).optionalTag,
        ),
        for (final extra in selection.item.extras)
          GestureDetector(
            key: Key('catalog.extra.${extra.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => onToggled(extra.id),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Midnight.glass2,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Midnight.line),
              ),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selection.extraIds.contains(extra.id)
                          ? Midnight.action
                          : null,
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: selection.extraIds.contains(extra.id)
                            ? Midnight.action
                            : Midnight.line,
                        width: 1.6,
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
                      style: MidnightType.body.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Midnight.ink,
                      ),
                    ),
                  ),
                  Text(
                    '+${catalogPrice(extra.price)}',
                    style: MidnightType.label.copyWith(
                      fontSize: 11,
                      color: Midnight.action,
                      fontWeight: FontWeight.w800,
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
    this.strings,
  });

  final DishSelection selection;

  /// Null reads the app's own language.
  final CatalogStrings? strings;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    // Measured on the live restaurant template's dish page: the two squares
    // beside the quantity reached the tree as bare «button» nodes, so a reader
    // could not tell «زوّد» from «قلّل».
    Widget step(Key key, IconData icon, String label, VoidCallback onTap) =>
        Semantics(
          button: true,
          label: label,
          onTap: onTap,
          excludeSemantics: true,
          child: GestureDetector(
            key: key,
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Midnight.glass2,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Midnight.line),
              ),
              child: Icon(icon, size: 12, color: Midnight.ink),
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            decoration: BoxDecoration(
              color: Midnight.glass2,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: Midnight.line),
            ),
            child: Row(
              children: [
                step(
                  const Key('catalog.quantity.plus'),
                  Icons.add,
                  (strings ?? CatalogStrings.forAppLanguage).moreQuantity,
                  () => onQuantityChanged(selection.quantity + 1),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 13),
                  child: Text(
                    catalogDigits('${selection.quantity}'),
                    style: MidnightType.bodyStrong.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Midnight.ink,
                      fontFeatures: MidnightType.tabular,
                    ),
                  ),
                ),
                step(
                  const Key('catalog.quantity.minus'),
                  Icons.remove,
                  (strings ?? CatalogStrings.forAppLanguage).lessQuantity,
                  () => onQuantityChanged(selection.quantity - 1),
                ),
              ],
            ),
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
                        // The dish's name belongs in the button: measured live
                        // it read «إضافة للسلة — ٦٥ ج.م» with no dish in it.
                        child: Semantics(
                          label: (strings ?? CatalogStrings.forAppLanguage)
                              .addSelection(
                                selection.item.name,
                                catalogPrice(selection.totalPrice),
                              ),
                          child: ExcludeSemantics(
                            child: Text(
                              (strings ?? CatalogStrings.forAppLanguage)
                                  .addToCartPrice(
                                    catalogPrice(selection.totalPrice),
                                  ),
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
            ),
          ),
        ],
      ),
    );
  }
}
