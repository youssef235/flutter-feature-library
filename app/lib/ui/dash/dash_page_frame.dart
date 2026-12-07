import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import '../../pages/account_page.dart';
import 'shell.dart';
import 'template_page.dart';

/// The dashboard frame for a page that has not been redrawn yet: the sidebar,
/// the top bar and the crumbs come from [DashShell], while the page keeps its
/// own body. It exists so a route can move into the shell without a rewrite,
/// and it goes away when that page gets its own dashboard layout.
class DashPageFrame extends StatelessWidget {
  const DashPageFrame({
    super.key,
    required this.store,
    required this.features,
    required this.active,
    required this.crumbs,
    required this.title,
    this.subtitle,
    required this.children,
  });

  final AppsStore store;
  final List<FeatureModule> features;

  /// Which sidebar item is lit: `home`, `apps` or `account`.
  final String active;
  final List<String> crumbs;
  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final auth = features.whereType<AuthFeature>().firstOrNull;
    final t = Dash.of(context);
    return BlocBuilder<AuthCubit, AuthState>(
      bloc: auth?.cubit,
      builder: (context, state) {
        final session = state is AuthSignedIn ? state.session : null;
        final name = (session?.displayName.isNotEmpty ?? false)
            ? session!.displayName
            : (session?.email ?? '');
        return DashShell(
          name: name,
          crumbs: crumbs,
          active: active,
          store: store,
          onNewApp: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  DashTemplatePage(features: features, store: store),
            ),
          ),
          onHome: () => Navigator.of(
            context,
          ).pushNamedAndRemoveUntil('/home', (_) => false),
          onApps: () => Navigator.of(
            context,
          ).pushNamedAndRemoveUntil('/apps', (_) => false),
          onAccount: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => AccountPage(store: store, features: features),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: t.a(30)),
              if (subtitle != null) ...[
                const SizedBox(height: 8),
                Text(
                  subtitle!,
                  style: t.p(12, FontWeight.w400, t.muted),
                ),
              ],
              const SizedBox(height: 22),
              ...children,
            ],
          ),
        );
      },
    );
  }
}
