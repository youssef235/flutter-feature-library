import 'package:material_ui/material_ui.dart';

import '../../store_catalog_strings.dart';

/// «سجّل دخولك الأول عشان تضيف للمفضلة»: the answer to a heart tapped with
/// nobody signed in. Measured on the live store: the tap flipped the heart
/// and the host reverted it in the same frame, so the button read as dead.
/// A button that says why it cannot work is a normal store; a button that
/// does nothing is a defect.
void showFavoriteSignInPrompt(BuildContext context, {String? signInRoute}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  final route = signInRoute;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(StoreCatalogStrings.forAppLanguage.signInToFavorite),
        action: route == null
            ? null
            : SnackBarAction(
                label: StoreCatalogStrings.forAppLanguage.signIn,
                onPressed: () => Navigator.of(context).pushNamed(route),
              ),
      ),
    );
}
