import 'package:material_ui/material_ui.dart';

import 'apps_store.dart';

/// A link to one of the owner's apps: `/app/<id>` opens its page and
/// `/app/<id>/admin` opens its store admin on top of that page.
class AppLink {
  const AppLink(this.appId, {this.admin = false});

  final String appId;
  final bool admin;

  /// Null for any other route name. A query string is ignored.
  static AppLink? parse(String? name) {
    if (name == null) return null;
    final path = name.split('?').first;
    final parts = path.split('/').where((s) => s.isNotEmpty).toList();
    if (parts.length < 2 || parts.length > 3 || parts[0] != 'app') return null;
    if (parts.length == 3 && parts[2] != 'admin') return null;
    return AppLink(parts[1], admin: parts.length == 3);
  }

  String get routeName => admin ? '/app/$appId/admin' : '/app/$appId';

  /// The address to share. Empty origin (tests, non-web) gives the bare route.
  String url(Uri base) {
    final origin = base.scheme.startsWith('http') ? base.origin : '';
    return '$origin/#$routeName';
  }
}

/// The address of an app's own dashboard: the route the app page's button
/// opens, so a copied link lands on the page the owner sees and not on the
/// app's page one step above it.
String dashboardUrlFor(AppProject app) {
  final base = Uri.base;
  final origin = base.scheme.startsWith('http') ? base.origin : '';
  return '$origin/#/apps/${app.id}/overview';
}

/// What a link shows once the owner is signed in: the app's page, or a plain
/// message when the app is not in this account (another account's app is
/// never loaded, so its id opens nothing).
class AppLinkPage extends StatefulWidget {
  const AppLinkPage({
    super.key,
    required this.link,
    required this.store,
    required this.details,
    required this.admin,
    required this.onHome,
  });

  final AppLink link;
  final AppsStore store;

  /// Builds the app's page.
  final WidgetBuilder details;

  /// Builds the store admin of the app, or null when it has none.
  final Widget? Function(AppProject app)? admin;
  final VoidCallback onHome;

  @override
  State<AppLinkPage> createState() => _AppLinkPageState();
}

class _AppLinkPageState extends State<AppLinkPage> {
  bool _adminOpened = false;

  void _openAdminOnce(AppProject app) {
    if (_adminOpened || !widget.link.admin) return;
    _adminOpened = true;
    final screen = widget.admin?.call(app);
    if (screen == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final store = widget.store;
        final app = store.byId(widget.link.appId);
        if (app != null) {
          _openAdminOnce(app);
          return widget.details(context);
        }
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: Center(
              child: store.loadError != null
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(store.loadError!, key: const Key('link.error')),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: store.reload,
                          child: const Text('جرّب تاني'),
                        ),
                      ],
                    )
                  : (!store.loaded || store.loading)
                  ? const CircularProgressIndicator(key: Key('link.loading'))
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'التطبيق ده مش موجود في حسابك.',
                          key: Key('link.missing'),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: widget.onHome,
                          child: const Text('تطبيقاتي'),
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}
