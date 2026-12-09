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
class AppPreviewPage extends StatelessWidget {
  const AppPreviewPage({super.key, required this.app});

  final AppProject app;

  @override
  Widget build(BuildContext context) => Directionality(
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
                    key: const Key('app_preview.close'),
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: const Text('إغلاق التطبيق'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: EmbeddedPreviewPanel(
                key: const Key('app_preview.panel'),
                templateId: app.template.id,
                features: app.components,
                look: EmbedRoute.lookOf(app.settings, name: app.name),
                appId: app.id,
                lazy: false,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
