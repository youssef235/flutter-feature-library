import '../../store_catalog_strings.dart';
import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'store_format.dart';

/// The one corner badge a store card shows: «جديد», or the discount.
///
/// The discount is drawn inside an LTR isolate so the minus stays on the left
/// of the number and ٪ on its right in every card of the app, whatever the
/// page direction is. One component, used by the product card and the home
/// card, so the two can never drift apart.
class StoreBadge extends StatelessWidget {
  const StoreBadge({super.key, required this.isNew, this.discountPercent});

  final bool isNew;
  final int? discountPercent;

  @override
  Widget build(BuildContext context) {
    final style = MidnightType.label.copyWith(
      color: Midnight.ink,
      fontWeight: FontWeight.w600,
    );
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: MidnightSpace.x2,
        vertical: MidnightSpace.x1,
      ),
      decoration: BoxDecoration(
        color: Midnight.bg,
        border: Border.all(color: Midnight.line),
      ),
      child: isNew
          ? Text(StoreCatalogStrings.forAppLanguage.newBadge, style: style)
          : Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                StoreCatalogStrings.forAppLanguage.discountMinus(
                  arabicDigits('${discountPercent ?? 0}'),
                ),
                style: style,
              ),
            ),
    );
  }
}
