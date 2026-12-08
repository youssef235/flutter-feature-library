import 'package:flutter/widgets.dart';

/// "Back to home" that stays inside a preview or generated app.
///
/// The screens of a template (checkout, order confirmation) are pushed on
/// top of the tab shell. Their "back to home" button must return to that
/// shell and show its first tab, never leave the whole preview. A shell
/// route is `/preview/<template>` (the preview on its own page),
/// `/preview-embed/<template>` (the preview inside the dashboard's iframe)
/// or `/home` (a generated app). Outside a shell (a feature on its own) the
/// old behavior stays: the stack is emptied and [fallbackRoute] opens when
/// there is one.
class ShellHome {
  const ShellHome._();

  /// Bumped on every back-to-home; the shell listens and selects its first
  /// tab.
  static final ValueNotifier<int> requests = ValueNotifier<int>(0);

  static bool isShellRoute(Route<dynamic> route) {
    final name = route.settings.name;
    if (name == null) return false;
    // Both preview routes are shells: the standalone page and the iframe the
    // dashboard frames. Matching only the first sent a finished order's
    // «رجوع للرئيسية» out of the iframe and onto the platform's own home.
    return name.startsWith('/preview') || name == '/home';
  }

  static void backToHome(BuildContext context, {String? fallbackRoute}) {
    final nav = Navigator.of(context);
    var reachedShell = false;
    nav.popUntil((route) {
      if (isShellRoute(route)) {
        reachedShell = true;
        return true;
      }
      return route.isFirst;
    });
    if (reachedShell) {
      requests.value++;
    } else if (fallbackRoute != null) {
      nav.pushNamedAndRemoveUntil(fallbackRoute, (_) => false);
    }
  }
}
