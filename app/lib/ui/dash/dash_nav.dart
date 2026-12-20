import 'package:material_ui/material_ui.dart';

/// The sidebar destinations that are routes, in one place.
///
/// Every dashboard screen's sidebar has to reach the same places. Before this
/// existed each screen wired its own callbacks and two of them were wrong:
/// "تطبيقاتي" popped to the first route (which is the sign-in page or the home,
/// not the apps list) and "حسابي" was not passed at all, so the shell fell back
/// to an empty callback and the button did nothing at all.
///
/// Replacing the stack up to its root is deliberate: the rail is a top-level
/// destination, so pressing it from inside an app or after a deep link must
/// land on that page and leave no stale app screen above it.
/// The rail's way to the platform home screen: the hero, «ابنِ تطبيقك مجانًا»
/// and the signed-in name. Replacing the stack up to its root is deliberate: it
/// is a top-level destination, so pressing it from inside an app must land there
/// and leave no stale app screen above it.
void dashGoHome(BuildContext context) =>
    Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false);

void dashGoApps(BuildContext context) =>
    Navigator.of(context).pushNamedAndRemoveUntil('/apps', (_) => false);
