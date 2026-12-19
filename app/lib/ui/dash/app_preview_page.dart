import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import '../../shell/embed_route.dart';
import '../../shell/inline_preview.dart';

/// The owner's app, open: the same preview the app's own customers see, with
/// the app's real name, catalog and look, filling the screen instead of a
/// card on a management page.
///
/// «افتح» on the delivery grid used to open the app's overview — the page
/// that manages the app, not the app. This is the destination that word
/// promised.
class AppPreviewPage extends StatefulWidget {
  const AppPreviewPage({super.key, required this.app});

  final AppProject app;

  @override
  State<AppPreviewPage> createState() => _AppPreviewPageState();
}

class _AppPreviewPageState extends State<AppPreviewPage> {
  /// True while the owner is looking at his app's own sign-in screens.
  bool _login = false;

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    return Directionality(
    textDirection: TextDirection.rtl,
    child: Material(
      color: Midnight.bg,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      app.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: MidnightType.section.copyWith(color: Midnight.ink),
                    ),
                  ),
                  TextButton.icon(
                    // The owner could not see the login his customers get:
                    // the preview signs a preview customer in. This flips the
                    // same preview to the app's own sign-in screens.
                    key: const Key('app_preview.login'),
                    onPressed: () => setState(() => _login = !_login),
                    icon: Icon(
                      _login ? Icons.home_outlined : Icons.login_rounded,
                      size: 18,
                    ),
                    label: Text(_login ? 'ارجع للتطبيق' : 'شوف شاشة الدخول'),
                  ),
                  TextButton.icon(
                    key: const Key('app_preview.close'),
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: const Text('إغلاق التطبيق'),
                  ),
                ],
              ),
            ),
            Expanded(
              // The stable key is what the page promises («the preview is
              // here»); the changing one below it is what makes a flipped
              // login screen a new frame instead of the old app reused.
              child: KeyedSubtree(
                key: const Key('app_preview.panel'),
                child: EmbeddedPreviewPanel(
                  key: ValueKey('app_preview.panel.$_login'),
                templateId: app.template.id,
                features: app.components,
                look: EmbedRoute.lookOf(app.settings, name: app.name),
                appId: app.id,
                  lazy: false,
                  loginScreens: _login,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  }
}
