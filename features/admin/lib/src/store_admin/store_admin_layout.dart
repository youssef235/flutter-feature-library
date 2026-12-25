import 'package:material_ui/material_ui.dart';

import 'store_admin_strings.dart';

/// A dashboard page's content, kept to a readable width on a desktop.
Widget panelWrap(Widget child) => Center(
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 1180),
    child: child,
  ),
);

/// Dashboard numbers stay in Latin digits: an Arabic zero reads as a dot at
/// dashboard sizes, and an owner scanning a table needs clear figures.
String moneyLabel(num v) {
  final digits = v.round().toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      out.write(StoreAdminStrings.forAppLanguage.isArabic ? '٬' : ',');
    }
    out.write(digits[i]);
  }
  return out.toString();
}
